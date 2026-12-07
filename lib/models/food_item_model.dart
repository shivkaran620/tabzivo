class FoodItemModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final bool isVeg;
  int quantity;

  FoodItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl =
        'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=300',
    this.isVeg = true,
    this.quantity = 0,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    return FoodItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String? ?? 'Food',
      imageUrl: json['imageUrl'] as String? ??
          json['image_url'] as String? ??
          'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=300',
      isVeg: json['isVeg'] as bool? ?? json['is_veg'] as bool? ?? true,
      quantity: json['quantity'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'isVeg': isVeg,
      'quantity': quantity,
    };
  }
}
