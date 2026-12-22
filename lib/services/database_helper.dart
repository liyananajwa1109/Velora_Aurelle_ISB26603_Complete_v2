import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/menu_package_model.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('restaurant_package_booking.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Active'
      )
    ''');

    await db.execute('''
      CREATE TABLE menu_packages (
        package_id INTEGER PRIMARY KEY AUTOINCREMENT,
        package_name TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        price_per_guest REAL NOT NULL,
        image_url TEXT NOT NULL,
        courses_summary TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE reservations (
        reservation_id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_ref TEXT NOT NULL UNIQUE,
        user_id INTEGER NOT NULL,
        customer_name TEXT NOT NULL,
        package_id INTEGER NOT NULL,
        package_name TEXT NOT NULL,
        price_per_guest REAL NOT NULL,
        event_date TEXT NOT NULL,
        event_time TEXT NOT NULL,
        num_guest INTEGER NOT NULL,
        service_customization TEXT NOT NULL,
        service_charge REAL NOT NULL DEFAULT 0.0,
        total_price REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'Confirmed',
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE,
        FOREIGN KEY (package_id) REFERENCES menu_packages (package_id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    await db.insert('users', {
      'full_name': 'Velora Admin',
      'email': 'admin@velora.com',
      'phone': '+60123456789',
      'password': 'admin123',
      'role': 'admin',
      'status': 'Active',
    });

    final liyanaId = await db.insert('users', {
      'full_name': 'Nur Liyana Najwa',
      'email': 'liyana@gmail.com',
      'phone': '+60192239615',
      'password': 'user123',
      'role': 'customer',
      'status': 'Active',
    });

    final ahmadId = await db.insert('users', {
      'full_name': 'Ahmad Izzat',
      'email': 'izzat@gmail.com',
      'phone': '+60178821904',
      'password': 'user123',
      'role': 'customer',
      'status': 'Inactive',
    });

    final pkg1 = await db.insert('menu_packages', {
      'package_name': 'Royal French Cuisine',
      'description':
          '8-course haute French degustation featuring Wagyu tenderloin, truffle veloute & sommelier mocktail pairing.',
      'category': 'Fine Dining',
      'price_per_guest': 250.00,
      'image_url': 'assets/images/royal_french.png',
      'courses_summary':
          'Amuse-Bouche, Truffle Veloute, Seared Scallop, A5 Wagyu Tenderloin, Valrhona Souffle',
    });

    final pkg2 = await db.insert('menu_packages', {
      'package_name': 'Royal Buffet Package',
      'description':
          'Opulent private banquet buffet with live carving stations, seafood on ice & artisanal desserts.',
      'category': 'Buffet',
      'price_per_guest': 45.00,
      'image_url': 'assets/images/royal_buffet.png',
      'courses_summary':
          '18 International Signatures, Live Roast Carving, Fresh Seafood Bar, Dessert Atelier',
    });

    final pkg3 = await db.insert('menu_packages', {
      'package_name': 'Executive Hi-Tea Set',
      'description':
          'Refined afternoon reception with handcrafted savouries, scones, macarons & single-estate teas.',
      'category': 'Hi-Tea',
      'price_per_guest': 28.00,
      'image_url': 'assets/images/executive_hitea.png',
      'courses_summary':
          'Smoked Salmon Brioche, Truffle Egg Tartlet, Clotted Cream Scones, French Macarons',
    });

    await db.insert('menu_packages', {
      'package_name': 'Grand Gala Dinner Set',
      'description':
          '7-course black-tie plated dinner tailored for prestigious private celebrations and anniversaries.',
      'category': 'Gala Dinner',
      'price_per_guest': 65.00,
      'image_url': 'assets/images/grand_gala.png',
      'courses_summary':
          'Lobster Bisque, Herb-Crusted Lamb Rack, Saffron Risotto, Gold Leaf Opera Cake',
    });

    await db.insert('menu_packages', {
      'package_name': 'Seminar Catering',
      'description':
          'Executive corporate luncheon & refreshment package with dedicated butler service.',
      'category': 'Corporate',
      'price_per_guest': 35.00,
      'image_url': 'assets/images/seminar_catering.png',
      'courses_summary':
          'Morning Coffee Break, 6-Dish Executive Buffet Lunch, Afternoon Pastries',
    });

    await db.insert('reservations', {
      'booking_ref': 'BK-2026-089',
      'user_id': liyanaId,
      'customer_name': 'Nur Liyana Najwa',
      'package_id': pkg2,
      'package_name': 'Royal Buffet Package',
      'price_per_guest': 45.00,
      'event_date': '2026-12-20',
      'event_time': '7:30 PM',
      'num_guest': 100,
      'service_customization': 'Floral Table Centerpiece & Butler (+RM 300)',
      'service_charge': 300.00,
      'total_price': 4800.00,
      'status': 'Confirmed',
    });

    await db.insert('reservations', {
      'booking_ref': 'BK-2026-090',
      'user_id': ahmadId,
      'customer_name': 'Ahmad Izzat',
      'package_id': pkg3,
      'package_name': 'Executive Hi-Tea Set',
      'price_per_guest': 28.00,
      'event_date': '2027-01-22',
      'event_time': '3:00 PM',
      'num_guest': 20,
      'service_customization': 'Standard Table Setting',
      'service_charge': 0.00,
      'total_price': 560.00,
      'status': 'Confirmed',
    });

    await db.insert('reservations', {
      'booking_ref': 'BK-2026-041',
      'user_id': liyanaId,
      'customer_name': 'Nur Liyana Najwa',
      'package_id': pkg1,
      'package_name': 'Royal French Cuisine',
      'price_per_guest': 250.00,
      'event_date': '2026-08-14',
      'event_time': '8:00 PM',
      'num_guest': 4,
      'service_customization': 'Private Violinist (+RM 200)',
      'service_charge': 200.00,
      'total_price': 1200.00,
      'status': 'Completed',
    });
  }

  Future<UserModel?> loginUser(String identifier, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: '(email = ? OR phone = ?) AND password = ?',
      whereArgs: [identifier.trim(), identifier.trim(), password],
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> registerUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users', orderBy: 'user_id ASC');
    return result.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<int> updateUserStatus(int userId, String status) async {
    final db = await database;
    return await db.update(
      'users',
      {'status': status},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteUser(int userId) async {
    final db = await database;
    return await db.delete('users', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<List<MenuPackageModel>> getAllPackages() async {
    final db = await database;
    final result = await db.query('menu_packages', orderBy: 'package_id ASC');
    return result.map((e) => MenuPackageModel.fromMap(e)).toList();
  }

  Future<int> insertPackage(MenuPackageModel pkg) async {
    final db = await database;
    return await db.insert('menu_packages', pkg.toMap());
  }

  Future<int> updatePackage(MenuPackageModel pkg) async {
    final db = await database;
    return await db.update(
      'menu_packages',
      pkg.toMap(),
      where: 'package_id = ?',
      whereArgs: [pkg.packageId],
    );
  }

  Future<int> deletePackage(int packageId) async {
    final db = await database;
    return await db.delete(
      'menu_packages',
      where: 'package_id = ?',
      whereArgs: [packageId],
    );
  }

  Future<int> insertReservation(ReservationModel res) async {
    final db = await database;
    return await db.insert('reservations', res.toMap());
  }

  Future<List<ReservationModel>> getReservationsByUser(int userId) async {
    final db = await database;
    final result = await db.query(
      'reservations',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'event_date ASC',
    );
    return result.map((e) => ReservationModel.fromMap(e)).toList();
  }

  Future<List<ReservationModel>> getAllReservations() async {
    final db = await database;
    final result = await db.query('reservations', orderBy: 'event_date ASC');
    return result.map((e) => ReservationModel.fromMap(e)).toList();
  }

  Future<int> updateReservation(ReservationModel res) async {
    final db = await database;
    return await db.update(
      'reservations',
      res.toMap(),
      where: 'reservation_id = ?',
      whereArgs: [res.reservationId],
    );
  }

  Future<int> cancelReservation(int reservationId) async {
    final db = await database;
    return await db.update(
      'reservations',
      {'status': 'Cancelled'},
      where: 'reservation_id = ?',
      whereArgs: [reservationId],
    );
  }
}
