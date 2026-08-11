import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'transaction_list_screen.dart';

class AuthService {
  static const String _userKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _pinKey = 'user_pin';
  static const String _balanceKey = 'balance';
  static const String _transactionsKey = 'transactions';

  // Demo user credentials
  static const String _demoUsername = 'group2@bank.com';
  static const String _demoPassword = 'Bank1234';
  static const String _demoPin = '1234';

  // Authentication methods
  Future<bool> login(String username, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (username == _demoUsername && password == _demoPassword) {
      final prefs = await SharedPreferences.getInstance();
      final userData = {
        'username': username,
        'name': 'Group2',
        'email': username,
        'isVerified': true,
        'lastLogin': DateTime.now().toIso8601String(),
      };
      await prefs.setString(_userKey, jsonEncode(userData));
      await prefs.setBool(_isLoggedInKey, true);
      return true;
    }
    return false;
  }

  Future<bool> loginWithPin(String pin) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (pin == _demoPin) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(_userKey);
    if (userDataString != null) {
      return jsonDecode(userDataString) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  Future<bool> hasPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_pinKey);
  }

  // Data persistence methods
  Future<void> saveBalance(double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_balanceKey, balance);
  }

  Future<double> getBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_balanceKey) ?? 12450.75;
  }

  Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = transactions.map((t) => t.toJson()).toList();
    await prefs.setString(_transactionsKey, jsonEncode(jsonList));
  }

  Future<List<Transaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_transactionsKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Transaction.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Reset for demo purposes
  Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_pinKey);
    await prefs.remove(_balanceKey);
    await prefs.remove(_transactionsKey);
  }
}