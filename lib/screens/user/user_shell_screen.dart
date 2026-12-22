import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/menu_package_model.dart';
import '../../models/reservation_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/package_image_widget.dart';

class UserShellScreen extends StatefulWidget {
  const UserShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<UserShellScreen> createState() => _UserShellScreenState();
}

class _UserShellScreenState extends State<UserShellScreen> {
  static const Color _bgCanvas = Color(0xFFF6F4EF);
  static const Color _cardSurface = Color(0xFFFFFFFF);
  static const Color _inkDark = Color(0xFF181820);
  static const Color _inkMuted = Color(0xFF636374);
  static const Color _goldAccent = Color(0xFFB88E2F);
  static const Color _goldSoft = Color(0xFFFBF5E6);
  static const Color _borderSoft = Color(0xFFE6E0D3);

  static const List<String> _categories = [
    'All',
    'Buffet',
    'Hi-Tea',
    'Gala Dinner',
    'Seminar Catering',
    'Private Dining',
  ];

  static const List<String> _reservationFilters = [
    'All',
    'Confirmed',
    'Cancelled',
    'Completed',
  ];

  late int _selectedIndex;
  String _reservationFilter = 'All';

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

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 2);
  }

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

    return Scaffold(
      backgroundColor: _bgCanvas,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildMenuTab(context, provider),
            _buildReservationsTab(context, provider),
            _buildProfileTab(context, provider),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: _cardSurface,
          border: Border(top: BorderSide(color: _borderSoft)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (idx) => setState(() => _selectedIndex = idx),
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
              icon: Icon(Icons.restaurant_menu_outlined),
              activeIcon: Icon(Icons.restaurant_menu_rounded),
              label: 'Menu',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded),
              label: 'Reservations',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. MENU TAB
  // ---------------------------------------------------------------------------
  Widget _buildMenuTab(BuildContext context, AppProvider provider) {
    final packages = provider.filteredPackages;
    final allPackages = provider.allPackages;
    final lowestPrice = allPackages.isEmpty
        ? null
        : allPackages
        .map((p) => p.pricePerGuest)
        .reduce((a, b) => a < b ? a : b);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VELORA AURELLE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: _goldAccent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  provider.currentUser != null
                      ? 'Welcome, ${provider.currentUser!.fullName.split(' ').first}'
                      : 'Curated Menu',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _inkDark,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _inkDark,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: _inkDark.withOpacity(0.16),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PACKAGES AVAILABLE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${allPackages.length} Menus',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: Colors.white.withOpacity(0.15),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'STARTING FROM',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: Color(0xFFF3D47E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              lowestPrice != null
                                  ? '${_wholeRmFmt.format(lowestPrice)}/pax'
                                  : '—',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFF3D47E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search buffet, hi-tea, courses...',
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
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final selected = provider.selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) => provider.setSelectedCategory(cat),
                        selectedColor: _inkDark,
                        backgroundColor: _cardSurface,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : _inkDark,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                          side: BorderSide(
                            color: selected ? _goldAccent : _borderSoft,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (packages.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(
              icon: Icons.restaurant_menu_rounded,
              title: 'No matching packages',
              subtitle: 'Try another category chip or clear your search term.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            sliver: SliverList.separated(
              itemCount: packages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final pkg = packages[index];
                return _PackageCard(
                  package: pkg,
                  priceLabel: '${_currencyFmt.format(pkg.pricePerGuest)} / guest',
                  onViewDetails: () => _showPackageDetailsSheet(context, pkg),
                  onReserve: () => context.push('/book', extra: pkg),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showPackageDetailsSheet(BuildContext context, MenuPackageModel pkg) {
    final desc = pkg.description.trim().isNotEmpty
        ? pkg.description.trim()
        : pkg.coursesSummary.trim();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _borderSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              PackageImageWidget(
                imageUrl: pkg.imageUrl,
                width: double.infinity,
                height: 190,
                borderRadius: BorderRadius.circular(16),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _goldSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      pkg.category.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: _goldAccent,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_currencyFmt.format(pkg.pricePerGuest)} / guest',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _inkDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                pkg.packageName,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: _inkDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                desc.isNotEmpty
                    ? desc
                    : 'Curated private dining and event menu prepared by Velora Aurelle.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: _inkMuted,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        foregroundColor: _inkDark,
                        side: const BorderSide(color: _borderSoft),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: _inkDark,
                        foregroundColor: const Color(0xFFF3D47E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/book', extra: pkg);
                      },
                      icon: const Icon(Icons.calendar_month_rounded, size: 18),
                      label: const Text(
                        'Reserve Package',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. RESERVATIONS TAB
  // ---------------------------------------------------------------------------
  Widget _buildReservationsTab(BuildContext context, AppProvider provider) {
    final list = provider.userReservations.where((r) {
      if (_reservationFilter == 'All') return true;
      return r.status.toLowerCase() == _reservationFilter.toLowerCase();
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VELORA AURELLE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: _goldAccent,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'My Reservations',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _inkDark,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _reservationFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final status = _reservationFilters[index];
                      final selected = _reservationFilter == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _reservationFilter = status),
                        selectedColor: _inkDark,
                        backgroundColor: _cardSurface,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : _inkDark,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                          side: BorderSide(
                            color: selected ? _goldAccent : _borderSoft,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(
              icon: Icons.event_busy_outlined,
              title: _reservationFilter == 'All'
                  ? 'No reservations yet'
                  : 'No $_reservationFilter reservations',
              subtitle: 'Reservations matching this filter will appear here.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            sliver: SliverList.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final res = list[index];
                final isCancelled = res.status.toLowerCase() == 'cancelled';
                final isCompleted = res.status.toLowerCase() == 'completed';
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
                                  : isCompleted
                                  ? _goldSoft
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
                                    : isCompleted
                                    ? _goldAccent
                                    : const Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        res.packageName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${res.eventDate} • ${res.eventTime} • ${res.numGuest} guests',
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
                          TextButton.icon(
                            onPressed: () =>
                                _showReservationDetails(context, res),
                            icon: const Icon(Icons.visibility_outlined, size: 16),
                            label: const Text('Details'),
                          ),
                          if (!isCancelled && !isCompleted) ...[
                            const SizedBox(width: 4),
                            TextButton.icon(
                              onPressed: () => context.push(
                                '/modify-reservation',
                                extra: res,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Modify'),
                            ),
                            if (res.reservationId != null) ...[
                              const SizedBox(width: 4),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFB91C1C),
                                ),
                                onPressed: () =>
                                    provider.cancelExistingReservation(
                                      res.reservationId!,
                                    ),
                                icon: const Icon(Icons.cancel_outlined, size: 16),
                                label: const Text('Cancel'),
                              ),
                            ],
                          ],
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
            Text('Package: ${res.packageName}'),
            const SizedBox(height: 4),
            Text('Date: ${res.eventDate} • ${res.eventTime}'),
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

  // ---------------------------------------------------------------------------
  // 3. PROFILE TAB
  // ---------------------------------------------------------------------------
  Widget _buildProfileTab(BuildContext context, AppProvider provider) {
    final user = provider.currentUser;
    final totalBookings = provider.userReservations.length;
    final activeBookings = provider.userReservations
        .where((r) => r.status.toLowerCase() != 'cancelled')
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        const Text(
          'VELORA AURELLE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: _goldAccent,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _inkDark,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _inkDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: _goldSoft,
                child: Text(
                  (user?.fullName.isNotEmpty == true)
                      ? user!.fullName[0].toUpperCase()
                      : 'G',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _goldAccent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? 'Guest Member',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user?.email ?? 'Signed in',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ProfileStatTile(
                label: 'Total Bookings',
                value: '$totalBookings',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProfileStatTile(
                label: 'Active Events',
                value: '$activeBookings',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: _cardSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _borderSoft),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.phone_outlined, color: _goldAccent),
                title: const Text('Phone Number'),
                subtitle: Text(user?.phone ?? '—'),
              ),
              const Divider(height: 1, color: _borderSoft),
              ListTile(
                leading: const Icon(Icons.badge_outlined, color: _goldAccent),
                title: const Text('Account Status'),
                subtitle: Text(user?.status ?? 'Active'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: _inkDark,
            foregroundColor: const Color(0xFFF3D47E),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () => _handleLogout(context, provider),
          icon: const Icon(Icons.logout_rounded),
          label: const Text(
            'Log Out',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.priceLabel,
    required this.onViewDetails,
    required this.onReserve,
  });

  final MenuPackageModel package;
  final String priceLabel;
  final VoidCallback onViewDetails;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    final desc = package.description.trim().isNotEmpty
        ? package.description.trim()
        : package.coursesSummary.trim();

    return Container(
      decoration: BoxDecoration(
        color: _UserShellScreenState._cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _UserShellScreenState._borderSoft),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PackageImageWidget(
            imageUrl: package.imageUrl,
            width: 96,
            height: 106,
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
                    color: _UserShellScreenState._goldSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    package.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: _UserShellScreenState._goldAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  package.packageName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _UserShellScreenState._inkDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  priceLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _UserShellScreenState._inkMuted,
                  ),
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _UserShellScreenState._inkMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          foregroundColor: _UserShellScreenState._inkDark,
                          side: const BorderSide(
                            color: _UserShellScreenState._borderSoft,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onViewDetails,
                        child: const Text(
                          'View Details',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          backgroundColor: _UserShellScreenState._inkDark,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onReserve,
                        child: const Text(
                          'Reserve',
                          style: TextStyle(fontSize: 12),
                        ),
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
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _UserShellScreenState._cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _UserShellScreenState._borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _UserShellScreenState._inkDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: _UserShellScreenState._inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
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
            Icon(icon, size: 42, color: _UserShellScreenState._inkMuted),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _UserShellScreenState._inkDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: _UserShellScreenState._inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}