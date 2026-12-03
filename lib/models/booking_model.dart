class BookingModel {
  final String id;
  final String name;
  final String email;
  final String whatsappNumber;
  final String numberOfPersons;
  final String bookingType; // 'Today' or 'Advance'
  final String? bookingDate;
  final String? bookingTime;
  final String? specialRequest;
  final String restaurantName;
  final String tokenNumber;
  final String estimatedWaitTime;
  final String? tableNumber;
  final String? status;

  BookingModel({
    this.id = '',
    required this.name,
    required this.email,
    required this.whatsappNumber,
    required this.numberOfPersons,
    required this.bookingType,
    this.bookingDate,
    this.bookingTime,
    this.specialRequest,
    this.restaurantName = 'The Food House',
    required this.tokenNumber,
    required this.estimatedWaitTime,
    this.tableNumber,
    this.status,
  });
}
