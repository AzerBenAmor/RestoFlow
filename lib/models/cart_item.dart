class CartItem {
  final int? id;
  final String title;
  final String image;
  final String description;
  final double price;
  final int quantity;
  final String extra;
  final String userEmail; // 👈 link cart to logged user

  CartItem({
    this.id,
    required this.title,
    required this.image,
    required this.description,
    required this.price,
    required this.quantity,
    this.extra = '',
    required this.userEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'description': description,
      'price': price,
      'quantity': quantity,
      'extra': extra,
      'userEmail': userEmail, // 👈 store user reference
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      image: map['image'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      extra: map['extra'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '', // 👈 restore user reference
    );
  }
}
