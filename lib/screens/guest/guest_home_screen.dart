import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/menu_package_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/package_image_widget.dart';

class GuestHomeScreen extends StatelessWidget {
  const GuestHomeScreen({super.key});

  void _showPackageDetails(BuildContext context, MenuPackageModel pkg, bool isLoggedIn) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PackageImageWidget(
              imageUrl: pkg.imageUrl,
              height: 190,
              borderRadius: BorderRadius.circular(16),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    pkg.packageName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: Text(pkg.category),
                  backgroundColor: AppTheme.softChampagne,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'RM ${pkg.pricePerGuest.toStringAsFixed(2)} / guest',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9A7B1C),
              ),
            ),
            const SizedBox(height: 12),
            Text(pkg.description, style: const TextStyle(fontSize: 14, height: 1.4)),
            const SizedBox(height: 12),
            const Text('Included Courses:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(pkg.coursesSummary, style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  if (isLoggedIn) {
                    context.push('/book', extra: pkg);
                  } else {
                    context.push('/role-select');
                  }
                },
                child: Text(isLoggedIn ? 'Book This Package' : 'Login / Register to Book'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final packages = provider.filteredPackages;
    final categories = ['All', 'Fine Dining', 'Buffet', 'Hi-Tea', 'Gala Dinner', 'Corporate'];

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipOval(
            child: Image.asset('assets/logo/velora_logo.png', fit: BoxFit.cover),
          ),
        ),
        title: const Text('VELORA AURELLE'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.obsidian,
                side: const BorderSide(color: AppTheme.obsidian, width: 1.5),
                shape: const StadiumBorder(),
              ),
              onPressed: () => context.push('/role-select'),
              child: const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.obsidian,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.royalGold, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Browsing as Guest. Sign in or register to reserve private event packages.',
                    style: TextStyle(color: Colors.white, fontSize: 12.5),
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/role-select'),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(color: AppTheme.royalGold, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: provider.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search menu...',
                      prefixIcon: const Icon(Icons.search),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PopupMenuButton<String>(
                  onSelected: provider.setSelectedCategory,
                  itemBuilder: (ctx) => categories
                      .map((c) => PopupMenuItem(value: c, child: Text(c)))
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE4E4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_alt_outlined, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          provider.selectedCategory == 'All'
                              ? 'Filter'
                              : provider.selectedCategory,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: packages.isEmpty
                ? const Center(child: Text('No menu packages match your search.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: packages.length,
                    itemBuilder: (context, index) {
                      final pkg = packages[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        color: const Color(0xFFF9F9F9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PackageImageWidget(
                                imageUrl: pkg.imageUrl,
                                height: 165,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                pkg.packageName.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                pkg.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'RM ${pkg.pricePerGuest.toStringAsFixed(2)} / guest',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        shape: const StadiumBorder(),
                                      ),
                                      onPressed: () =>
                                          _showPackageDetails(context, pkg, false),
                                      child: const Text('View Details'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shape: const StadiumBorder(),
                                      ),
                                      onPressed: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Please login or register to book a package.'),
                                          ),
                                        );
                                        context.push('/role-select');
                                      },
                                      child: const Text('Book Now'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
