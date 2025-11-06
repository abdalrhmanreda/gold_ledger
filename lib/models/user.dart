/// User model class
/// Represents a user in the system for authentication
class User {
  final String username;
  final String password;

  User({
    required this.username,
    required this.password,
  });

  /// Convert User to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
    };
  }

  /// Create User from Map (database result)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      username: map['username'] as String,
      password: map['password'] as String,
    );
  }
}

