class Dress {
  final int id;
  final String name;
  final String imageUrl;
  final double price;

  Dress({required this.id, required this.name, required this.imageUrl, required this.price});

  factory Dress.fromJson(Map<String, dynamic> json) {
    return Dress(
      id: json['id'],
      name: json['name'],
      imageUrl: json['image_url'],
      price: (json['price'] as num).toDouble(),
    );
  }
}