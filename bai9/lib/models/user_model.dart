class UserModel {
  const UserModel({this.id, required this.email, required this.password});

  final int? id;
  final String email;
  final String password;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'email': email, 'password': password};
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
    );
  }
}
