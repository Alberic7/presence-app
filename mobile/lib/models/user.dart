/// Utilisateur renvoyé par POST /login, POST /otp/verify et GET /me.
class User {
  final int id;
  final String name;
  final String email;

  /// 'etudiant', 'enseignant' ou 'admin'
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      role: (json['role'] ?? '') as String,
    );
  }
}
