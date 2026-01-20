// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  final _dbHelper = DatabaseHelper();
  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;

  Future<bool> login(String email, String password) async {
    final db = await _dbHelper.database;
    final user = await db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    _isAuthenticated = user.isNotEmpty;
    notifyListeners();
    return _isAuthenticated;
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}