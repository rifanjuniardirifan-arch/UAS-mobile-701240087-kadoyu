class Product {
  final int id;
  final String name;
  final String category;
  final String description;
  final int price;
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.imageUrl = '',
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        category: json['category'] as String,
        description: (json['description'] ?? '') as String,
        price: (json['price'] as num).toInt(),
        imageUrl: (json['imageUrl'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
      };
}
