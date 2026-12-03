class ReservationRequestModel {
  final String branchId;
  final String customerName;
  final String phone;
  final int partySize;
  final String reservationTime;
  final String? tableId;

  ReservationRequestModel({
    required this.branchId,
    required this.customerName,
    required this.phone,
    required this.partySize,
    required this.reservationTime,
    this.tableId,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'branchId': branchId,
      'customerName': customerName,
      'phone': phone,
      'partySize': partySize,
      'reservationTime': reservationTime,
    };
    if (tableId != null && tableId!.isNotEmpty) {
      map['tableId'] = tableId;
    }
    return map;
  }
}
