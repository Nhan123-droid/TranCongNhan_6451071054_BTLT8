class LoginState {
  const LoginState({
    required this.isLoggedIn,
    required this.userId,
    required this.username,
  });

  final bool isLoggedIn;
  final int userId;
  final String username;

  factory LoginState.fromJson(Map<String, dynamic> json) {
    return LoginState(
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
      userId: json['userId'] as int? ?? -1,
      username: json['username'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'isLoggedIn': isLoggedIn,
      'userId': userId,
      'username': username,
    };
  }

  @override
  String toString() =>
      'LoginState(isLoggedIn: $isLoggedIn, userId: $userId, username: $username)';
}
