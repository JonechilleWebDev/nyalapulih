// lib/data/providers/trees_provider.dart
import 'dart:convert';
import 'dart:io';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../app/core/values/api_config.dart';
import '../models/tree_model.dart';
import '../models/tree_log_model.dart';
import 'auth_provider.dart';

class TreesProvider {
  final http.Client client;
  final GetStorage storage = GetStorage();

  TreesProvider({http.Client? client}) : client = client ?? http.Client();

  Map<String, dynamic> _handleResponse(http.Response response) {
    final Map<String, dynamic> data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return data;
    }

    throw Exception(data['message'] ?? 'Terjadi kesalahan pada server');
  }

  String _getToken() {
    final token = storage.read(AuthProvider.tokenKey);
    if (token == null) {
      throw Exception('Token autentikasi tidak ditemukan');
    }
    return token.toString();
  }

  Map<String, String> _authHeaders() {
    final token = _getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // GET /trees/list.php
  Future<List<TreeModel>> fetchTrees() async {
    final response = await client
        .get(Uri.parse(ApiConfig.treesList), headers: _authHeaders())
        .timeout(const Duration(seconds: 8));

    final data = _handleResponse(response);
    final rawList = data['data'] as List<dynamic>? ?? [];
    return rawList
        .map((e) => TreeModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<TreeLogModel>> fetchTreeLogs(String treeId) async {
    final response = await client
        .get(
          Uri.parse('${ApiConfig.treeLogsList}?id_tree=$treeId'),
          headers: _authHeaders(),
        )
        .timeout(const Duration(seconds: 8));

    final data = _handleResponse(response);
    final rawList = data['data'] as List<dynamic>? ?? [];
    return rawList
        .map((e) => TreeLogModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // POST /trees/create.php
  Future<TreeModel> createTree(Map<String, dynamic> payload) async {
    final response = await client
        .post(
          Uri.parse(ApiConfig.treeCreate),
          headers: _authHeaders(),
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));

    final data = _handleResponse(response);
    final merged = <String, dynamic>{
      ...payload,
      ...Map<String, dynamic>.from(data['data'] as Map),
    };
    return TreeModel.fromJson(merged);
  }

  // POST /tree-logs/create.php (multipart/form-data + file foto)
  Future<void> createTreeLog(
    Map<String, dynamic> payload, {
    String? photoFilePath,
  }) async {
    final token = _getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConfig.treeLogCreate),
    );

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    payload.forEach((key, value) {
      if (value != null && key != 'photo_path') {
        request.fields[key] = value.toString();
      }
    });

    final path = photoFilePath ?? payload['photo_path']?.toString();
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      request.files.add(await http.MultipartFile.fromPath('photo', path));
    }

    final streamed = await request.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamed);
    _handleResponse(response);
  }
}
