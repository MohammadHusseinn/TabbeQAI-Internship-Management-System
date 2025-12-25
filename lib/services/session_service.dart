import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class SessionService extends ChangeNotifier {
  static final SessionService instance = SessionService._init();
  SessionService._init();

  UserProfile? _currentUser;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isSuperAdmin => _currentUser?.isSuperAdmin ?? false;
  int? get userId => _currentUser?.id;
  String? get userRole => _currentUser?.role;

  void setUser(UserProfile user) {
    _currentUser = user;
    notifyListeners(); // ✅ Notify all listeners that user changed!
  }

  void logout() {
    _currentUser = null;
    notifyListeners(); // ✅ Notify all listeners that user logged out!
  }
}