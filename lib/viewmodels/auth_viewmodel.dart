import 'package:flutter/foundation.dart';

// Simple login state using hard-coded credentials (no registration).
class AuthViewModel extends ChangeNotifier {
  // Hard-coded demo credentials.
  static const String validUsername = 'student@codetutor.com';
  static const String validPassword = 'Code@1234';

  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Short delay so the loading spinner is visible, like a real login call.
    await Future.delayed(const Duration(milliseconds: 600));

    final usernameOk = username.trim().toLowerCase() == validUsername;
    final passwordOk = password == validPassword;

    _isLoading = false;

    if (usernameOk && passwordOk) {
      _isLoggedIn = true;
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    _isLoggedIn = false;
    _errorMessage = 'Incorrect username or password.';
    notifyListeners();
    return false;
  }

  void logout() {
    _isLoggedIn = false;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
