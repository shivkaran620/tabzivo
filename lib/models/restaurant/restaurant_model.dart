class RestaurantModel {
  final String id;
  final String restaurant;
  final String branch;
  final String address;
  final String currency;
  final double? latitude;
  final double? longitude;
  final double averageRating;
  final int reviewCount;

  RestaurantModel({
    required this.id,
    required this.restaurant,
    required this.branch,
    required this.address,
    required this.currency,
    this.latitude,
    this.longitude,
    required this.averageRating,
    required this.reviewCount,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as String? ?? '',
      restaurant: json['restaurant'] as String? ?? '',
      branch: json['branch'] as String? ?? '',
      address: json['address'] as String? ?? '',
      currency: json['currency'] as String? ?? 'INR',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant': restaurant,
      'branch': branch,
      'address': address,
      'currency': currency,
      'latitude': latitude,
      'longitude': longitude,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
    };
  }
}
