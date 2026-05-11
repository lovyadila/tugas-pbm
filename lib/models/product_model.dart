class Product {
  final int? id;
  final String name;
  final int price;
  final String description;
  final String? createdAt;
  final String? updatedAt;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle price yang bisa berupa string atau int
    int parsedPrice = 0;
    if (json['price'] != null) {
      if (json['price'] is int) {
        parsedPrice = json['price'];
      } else if (json['price'] is String) {
        parsedPrice = double.parse(json['price'].toString()).toInt();
      }
    }

    return Product(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      price: parsedPrice,
      description: json['description'] as String? ?? '',
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'description': description,
    };
  }
}

class ProductResponse {
  final bool success;
  final String message;
  final List<Product>? data;

  ProductResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    List<Product>? products;
    
    // Menyesuaikan dengan struktur response: data.products
    if (json['data'] != null) {
      if (json['data'] is List) {
        products = (json['data'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
      } else if (json['data'] is Map && json['data']['products'] != null) {
        products = (json['data']['products'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
      }
    }
    
    return ProductResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: products,
    );
  }
}