class User {
  final int? id;
  final String name;
  final String email;
  final String company;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.company,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    company: json['company']['name'],
  );
}
