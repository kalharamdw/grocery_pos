class Product {
  final int? id;
  final String name;
  final String barcode;
  final double price;
  final String category;
  int quantity;

  Product({
    this.id,
    required this.name,
    required this.barcode,
    required this.price,
    required this.category,
    this.quantity = 1,
  });

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    id: map['id'],
    name: map['name'],
    barcode: map['barcode'],
    price: map['price'],
    category: map['category'],
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'barcode': barcode,
    'price': price,
    'category': category,
  };
}