class Etudiant {
  final int id;
  final String name;
  final String email;
  final List<int> coursIds;

  const Etudiant({
    required this.id,
    required this.name,
    required this.email,
    this.coursIds = const [],
  });

  factory Etudiant.fromJson(Map<String, dynamic> json) {
    return Etudiant(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      coursIds: [
        for (final cours in json['cours_suivis'] as List? ?? [])
          cours['id'] as int,
      ],
    );
  }
}
