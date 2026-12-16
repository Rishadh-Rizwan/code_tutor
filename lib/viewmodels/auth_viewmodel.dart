// Login/Register state

import 'package:flutter/material.dart';

// Manages user login & registration state using Provider (no setState)
class AuthViewModel extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _userName = '';
  String _userEmail = '';
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String? get errorMessage => _errorMessage;

  bool login(String email, String password) {
    _errorMessage = null;
    if (email.trim().isEmpty || !email.contains('@')) {
      _errorMessage = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return false;
    }
    _isLoggedIn = true;
    _userEmail = email.trim();
    _userName = email.split('@').first;
    notifyListeners();
    return true;
  }

  bool register(String name, String email, String password) {
    _errorMessage = null;
    if (name.trim().isEmpty) {
      _errorMessage = 'Full name is required.';
      notifyListeners();
      return false;
    }
    if (email.trim().isEmpty || !email.contains('@')) {
      _errorMessage = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return false;
    }
    _isLoggedIn = true;
    _userName = name.trim();
    _userEmail = email.trim();
    notifyListeners();
    return true;
  }

  void logout() {
    _isLoggedIn = false;
    _userName = '';
    _userEmail = '';
    _errorMessage = null;
    notifyListeners();
  }
}
