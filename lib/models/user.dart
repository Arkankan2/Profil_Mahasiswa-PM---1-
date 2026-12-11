/// Model data untuk informasi mahasiswa.
class User {
  final String name;
  final String nim;
  final String email;
  final int age;
  final String role;

  const User({
    required this.name,
    required this.nim,
    required this.email,
    required this.age,
    required this.role,
  });

  User copyWith({String? name, String? email, int? age, String? role}) {
    return User(
      name: name ?? this.name,
      nim: nim,
      email: email ?? this.email,
      age: age ?? this.age,
      role: role ?? this.role,
    );
  }

  Map<String, Object?> toMap() => {
        'name': name,
        'nim': nim,
        'email': email,
        'age': age,
        'role': role,
      };

  factory User.fromMap(Map<String, Object?> map) => User(
        name: map['name'] as String,
        nim: map['nim'] as String,
        email: map['email'] as String,
        age: (map['age'] as num).toInt(),
        role: map['role'] as String,
      );
}
