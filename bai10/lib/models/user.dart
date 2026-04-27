class User {
  const User({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
  });

  final int id;
  final String username;
  final String password;
  final String fullName;

  factory User.fromMap(Map<String, Object?> map) {
    return User(
      id: map['id'] as int,
      username: map['username'] as String,
      password: map['password'] as String,
      fullName: map['full_name'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'username': username,
      'password': password,
      'full_name': fullName,
    };
  }
}
