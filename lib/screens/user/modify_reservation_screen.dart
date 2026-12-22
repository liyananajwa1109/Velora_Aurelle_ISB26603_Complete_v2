import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/menu_package_model.dart';
import '../../models/reservation_model.dart';
import '../../providers/app_provider.dart';

class ModifyReservationScreen extends StatefulWidget {
  final ReservationModel reservation;
  const ModifyReservationScreen({super.key, required this.reservation});

  @override
  State<ModifyReservationScreen> createState() => _ModifyReservationScreenState();
}

class _ModifyReservationScreenState extends State<ModifyReservationScreen> {
  late int _selectedPackageId;
  late String _eventDate;
  late String _eventTime;
  late int _numGuest;

  @override
  void initState() {
    super.initState();
    _selectedPackageId = widget.reservation.packageId;
    _eventDate = widget.reservation.eventDate;
    _eventTime = widget.reservation.eventTime;
    _numGuest = widget.reservation.numGuest;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final packages = provider.allPackages;
    final selectedPkg = packages.firstWhere(
      (p) => p.packageId == _selectedPackageId,
      orElse: () => MenuPackageModel(
        packageId: widget.reservation.packageId,
        packageName: widget.reservation.packageName,
        description: '',
        category: 'Fine Dining',
        pricePerGuest: widget.reservation.pricePerGuest,
        imageUrl: '',
      ),
    );

    final recalculatedTotal =
        (selectedPkg.pricePerGuest * _numGuest) + widget.reservation.serviceCharge;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_circle_left_outlined, size: 28),
          onPressed: () => context.pop(),
        ),
        title: const Text('Modify Reservation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardMint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Menu Package:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _selectedPackageId,
                decoration: const InputDecoration(fillColor: Colors.white),
                items: packages
                    .map((p) => DropdownMenuItem(
                          value: p.packageId,
                          child: Text(
                              '${p.packageName} (RM ${p.pricePerGuest.toStringAsFixed(0)}/pax)'),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPackageId = val);
                },
              ),
              const SizedBox(height: 16),
              const Text('Event Date & Time:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(_eventDate),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(const Duration(days: 3)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2028),
                        );
                        if (picked != null) {
                          setState(() =>
                              _eventDate = DateFormat('yyyy-MM-dd').format(picked));
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                      icon: const Icon(Icons.access_time, size: 18),
                      label: Text(_eventTime),
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: const TimeOfDay(hour: 19, minute: 30),
                        );
                        if (picked != null && context.mounted) {
                          setState(() => _eventTime = picked.format(context));
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Number of Guests:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: [1, 2, 4, 6, 10, 20, 30, 50, 80, 100, 150].contains(_numGuest)
                    ? _numGuest
                    : 10,
                decoration: const InputDecoration(fillColor: Colors.white),
                items: [1, 2, 4, 6, 10, 20, 30, 50, 80, 100, 150]
                    .map((n) => DropdownMenuItem(value: n, child: Text('$n Guests')))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _numGuest = val);
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL PRICE:',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  Text('RM ${recalculatedTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 22),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB7E4C7),
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () async {
                    final updated = ReservationModel(
                      reservationId: widget.reservation.reservationId,
                      bookingRef: widget.reservation.bookingRef,
                      userId: widget.reservation.userId,
                      customerName: widget.reservation.customerName,
                      packageId: selectedPkg.packageId!,
                      packageName: selectedPkg.packageName,
                      pricePerGuest: selectedPkg.pricePerGuest,
                      eventDate: _eventDate,
                      eventTime: _eventTime,
                      numGuest: _numGuest,
                      serviceCustomization: widget.reservation.serviceCustomization,
                      serviceCharge: widget.reservation.serviceCharge,
                      totalPrice: recalculatedTotal,
                      status: widget.reservation.status,
                    );
                    await context
                        .read<AppProvider>()
                        .updateExistingReservation(updated);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reservation updated successfully!')),
                      );
                      context.pop();
                    }
                  },
                  child: const Text('Save Changes',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
