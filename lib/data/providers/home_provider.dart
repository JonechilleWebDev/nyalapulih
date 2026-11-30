// lib/data/providers/home_provider.dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../app/core/values/api_config.dart';
import '../models/home_summary_model.dart';
import 'auth_provider.dart';

class HomeProvider {
  final http.Client client;
  final GetStorage storage = GetStorage();

  HomeProvider({http.Client? client}) : client = client ?? http.Client();

  Map<String, dynamic> _handleResponse(http.Response response) {
    final Map<String, dynamic> data = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Terjadi kesalahan pada server',
    );
  }

  Map<String, String> _authHeaders() {
    final token = storage.read(AuthProvider.tokenKey);
    if (token == null) {
      throw Exception('Token autentikasi tidak ditemukan');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Ambil ringkasan angka & aktivitas terbaru dari server
  Future<HomeSummaryModel> fetchDashboardSummary() async {
    final response = await client
        .get(
          Uri.parse(ApiConfig.homeSummary),
          headers: _authHeaders(),
        )
        .timeout(const Duration(seconds: 8));

    final data = _handleResponse(response);

    return HomeSummaryModel.fromJson(
      Map<String, dynamic>.from(data['data']),
    );
  }

  // Kirim antrean data lokal (trees / tree_groups / tree_logs) ke server
  Future<void> syncPendingBatch(List<Map<String, dynamic>> queueItems) async {
    if (queueItems.isEmpty) return;

    final response = await client
        .post(
          Uri.parse(ApiConfig.syncBatch),
          headers: _authHeaders(),
          body: jsonEncode({'items': queueItems}),
        )
        .timeout(const Duration(seconds: 12));

    _handleResponse(response);
  }
}