/// API User model for backend authentication
class ApiUser {
  final int? id;
  final String email;
  final String username;
  final String? fullName;
  final bool isActive;
  final bool isVerified;
  final DateTime? createdAt;

  ApiUser({
    this.id,
    required this.email,
    required this.username,
    this.fullName,
    this.isActive = true,
    this.isVerified = false,
    this.createdAt,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['id'] as int?,
      email: json['email'] as String,
      username: json['username'] as String,
      fullName: json['full_name'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'full_name': fullName,
      'is_active': isActive,
      'is_verified': isVerified,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

/// API Token response
class ApiToken {
  final String accessToken;
  final String tokenType;

  ApiToken({
    required this.accessToken,
    required this.tokenType,
  });

  factory ApiToken.fromJson(Map<String, dynamic> json) {
    return ApiToken(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
    };
  }
}

/// User registration request
class UserRegister {
  final String email;
  final String username;
  final String password;
  final String? fullName;

  UserRegister({
    required this.email,
    required this.username,
    required this.password,
    this.fullName,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'username': username,
      'password': password,
      'full_name': fullName,
    };
  }
}

/// User login request
class UserLogin {
  final String username;
  final String password;

  UserLogin({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}
