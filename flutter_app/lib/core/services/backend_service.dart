import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BackendService {
  static const _urlKey = 'backend_base_url';
  static const defaultUrl = 'http://10.0.2.2:8000';

  String normalizeBaseUrl(String value) {
    final trimmed = value.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      throw const FormatException('Backend URL cannot be empty.');
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
      throw const FormatException('Invalid URL. Use http:// or https:// (e.g. http://192.168.1.20:8000).');
    }
    return trimmed;
  }

  Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_urlKey) ?? defaultUrl;
  }

  Future<String> saveBaseUrl(String value) async {
    final normalized = normalizeBaseUrl(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_urlKey, normalized);
    return normalized;
  }

  Future<Map<String, dynamic>> checkHealth({String? overrideUrl}) async {
    final base = overrideUrl != null ? normalizeBaseUrl(overrideUrl) : await getBaseUrl();
    final response = await http
        .get(Uri.parse('$base/health'))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Backend returned HTTP ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> uploadVideo(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Selected video file could not be read from device.');
    }

    final base = await getBaseUrl();
    final uri = Uri.parse('$base/api/v1/media/upload');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    final streamed = await request.send().timeout(const Duration(minutes: 5));
    final body = await streamed.stream.bytesToString().timeout(const Duration(seconds: 30));

    if (streamed.statusCode != 200) {
      String detail = body;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map && decoded['detail'] != null) {
          detail = decoded['detail'].toString();
        }
      } catch (_) {}
      throw Exception('Upload failed (HTTP ${streamed.statusCode}): $detail');
    }

    return jsonDecode(body) as Map<String, dynamic>;
  }
}
