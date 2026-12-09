import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth/user_model.dart';

class SessionManager {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserData = 'user_data';
  static const String _keyGuestPhone = 'guest_phone';

  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();

  /// Saves the user session data locally.
  Future<void> saveUserSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserData, jsonEncode(user.toJson()));
  }

  /// Checks if a user is currently logged in.
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Retrieves the saved UserModel if present.
  Future<UserModel?> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyUserData);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
        return UserModel.fromJson(jsonMap);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Gets the saved auth token.
  Future<String?> getToken() async {
    final user = await getUserSession();
    return user?.token;
  }

  Future<void> saveGuestPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGuestPhone, phone);
  }

  Future<String?> getGuestPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGuestPhone);
  }

  /// Clears the saved session on logout.
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUserData);
    await prefs.remove(_keyGuestPhone);
  }
}
