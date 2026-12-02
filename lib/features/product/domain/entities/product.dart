/// Product entity — pure business object, no Flutter / http dependencies.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.thumbnail,
    this.rating = 0,
    this.stock = 0,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final String thumbnail;
  final double rating;
  final int stock;
}
