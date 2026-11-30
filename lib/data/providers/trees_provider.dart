// lib/data/providers/trees_provider.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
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

  Future<Map<String, dynamic>> _sendJson(
    String method,
    String url, {
    Map<String, dynamic>? payload,
  }) async {
    final request = http.Request(method, Uri.parse(url))
      ..headers.addAll(_authHeaders());
    if (payload != null) {
      request.body = jsonEncode(payload);
    }

    final streamed = await client
        .send(request)
        .timeout(const Duration(seconds: 10));
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  List<Map<String, dynamic>> _responseList(Map<String, dynamic> response) {
    final values = response['data'] as List<dynamic>? ?? [];
    return values
        .map((value) => Map<String, dynamic>.from(value as Map))
        .toList();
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

  Future<List<Map<String, dynamic>>> fetchPlantLocations() async {
    final response = await _sendJson('GET', ApiConfig.plantLocationsList);
    return _responseList(response);
  }

  Future<Map<String, dynamic>> createPlantLocation(
    Map<String, dynamic> payload,
  ) async {
    final response = await _sendJson(
      'POST',
      ApiConfig.plantLocationCreate,
      payload: payload,
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<Map<String, dynamic>> updatePlantLocation(
    Map<String, dynamic> payload,
  ) async {
    final response = await _sendJson(
      'PUT',
      ApiConfig.plantLocationUpdate,
      payload: payload,
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<void> deletePlantLocation(int id) async {
    await _sendJson('DELETE', ApiConfig.plantLocationDelete(id));
  }

  Future<List<Map<String, dynamic>>> fetchTreeGroups() async {
    final response = await _sendJson('GET', ApiConfig.treeGroupsList);
    return _responseList(response);
  }

  Future<Map<String, dynamic>> createTreeGroup(
    Map<String, dynamic> payload,
  ) async {
    final response = await _sendJson(
      'POST',
      ApiConfig.treeGroupCreate,
      payload: payload,
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<Map<String, dynamic>> updateTreeGroup(
    Map<String, dynamic> payload,
  ) async {
    final response = await _sendJson(
      'PUT',
      ApiConfig.treeGroupUpdate,
      payload: payload,
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<void> deleteTreeGroup(int id) async {
    await _sendJson('DELETE', ApiConfig.treeGroupDelete(id));
  }

  Future<Map<String, dynamic>> updateTree(Map<String, dynamic> payload) async {
    final response = await _sendJson(
      'PUT',
      ApiConfig.treeUpdate,
      payload: payload,
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<void> deleteTree(int id) async {
    await _sendJson('DELETE', ApiConfig.treeDelete(id));
  }

  Future<void> verifyTree(Map<String, dynamic> payload) async {
    await _sendJson('PATCH', ApiConfig.treeVerify, payload: payload);
  }

  Future<void> updateTreeLog(Map<String, dynamic> payload) async {
    await _sendJson('PUT', ApiConfig.treeLogUpdate, payload: payload);
  }

  Future<void> deleteTreeLog(int id) async {
    await _sendJson('DELETE', ApiConfig.treeLogDelete(id));
  }

  Future<void> verifyTreeLog(Map<String, dynamic> payload) async {
    await _sendJson('PATCH', ApiConfig.treeLogVerify, payload: payload);
  }

  Future<List<Map<String, dynamic>>> fetchReports() async {
    final response = await _sendJson('GET', ApiConfig.reportsList);
    return _responseList(response);
  }

  Future<Map<String, dynamic>> createReport({
    required int locationId,
    required String title,
    required List<int> pdfBytes,
    required String fileName,
  }) async {
    final request =
        http.MultipartRequest('POST', Uri.parse(ApiConfig.reportCreate))
          ..headers.addAll({
            'Accept': 'application/json',
            'Authorization': 'Bearer ${_getToken()}',
          });
    request.fields['id_p_location'] = locationId.toString();
    request.fields['report_title'] = title;
    request.files.add(
      http.MultipartFile.fromBytes('report_file', pdfBytes, filename: fileName),
    );

    final streamed = await request.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamed);
    return Map<String, dynamic>.from(_handleResponse(response)['data'] as Map);
  }

  Future<Map<String, dynamic>> updateReport(
    Map<String, dynamic> payload,
  ) async {
    final response = await _sendJson(
      'PUT',
      ApiConfig.reportUpdate,
      payload: payload,
    );
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Future<void> deleteReport(int id) async {
    await _sendJson('DELETE', ApiConfig.reportDelete(id));
  }

  Future<List<int>> downloadReport(int id) async {
    final response = await client
        .get(
          Uri.parse(ApiConfig.reportDownload(id)),
          headers: {
            'Accept': 'application/pdf',
            'Authorization': 'Bearer ${_getToken()}',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengunduh laporan (${response.statusCode})');
    }
    return response.bodyBytes;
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
    List<int>? photoBytes,
    String photoFileName = 'photo.jpg',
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

    if (photoBytes != null && photoBytes.isNotEmpty) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          photoBytes,
          filename: photoFileName,
        ),
      );
    } else {
      final path = photoFilePath ?? payload['photo_path']?.toString();
      if (!kIsWeb &&
          path != null &&
          path.isNotEmpty &&
          File(path).existsSync()) {
        request.files.add(await http.MultipartFile.fromPath('photo', path));
      }
    }

    final streamed = await request.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamed);
    _handleResponse(response);
  }
}
