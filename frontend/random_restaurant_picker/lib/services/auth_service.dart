import '../models/api_user.dart';
import 'api_client.dart';

/// Authentication service for user signup, login, and account management
class AuthService {
  static final AuthService instance = AuthService._internal();
  factory AuthService() => instance;
  AuthService._internal();

  ApiUser? _currentUser;

  /// Get current logged in user
  ApiUser? get currentUser => _currentUser;

  /// Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  /// Sign up a new user
  Future<ApiUser> signup({
    required String email,
    required String username,
    required String password,
    String? fullName,
  }) async {
    try {
      final body = UserRegister(
        email: email,
        username: username,
        password: password,
        fullName: fullName,
      ).toJson();

      final response = await ApiClient.post(
        '/auth/signup',
        body: body,
        requireAuth: false,
      );

      final data = ApiClient.handleResponse(response);
      
      // Signup returns a token directly
      final token = ApiToken.fromJson(data);
      await ApiClient.saveToken(token.accessToken);

      // Fetch user info after signup
      await fetchCurrentUser();
      
      return _currentUser!;
    } catch (e) {
      throw ApiException('Signup failed: $e');
    }
  }

  /// Login with username and password
  Future<ApiUser> login({
    required String username,
    required String password,
  }) async {
    try {
      // OAuth2 requires form data, not JSON
      final response = await ApiClient.postForm(
        '/auth/login',
        body: {
          'username': username,
          'password': password,
        },
        requireAuth: false,
      );

      final data = ApiClient.handleResponse(response);
      final token = ApiToken.fromJson(data);
      await ApiClient.saveToken(token.accessToken);

      // Fetch user info after login
      await fetchCurrentUser();
      
      return _currentUser!;
    } catch (e) {
      throw ApiException('Login failed: $e');
    }
  }

  /// Fetch current user information
  Future<ApiUser> fetchCurrentUser() async {
    try {
      final response = await ApiClient.get('/users/me');
      final data = ApiClient.handleResponse(response);
      
      _currentUser = ApiUser.fromJson(data);
      return _currentUser!;
    } catch (e) {
      throw ApiException('Failed to fetch user info: $e');
    }
  }

  /// Logout user
  Future<void> logout() async {
    await ApiClient.deleteToken();
    _currentUser = null;
  }

  /// Check if user is authenticated and load user data
  Future<bool> checkAuthentication() async {
    try {
      if (await ApiClient.isAuthenticated()) {
        await fetchCurrentUser();
        return true;
      }
      return false;
    } catch (e) {
      // Token might be invalid, clear it
      await logout();
      return false;
    }
  }

  /// Update current user's profile
  Future<ApiUser> updateProfile({
    String? email,
    String? username,
    String? fullName,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (email != null) body['email'] = email;
      if (username != null) body['username'] = username;
      if (fullName != null) body['full_name'] = fullName;

      final response = await ApiClient.put(
        '/users/me',
        body: body,
      );

      final data = ApiClient.handleResponse(response);
      _currentUser = ApiUser.fromJson(data);
      return _currentUser!;
    } catch (e) {
      throw ApiException('Failed to update profile: $e');
    }
  }

  /// Change current user's password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final body = {
        'current_password': currentPassword,
        'new_password': newPassword,
      };

      final response = await ApiClient.post(
        '/users/me/change-password',
        body: body,
      );

      ApiClient.handleResponse(response);
    } catch (e) {
      throw ApiException('Failed to change password: $e');
    }
  }
}
