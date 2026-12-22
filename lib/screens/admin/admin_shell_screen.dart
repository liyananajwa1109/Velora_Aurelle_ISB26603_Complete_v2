import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/menu_package_model.dart';
import '../../models/reservation_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/package_image_widget.dart';
import 'admin_package_form_screen.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  static const Color _bgCanvas = Color(0xFFF6F4EF);
  static const Color _cardSurface = Color(0xFFFFFFFF);
  static const Color _inkDark = Color(0xFF181820);
  static const Color _inkMuted = Color(0xFF636374);
  static const Color _goldAccent = Color(0xFFB88E2F);
  static const Color _goldSoft = Color(0xFFFBF5E6);
  static const Color _borderSoft = Color(0xFFE6E0D3);

  int _selectedNavIndex = 0; // 0 = Packages, 1 = Users, 2 = Reservations
  String _userSearch = '';
  String _userRoleFilter = 'All'; // 'All' | 'Customer' | 'Admin'
  String _reservationFilter = 'All';
  bool _sortAscending = false;

  final NumberFormat _currencyFmt = NumberFormat.currency(
    locale: 'en_MY',
    symbol: 'RM ',
    decimalDigits: 2,
  );

  final NumberFormat _wholeRmFmt = NumberFormat.currency(
    locale: 'en_MY',
    symbol: 'RM ',
    decimalDigits: 0,
  );

  bool _isAdminRole(UserModel user) =>
      user.role.trim().toLowerCase() == 'admin';

  Future<void> _handleLogout(BuildContext context, AppProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Log Out',
          style: TextStyle(fontWeight: FontWeight.w700, color: _inkDark),
        ),
        content: const Text(
          'Are you sure you want to log out and return to the guest page?',
          style: TextStyle(color: _inkMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: _inkMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _inkDark,
              foregroundColor: _cardSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    await provider.logout();
    if (!mounted) return;

    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    final allUsers = provider.allUsers;
    final adminCount = allUsers.where(_isAdminRole).length;
    final customerCount = allUsers.length - adminCount;

    final filteredUsers = allUsers.where((u) {
      final matchesRole = _userRoleFilter == 'All'
          ? true
          : _userRoleFilter == 'Admin'
          ? _isAdminRole(u)
          : !_isAdminRole(u);

      if (!matchesRole) return false;
      if (_userSearch.trim().isEmpty) return true;
      final q = _userSearch.trim().toLowerCase();
      return u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.role.toLowerCase().contains(q);
    }).toList();

    final reservations = provider.allReservations.where((r) {
      if (_reservationFilter == 'All') return true;
      return r.status.toLowerCase() == _reservationFilter.toLowerCase();
    }).toList()
      ..sort((a, b) {
        final cmp = a.eventDate.compareTo(b.eventDate);
        return _sortAscending ? cmp : -cmp;
      });

    return Scaffold(
      backgroundColor: _bgCanvas,
      body: SafeArea(
        child: _buildCurrentView(
          context,
          provider,
          allUsers.length,
          customerCount,
          adminCount,
          filteredUsers,
          reservations,
        ),
      ),
      floatingActionButton: _selectedNavIndex == 0
          ? FloatingActionButton.extended(
        backgroundColor: _inkDark,
        foregroundColor: _cardSurface,
        elevation: 3,
        onPressed: () => _openPackageForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Package',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      )
          : null,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildCurrentView(
      BuildContext context,
      AppProvider provider,
      int totalUsers,
      int customerCount,
      int adminCount,
      List<UserModel> filteredUsers,
      List<ReservationModel> reservations,
      ) {
    if (_selectedNavIndex == 0) {
      return _buildPackagesTab(context, provider, provider.allPackages);
    }
    if (_selectedNavIndex == 1) {
      return _buildUsersTab(
        context,
        provider,
        totalUsers,
        customerCount,
        adminCount,
        filteredUsers,
      );
    }
    return _buildReservationsTab(context, provider, reservations);
  }

  // ---------------------------------------------------------------------------
  // 1. MANAGE MENU PACKAGES
  // ---------------------------------------------------------------------------
  Widget _buildPackagesTab(
      BuildContext context,
      AppProvider provider,
      List<MenuPackageModel> packages,
      ) {
    final activeBookings = provider.allReservations
        .where((r) => r.status.toLowerCase() != 'cancelled')
        .length;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'VELORA AURELLE • ADMIN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: _goldAccent,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Menu Packages',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: _inkDark,
                        ),
                      ),
                    ],
                  ),
                ),
                _IconActionTile(
                  icon: Icons.add_rounded,
                  tooltip: 'Add Package',
                  onTap: () => _openPackageForm(context),
                ),
                const SizedBox(width: 8),
                _IconActionTile(
                  icon: Icons.logout_rounded,
                  tooltip: 'Log Out',
                  onTap: () => _handleLogout(context, provider),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _inkDark,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: _inkDark.withOpacity(0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _DarkMetricItem(
                      label: 'Active Packages',
                      value: '${packages.length}',
                      icon: Icons.restaurant_menu_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: Colors.white.withOpacity(0.15),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _DarkMetricItem(
                      label: 'Active Bookings',
                      value: '$activeBookings',
                      icon: Icons.event_available_rounded,
                      valueColor: const Color(0xFFF3D47E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (packages.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyPlaceholder(
              icon: Icons.restaurant_menu_rounded,
              title: 'No packages yet',
              subtitle: 'Tap "+ Add Package" to create your first dining menu.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
            sliver: SliverList.separated(
              itemCount: packages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final pkg = packages[index];
                return Container(
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      PackageImageWidget(
                        imageUrl: pkg.imageUrl,
                        width: 92,
                        height: 92,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _goldSoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                pkg.category.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                  color: _goldAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              pkg.packageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _inkDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_currencyFmt.format(pkg.pricePerGuest)} / guest',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _inkMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _MiniActionChip(
                                  label: 'Edit',
                                  icon: Icons.edit_outlined,
                                  bgColor: const Color(0xFFEAF1FB),
                                  fgColor: const Color(0xFF1D4ED8),
                                  onTap: () => _openPackageForm(
                                    context,
                                    existing: pkg,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _MiniActionChip(
                                  label: 'Delete',
                                  icon: Icons.delete_outline_rounded,
                                  bgColor: const Color(0xFFFDECEC),
                                  fgColor: const Color(0xFFB91C1C),
                                  onTap: () => _confirmDeletePackage(
                                    context,
                                    provider,
                                    pkg,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. MANAGE USER ACCOUNTS (WITH INTERACTIVE ROLE FILTER DASHBOARD)
  // ---------------------------------------------------------------------------
  Widget _buildUsersTab(
      BuildContext context,
      AppProvider provider,
      int totalUsers,
      int customerCount,
      int adminCount,
      List<UserModel> users,
      ) {
    final adminName = provider.currentUser?.fullName ?? 'Admin Account';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'VELORA AURELLE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.6,
                              color: _goldAccent,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'User Directory',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: _inkDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _IconActionTile(
                      icon: Icons.logout_rounded,
                      tooltip: 'Log Out',
                      onTap: () => _handleLogout(context, provider),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderSoft),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 15,
                        color: _goldAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Signed in as $adminName',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _inkDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _RoleFilterCard(
                        label: 'All Users',
                        count: totalUsers,
                        icon: Icons.groups_rounded,
                        isSelected: _userRoleFilter == 'All',
                        onTap: () => setState(() => _userRoleFilter = 'All'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RoleFilterCard(
                        label: 'Customers',
                        count: customerCount,
                        icon: Icons.person_outline_rounded,
                        isSelected: _userRoleFilter == 'Customer',
                        onTap: () =>
                            setState(() => _userRoleFilter = 'Customer'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RoleFilterCard(
                        label: 'Admins',
                        count: adminCount,
                        icon: Icons.admin_panel_settings_outlined,
                        isSelected: _userRoleFilter == 'Admin',
                        onTap: () => setState(() => _userRoleFilter = 'Admin'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (val) => setState(() => _userSearch = val),
                  decoration: InputDecoration(
                    hintText: 'Search by name or email',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: _cardSurface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _borderSoft),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _borderSoft),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (users.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyPlaceholder(
              icon: Icons.people_outline_rounded,
              title: 'No matching accounts',
              subtitle: 'Try switching the filter card or changing your search.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            sliver: SliverList.separated(
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final user = users[index];
                final isActive = user.status.toLowerCase() == 'active';
                final isAdmin = _isAdminRole(user);

                return Container(
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.025),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: isAdmin ? _inkDark : _goldSoft,
                        child: Text(
                          user.fullName.isNotEmpty
                              ? user.fullName[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isAdmin
                                ? const Color(0xFFF3D47E)
                                : _goldAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    user.fullName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: _inkDark,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? const Color(0xFFE7F6EC)
                                        : const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    user.status,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isActive
                                          ? const Color(0xFF15803D)
                                          : _inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _inkMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isAdmin
                                        ? const Color(0xFFEEE8DA)
                                        : const Color(0xFFEAF1FB),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    user.role.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isAdmin
                                          ? _inkDark
                                          : const Color(0xFF1D4ED8),
                                    ),
                                  ),
                                ),
                                Text(
                                  user.phone,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _inkMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _MiniActionChip(
                                  label: isActive ? 'Set Inactive' : 'Activate',
                                  icon: Icons.sync_rounded,
                                  bgColor: const Color(0xFFEAF6EE),
                                  fgColor: const Color(0xFF15803D),
                                  onTap: () => provider.toggleUserStatus(user),
                                ),
                                const SizedBox(width: 8),
                                if (user.userId != null)
                                  _MiniActionChip(
                                    label: 'Delete',
                                    icon: Icons.delete_outline_rounded,
                                    bgColor: const Color(0xFFFDECEC),
                                    fgColor: const Color(0xFFB91C1C),
                                    onTap: () => provider.deleteUserAccount(
                                      user.userId!,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. VIEW & MANAGE CUSTOMER RESERVATIONS
  // ---------------------------------------------------------------------------
  Widget _buildReservationsTab(
      BuildContext context,
      AppProvider provider,
      List<ReservationModel> reservations,
      ) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'VELORA AURELLE • ADMIN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: _goldAccent,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Customer Reservations',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: _inkDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _IconActionTile(
                      icon: Icons.logout_rounded,
                      tooltip: 'Log Out',
                      onTap: () => _handleLogout(context, provider),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.filter_list_rounded,
                      size: 18,
                      color: _inkDark,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Filter:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _inkDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: _cardSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _borderSoft),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _reservationFilter,
                          items: const [
                            DropdownMenuItem(value: 'All', child: Text('All')),
                            DropdownMenuItem(
                              value: 'Confirmed',
                              child: Text('Confirmed'),
                            ),
                            DropdownMenuItem(
                              value: 'Pending',
                              child: Text('Pending'),
                            ),
                            DropdownMenuItem(
                              value: 'Cancelled',
                              child: Text('Cancelled'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _reservationFilter = v);
                            }
                          },
                        ),
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _cardSurface,
                        foregroundColor: _inkDark,
                        side: const BorderSide(color: _borderSoft),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () =>
                          setState(() => _sortAscending = !_sortAscending),
                      icon: Icon(
                        _sortAscending
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        size: 16,
                      ),
                      label: const Text(
                        'Date Sort',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (reservations.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyPlaceholder(
              icon: Icons.event_note_outlined,
              title: 'No reservations found',
              subtitle: 'Bookings matching your filter will appear here.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            sliver: SliverList.separated(
              itemCount: reservations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final res = reservations[index];
                final isCancelled = res.status.toLowerCase() == 'cancelled';
                return Container(
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.025),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${res.bookingRef}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _goldAccent,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isCancelled
                                  ? const Color(0xFFFDECEC)
                                  : const Color(0xFFE7F6EC),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              res.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isCancelled
                                    ? const Color(0xFFB91C1C)
                                    : const Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Customer: ${res.customerName}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Package: ${res.packageName} (${res.numGuest} guests)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Date: ${res.eventDate}, ${res.eventTime}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Total: ${_wholeRmFmt.format(res.totalPrice)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _inkDark,
                        ),
                      ),
                      const Divider(height: 18, color: _borderSoft),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _MiniActionChip(
                            label: 'Details',
                            icon: Icons.visibility_outlined,
                            bgColor: const Color(0xFFEAF6EE),
                            fgColor: const Color(0xFF15803D),
                            onTap: () => _showReservationDetails(context, res),
                          ),
                          const SizedBox(width: 8),
                          if (!isCancelled && res.reservationId != null)
                            _MiniActionChip(
                              label: 'Cancel',
                              icon: Icons.cancel_outlined,
                              bgColor: const Color(0xFFFDECEC),
                              fgColor: const Color(0xFFB91C1C),
                              onTap: () => provider.cancelExistingReservation(
                                res.reservationId!,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: _cardSurface,
        border: Border(top: BorderSide(color: _borderSoft)),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedNavIndex,
        onTap: (idx) => setState(() => _selectedNavIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: _cardSurface,
        selectedItemColor: _inkDark,
        unselectedItemColor: _inkMuted,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2_rounded),
            label: 'Packages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            activeIcon: Icon(Icons.group_rounded),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment_rounded),
            label: 'Reservations',
          ),
        ],
      ),
    );
  }

  Future<void> _openPackageForm(
      BuildContext context, {
        MenuPackageModel? existing,
      }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminPackageFormScreen(existingPackage: existing),
      ),
    );
  }

  Future<void> _confirmDeletePackage(
      BuildContext context,
      AppProvider provider,
      MenuPackageModel pkg,
      ) async {
    if (pkg.packageId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Menu Package'),
        content: Text('Delete "${pkg.packageName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await provider.deleteMenuPackage(pkg.packageId!);
    }
  }

  void _showReservationDetails(
      BuildContext context,
      ReservationModel res,
      ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Booking #${res.bookingRef}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer: ${res.customerName}'),
            const SizedBox(height: 4),
            Text('Package: ${res.packageName}'),
            const SizedBox(height: 4),
            Text('Schedule: ${res.eventDate} • ${res.eventTime}'),
            const SizedBox(height: 4),
            Text('Guests: ${res.numGuest}'),
            const SizedBox(height: 4),
            Text('Service: ${res.serviceCustomization}'),
            const SizedBox(height: 6),
            Text(
              'Total: ${_currencyFmt.format(res.totalPrice)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _DarkMetricItem extends StatelessWidget {
  const _DarkMetricItem({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor = Colors.white,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFFF3D47E)),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleFilterCard extends StatelessWidget {
  const _RoleFilterCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? _AdminShellScreenState._inkDark
          : _AdminShellScreenState._cardSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? _AdminShellScreenState._goldAccent
                  : _AdminShellScreenState._borderSoft,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? const Color(0xFFF3D47E)
                    : _AdminShellScreenState._goldAccent,
              ),
              const SizedBox(height: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? Colors.white
                      : _AdminShellScreenState._inkDark,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.white70
                      : _AdminShellScreenState._inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconActionTile extends StatelessWidget {
  const _IconActionTile({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _AdminShellScreenState._cardSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _AdminShellScreenState._borderSoft),
          ),
          child: Icon(icon, size: 20, color: _AdminShellScreenState._inkDark),
        ),
      ),
    );
  }
}

class _MiniActionChip extends StatelessWidget {
  const _MiniActionChip({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fgColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: _AdminShellScreenState._inkMuted),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _AdminShellScreenState._inkDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: _AdminShellScreenState._inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}