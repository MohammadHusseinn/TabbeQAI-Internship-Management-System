import '../database/database_helper.dart';
import '../models/user_profile.dart';
import 'session_service.dart';

class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SessionService _sessionService = SessionService.instance;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await _dbHelper.loginUser(
      email: email,
      password: password,
    );

    if (result['success']) {
      final userData = result['user'] as Map<String, dynamic>;
      final user = UserProfile.fromMap(userData);
      _sessionService.setUser(user);
    }

    return result;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    String? profileImagePath,
  }) async {
    final result = await _dbHelper.registerUser(
      email: email,
      password: password,
      fullName: fullName,
      profileImagePath: profileImagePath,
      role: 'user',
      status: 'active',
    );

    return result;
  }

  Future<void> logout() async {
    _sessionService.logout();
  }

  UserProfile? get currentUser => _sessionService.currentUser;
  bool get isLoggedIn => _sessionService.isLoggedIn;
  bool get isAdmin => _sessionService.isAdmin;
  bool get isSuperAdmin => _sessionService.isSuperAdmin;
}