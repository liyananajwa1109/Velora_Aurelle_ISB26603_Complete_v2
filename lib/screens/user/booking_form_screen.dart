import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/menu_package_model.dart';
import '../../providers/app_provider.dart';

class BookingFormScreen extends StatefulWidget {
  final MenuPackageModel initialPackage;
  const BookingFormScreen({super.key, required this.initialPackage});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  late MenuPackageModel _selectedPackage;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final _guestCtrl = TextEditingController(text: '4');

  final Map<String, double> _serviceOptions = {
    'Standard Table Setting (Included)': 0.0,
    'Floral Centerpiece & Butler (+RM 300)': 300.0,
    'Live Violinist & Sommelier (+RM 500)': 500.0,
  };
  String _selectedService = 'Standard Table Setting (Included)';

  @override
  void initState() {
    super.initState();
    _selectedPackage = widget.initialPackage;
  }

  @override
  void dispose() {
    _guestCtrl.dispose();
    super.dispose();
  }

  int get _numGuests => int.tryParse(_guestCtrl.text.trim()) ?? 0;
  double get _basePrice => _selectedPackage.pricePerGuest * _numGuests;
  double get _serviceCharge => _serviceOptions[_selectedService] ?? 0.0;
  double get _totalPrice => _basePrice + _serviceCharge;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 3)),
      firstDate: now,
      lastDate: DateTime(2028),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 19, minute: 30),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _proceedToSummary() {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both Event Date and Event Time.')),
      );
      return;
    }
    if (_numGuests <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid number of guests (at least 1).')),
      );
      return;
    }

    context.push('/booking-summary', extra: {
      'package': _selectedPackage,
      'eventDate': DateFormat('yyyy-MM-dd').format(_selectedDate!),
      'eventTime': _selectedTime!.format(context),
      'numGuest': _numGuests,
      'serviceCustomization': _selectedService,
      'serviceCharge': _serviceCharge,
      'totalPrice': _totalPrice,
    });
  }

  @override
  Widget build(BuildContext context) {
    final allPackages = context.watch<AppProvider>().allPackages;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_circle_left_outlined, size: 28),
          onPressed: () => context.pop(),
        ),
        title: const Text('Book Menu Package'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Menu Package:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              value: _selectedPackage.packageId,
              items: allPackages
                  .map((p) => DropdownMenuItem(
                        value: p.packageId,
                        child: Text(p.packageName),
                      ))
                  .toList(),
              onChanged: (id) {
                final found = allPackages.firstWhere((p) => p.packageId == id);
                setState(() => _selectedPackage = found);
              },
            ),
            const SizedBox(height: 14),
            const Text('Selected Package:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5E5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selectedPackage.packageName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('RM ${_selectedPackage.pricePerGuest.toStringAsFixed(2)}   Per Guest'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text('Event Date:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _selectedDate == null
                      ? 'DD/MM/YYYY'
                      : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Event Time:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickTime,
              child: InputDecorator(
                decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.access_time),
                ),
                child: Text(
                  _selectedTime == null
                      ? 'Select event time'
                      : _selectedTime!.format(context),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Number of Guests:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _guestCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'Enter number of Guests'),
            ),
            const SizedBox(height: 14),
            const Text('Service Customization:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedService,
              isExpanded: true,
              items: _serviceOptions.keys
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedService = val);
              },
            ),
            const SizedBox(height: 22),
            const Text('Price Summary',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    'Base price (${_selectedPackage.pricePerGuest.toStringAsFixed(0)} x $_numGuests)'),
                Text('RM ${_basePrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Service charge'),
                Text('RM ${_serviceCharge.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Price',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                Text('RM ${_totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _proceedToSummary,
                child: const Text('Proceed to Confirm'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
