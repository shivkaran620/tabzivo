import 'booking_model.dart';

class ReservationResponseModel {
  final String id;
  final String branchId;
  final String? tableId;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final int partySize;
  final String? bookingPeriod;
  final String? startTime;
  final String? endTime;
  final String status;
  final String? depositAmount;
  final String? notes;
  final String? createdAt;
  final String? tableNumber;
  final String? branchName;
  final Map<String, dynamic>? branchAddress;
  final String? ticketNumber;
  final int? estimatedWaitMinutes;

  ReservationResponseModel({
    required this.id,
    required this.branchId,
    this.tableId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.partySize,
    this.bookingPeriod,
    this.startTime,
    this.endTime,
    required this.status,
    this.depositAmount,
    this.notes,
    this.createdAt,
    this.tableNumber,
    this.branchName,
    this.branchAddress,
    this.ticketNumber,
    this.estimatedWaitMinutes,
  });

  factory ReservationResponseModel.fromJson(Map<String, dynamic> json) {
    return ReservationResponseModel(
      id: json['id'] as String? ?? '',
      branchId:
          json['branch_id'] as String? ?? json['branchId'] as String? ?? '',
      tableId: json['table_id'] as String? ?? json['tableId'] as String?,
      customerName: json['customer_name'] as String? ??
          json['customerName'] as String? ??
          '',
      customerPhone: json['customer_phone'] as String? ??
          json['customerPhone'] as String? ??
          json['phone'] as String? ??
          '',
      customerEmail:
          json['customer_email'] as String? ?? json['customerEmail'] as String?,
      partySize: (json['party_size'] as num?)?.toInt() ??
          (json['partySize'] as num?)?.toInt() ??
          1,
      bookingPeriod:
          json['booking_period'] as String? ?? json['bookingPeriod'] as String?,
      startTime: json['start_time'] as String? ?? json['startTime'] as String?,
      endTime: json['end_time'] as String? ?? json['endTime'] as String?,
      status: json['status'] as String? ?? 'confirmed',
      depositAmount:
          json['deposit_amount'] as String? ?? json['depositAmount'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String? ?? json['createdAt'] as String?,
      tableNumber:
          json['table_number'] as String? ?? json['tableNumber'] as String?,
      branchName:
          json['branch_name'] as String? ?? json['branchName'] as String?,
      branchAddress: json['branch_address'] as Map<String, dynamic>? ??
          json['branchAddress'] as Map<String, dynamic>?,
      ticketNumber:
          json['ticket_number'] as String? ?? json['ticketNumber'] as String?,
      estimatedWaitMinutes: (json['estimated_wait_minutes'] as num?)?.toInt() ??
          (json['estimatedWaitMinutes'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'branch_id': branchId,
      'table_id': tableId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'party_size': partySize,
      'booking_period': bookingPeriod,
      'start_time': startTime,
      'end_time': endTime,
      'status': status,
      'deposit_amount': depositAmount,
      'notes': notes,
      'created_at': createdAt,
      'table_number': tableNumber,
      'branch_name': branchName,
      'branch_address': branchAddress,
      'ticket_number': ticketNumber,
      'estimated_wait_minutes': estimatedWaitMinutes,
    };
  }

  BookingModel toBookingModel({String? defaultRestaurantName}) {
    String dateStr = 'Today';
    String timeStr = 'Confirmed';

    final timeToParse = startTime ?? createdAt;
    if (timeToParse != null && timeToParse.isNotEmpty) {
      try {
        final dt = DateTime.parse(timeToParse).toLocal();
        final months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];
        dateStr = "${dt.day} ${months[dt.month - 1]} ${dt.year}";
        final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
        final minute = dt.minute.toString().padLeft(2, '0');
        final period = dt.hour >= 12 ? 'PM' : 'AM';
        timeStr = "$hour:$minute $period";
      } catch (_) {}
    }

    return BookingModel(
      id: id,
      name: customerName,
      email: customerEmail ?? '',
      whatsappNumber: customerPhone.startsWith('+91')
          ? customerPhone
          : '+91 $customerPhone',
      numberOfPersons: partySize.toString(),
      bookingType: 'Advance',
      bookingDate: dateStr,
      bookingTime: timeStr,
      specialRequest: notes,
      restaurantName: branchName ?? defaultRestaurantName ?? 'The Food House',
      tokenNumber: ticketNumber ?? tableNumber ?? 'T000',
      estimatedWaitTime: estimatedWaitMinutes != null
          ? '≈ $estimatedWaitMinutes Minutes'
          : status.toUpperCase(),
      tableNumber: tableNumber,
      status: status,
    );
  }
}
