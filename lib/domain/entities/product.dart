class Product {
  final String? id;
  final String name;
  final String description;
  final String sku;
  final String category;
  final int currentStock;
  final int minStock;
  final double price;
  final String? imageUrl;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.sku,
    required this.category,
    required this.currentStock,
    required this.minStock,
    required this.price,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      sku: json['sku'],
      category: json['category'],
      currentStock: json['currentStock'],
      minStock: json['minStock'],
      price: json['price'],
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'sku': sku,
      'category': category,
      'currentStock': currentStock,
      'minStock': minStock,
      'price': price,
      'imageUrl': imageUrl,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? sku,
    String? category,
    int? currentStock,
    int? minStock,
    double? price,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      currentStock: currentStock ?? this.currentStock,
      minStock: minStock ?? this.minStock,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
