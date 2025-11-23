class User {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String? profileImage;
  final int points; // ✅ Points de fidélité

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.profileImage,
    this.points = 0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'profileImage': profileImage,
    'points': points,
  };

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as int?,
    name: map['name'] as String,
    email: map['email'] as String,
    password: map['password'] as String,
    profileImage: map['profileImage'] as String?,
    points: (map['points'] ?? 0) as int,
  );
}
