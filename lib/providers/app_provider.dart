import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_package_model.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class AppProvider extends ChangeNotifier {
  UserModel? _currentUser;
  List<MenuPackageModel> _packages = [];
  List<ReservationModel> _userReservations = [];
  List<ReservationModel> _allReservations = [];
  List<UserModel> _allUsers = [];

  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;
  bool _lastSyncOnline = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get isLoading => _isLoading;
  bool get lastSyncOnline => _lastSyncOnline;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<MenuPackageModel> get allPackages => _packages;

  List<MenuPackageModel> get filteredPackages {
    return _packages.where((pkg) {
      final matchesSearch = pkg.packageName
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          pkg.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCat =
          _selectedCategory == 'All' || pkg.category == _selectedCategory;
      return matchesSearch && matchesCat;
    }).toList();
  }

  List<ReservationModel> get userReservations => _userReservations;
  List<ReservationModel> get allReservations => _allReservations;
  List<UserModel> get allUsers => _allUsers;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    await loadPackages();
    await _restoreSession();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final savedPass = prefs.getString('saved_password');
    if (savedEmail != null && savedPass != null) {
      final user = await DatabaseHelper.instance.loginUser(savedEmail, savedPass);
      if (user != null) {
        _currentUser = user;
        if (user.role == 'admin') {
          await loadAdminData();
        } else {
          await loadUserReservations();
        }
      }
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> loadPackages() async {
    _packages = await DatabaseHelper.instance.getAllPackages();
    notifyListeners();
  }

  Future<String?> login(
      String identifier,
      String password,
      bool rememberMe,
      ) async {
    final user = await DatabaseHelper.instance.loginUser(identifier, password);
    if (user == null) {
      return 'Invalid email/phone or password.';
    }
    if (user.status != 'Active') {
      return 'This account is currently inactive. Please contact Admin.';
    }

    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString('saved_email', user.email);
      await prefs.setString('saved_password', user.password);
    } else {
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
    }

    if (user.role == 'admin') {
      await loadAdminData();
    } else {
      await loadUserReservations();
    }
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    try {
      final newUser = UserModel(
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        password: password,
        role: role,
        status: 'Active',
      );
      final id = await DatabaseHelper.instance.registerUser(newUser);
      _currentUser = UserModel(
        userId: id,
        fullName: newUser.fullName,
        email: newUser.email,
        phone: newUser.phone,
        password: newUser.password,
        role: newUser.role,
        status: 'Active',
      );
      if (role == 'admin') {
        await loadAdminData();
      } else {
        await loadUserReservations();
      }
      notifyListeners();
      return null;
    } catch (e) {
      return 'Registration failed: Email may already be registered.';
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _userReservations = [];
    _allReservations = [];
    _allUsers = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_email');
    await prefs.remove('saved_password');
    notifyListeners();
  }

  Future<void> loadUserReservations() async {
    if (_currentUser?.userId == null) return;
    _userReservations = await DatabaseHelper.instance
        .getReservationsByUser(_currentUser!.userId!);
    notifyListeners();
  }

  Future<ReservationModel> createReservation({
    required MenuPackageModel package,
    required String eventDate,
    required String eventTime,
    required int numGuest,
    required String serviceCustomization,
    required double serviceCharge,
  }) async {
    final randomCode = 100 + Random().nextInt(899);
    final ref = 'BK-2026-$randomCode';
    final total = (package.pricePerGuest * numGuest) + serviceCharge;

    final res = ReservationModel(
      bookingRef: ref,
      userId: _currentUser!.userId!,
      customerName: _currentUser!.fullName,
      packageId: package.packageId!,
      packageName: package.packageName,
      pricePerGuest: package.pricePerGuest,
      eventDate: eventDate,
      eventTime: eventTime,
      numGuest: numGuest,
      serviceCustomization: serviceCustomization,
      serviceCharge: serviceCharge,
      totalPrice: total,
      status: 'Confirmed',
    );

    final id = await DatabaseHelper.instance.insertReservation(res);
    _lastSyncOnline = await ApiService.checkNetworkAndSyncBooking(res.toMap());

    await loadUserReservations();
    if (isAdmin) await loadAdminData();

    return ReservationModel(
      reservationId: id,
      bookingRef: ref,
      userId: res.userId,
      customerName: res.customerName,
      packageId: res.packageId,
      packageName: res.packageName,
      pricePerGuest: res.pricePerGuest,
      eventDate: res.eventDate,
      eventTime: res.eventTime,
      numGuest: res.numGuest,
      serviceCustomization: res.serviceCustomization,
      serviceCharge: res.serviceCharge,
      totalPrice: res.totalPrice,
      status: res.status,
    );
  }

  Future<void> updateExistingReservation(ReservationModel updated) async {
    await DatabaseHelper.instance.updateReservation(updated);
    _lastSyncOnline =
    await ApiService.checkNetworkAndSyncBooking(updated.toMap());
    await loadUserReservations();
    if (isAdmin) await loadAdminData();
  }

  Future<void> cancelExistingReservation(int reservationId) async {
    await DatabaseHelper.instance.cancelReservation(reservationId);
    await loadUserReservations();
    if (isAdmin) await loadAdminData();
  }

  Future<void> loadAdminData() async {
    _packages = await DatabaseHelper.instance.getAllPackages();
    _allUsers = await DatabaseHelper.instance.getAllUsers();
    _allReservations = await DatabaseHelper.instance.getAllReservations();
    notifyListeners();
  }

  Future<void> addOrUpdatePackage(MenuPackageModel pkg) async {
    if (pkg.packageId == null) {
      await DatabaseHelper.instance.insertPackage(pkg);
    } else {
      await DatabaseHelper.instance.updatePackage(pkg);
    }
    await loadAdminData();
  }

  Future<void> deleteMenuPackage(int packageId) async {
    await DatabaseHelper.instance.deletePackage(packageId);
    await loadAdminData();
  }

  Future<void> toggleUserStatus(UserModel user) async {
    final nextStatus = user.status == 'Active' ? 'Inactive' : 'Active';
    await DatabaseHelper.instance.updateUserStatus(user.userId!, nextStatus);
    await loadAdminData();
  }

  Future<void> deleteUserAccount(int userId) async {
    await DatabaseHelper.instance.deleteUser(userId);
    await loadAdminData();
  }
}