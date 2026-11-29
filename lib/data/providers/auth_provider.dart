import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../app/core/values/api_constants.dart';
import '../models/user_model.dart';

class AuthProvider {
  final GetStorage _storage = GetStorage();

  static const String _tokenKey = 'auth_token';
  static const String _sessionKey = 'current_user';

  // ═══════════════════════════════════════════════════════
  //  REGISTER  → POST ke server
  // ═══════════════════════════════════════════════════════
  /// Return `null` kalau sukses, atau pesan error dari server.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String organization,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'organization': organization,
        }),
      );

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body['success'] == true) return null; // sukses
      }

      // Kalau gagal, kembalikan pesan dari server
      return body['message'] ?? 'Registrasi gagal';
    } catch (e) {
      return 'Tidak bisa terhubung ke server: $e';
    }
  }

  // ═══════════════════════════════════════════════════════
  //  LOGIN  → POST ke server, simpan token + user
  // ═══════════════════════════════════════════════════════
  /// Return `null` + simpan sesi kalau sukses,
  /// atau pesan error dari server.
  Future<({dynamic error, UserModel? user})> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && body['success'] == true) {
        final user = UserModel.fromJson(
          Map<String, dynamic>.from(body['data']),
        );
        final token = body['token'] as String;

        // Simpan token & sesi ke local storage
        await _storage.write(_tokenKey, token);
        await _storage.write(_sessionKey, user.toJson());

        return (user: user, error: null);
      }

      return (user: null, error: body['message'] ?? 'Login gagal');
    } catch (e) {
      return (user: null, error: 'Tidak bisa terhubung ke server: $e');
    }
  }

  // ═══════════════════════════════════════════════════════
  //  SESSION helpers  (local storage)
  // ═══════════════════════════════════════════════════════

  String? getToken() => _storage.read<String>(_tokenKey);

  UserModel? getSession() {
    final data = _storage.read(_sessionKey);
    if (data == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> logout() async {
    await _storage.remove(_tokenKey);
    await _storage.remove(_sessionKey);
  }
}
