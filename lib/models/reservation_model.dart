class ReservationModel {
  final int? reservationId;
  final String bookingRef;
  final int userId;
  final String customerName;
  final int packageId;
  final String packageName;
  final double pricePerGuest;
  final String eventDate;
  final String eventTime;
  final int numGuest;
  final String serviceCustomization;
  final double serviceCharge;
  final double totalPrice;
  final String status;

  ReservationModel({
    this.reservationId,
    required this.bookingRef,
    required this.userId,
    required this.customerName,
    required this.packageId,
    required this.packageName,
    required this.pricePerGuest,
    required this.eventDate,
    required this.eventTime,
    required this.numGuest,
    this.serviceCustomization = 'Standard Table Setting',
    this.serviceCharge = 0.0,
    required this.totalPrice,
    this.status = 'Confirmed',
  });

  Map<String, dynamic> toMap() {
    return {
      'reservation_id': reservationId,
      'booking_ref': bookingRef,
      'user_id': userId,
      'customer_name': customerName,
      'package_id': packageId,
      'package_name': packageName,
      'price_per_guest': pricePerGuest,
      'event_date': eventDate,
      'event_time': eventTime,
      'num_guest': numGuest,
      'service_customization': serviceCustomization,
      'service_charge': serviceCharge,
      'total_price': totalPrice,
      'status': status,
    };
  }

  factory ReservationModel.fromMap(Map<String, dynamic> map) {
    return ReservationModel(
      reservationId: map['reservation_id'] as int?,
      bookingRef: map['booking_ref'] as String,
      userId: map['user_id'] as int,
      customerName: (map['customer_name'] as String?) ?? 'Guest',
      packageId: map['package_id'] as int,
      packageName: map['package_name'] as String,
      pricePerGuest: (map['price_per_guest'] as num).toDouble(),
      eventDate: map['event_date'] as String,
      eventTime: map['event_time'] as String,
      numGuest: map['num_guest'] as int,
      serviceCustomization:
          (map['service_customization'] as String?) ?? 'Standard Table Setting',
      serviceCharge: (map['service_charge'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (map['total_price'] as num).toDouble(),
      status: (map['status'] as String?) ?? 'Confirmed',
    );
  }
}
