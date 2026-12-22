import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/menu_package_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/package_image_widget.dart';

class BookingSummaryScreen extends StatelessWidget {
  final Map<String, dynamic> bookingData;
  const BookingSummaryScreen({super.key, required this.bookingData});

  @override
  Widget build(BuildContext context) {
    final MenuPackageModel pkg = bookingData['package'] as MenuPackageModel;
    final String eventDate = bookingData['eventDate'] as String;
    final String eventTime = bookingData['eventTime'] as String;
    final int numGuest = bookingData['numGuest'] as int;
    final String serviceCustomization = bookingData['serviceCustomization'] as String;
    final double serviceCharge = bookingData['serviceCharge'] as double;
    final double totalPrice = bookingData['totalPrice'] as double;
    final double basePrice = pkg.pricePerGuest * numGuest;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking Summary'),
            Text('Please review your reservation details',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('[1. Selected Menu Package]',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            PackageImageWidget(
              imageUrl: pkg.imageUrl,
              height: 155,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(height: 10),
            Text(pkg.packageName.toUpperCase(),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price Per Guest'),
                Text('RM ${pkg.pricePerGuest.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),
            const Text('[2. Event Information]',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _infoRow('Event Date:', eventDate),
            _infoRow('Event Time:', eventTime),
            _infoRow('Number of Guests:', '$numGuest Guests'),
            const Divider(height: 24),
            const Text('[3. Service Customization]',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _infoRow('Selected Services:', serviceCustomization),
            const Divider(height: 24),
            const Text('[4. Payment Summary]',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _infoRow('Base Price (RM ${pkg.pricePerGuest.toStringAsFixed(0)} x $numGuest):',
                'RM ${basePrice.toStringAsFixed(2)}'),
            _infoRow('Service Customization Charges:',
                'RM ${serviceCharge.toStringAsFixed(2)}'),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('TOTAL PRICE',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Text('RM ${totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('EDIT'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final created =
                          await context.read<AppProvider>().createReservation(
                                package: pkg,
                                eventDate: eventDate,
                                eventTime: eventTime,
                                numGuest: numGuest,
                                serviceCustomization: serviceCustomization,
                                serviceCharge: serviceCharge,
                              );
                      if (context.mounted) {
                        context.go('/booking-confirmed', extra: created);
                      }
                    },
                    child: const Text('CONFIRM'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
