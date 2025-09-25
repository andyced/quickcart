import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const _k = 'quickcart.session';

  Future<void> save(User u) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_k, jsonEncode(u.toPrefs()));
  }

  Future<User?> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_k);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(jsonDecode(raw));
    return User.fromPrefs(map);
  }

  Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_k);
  }
}
