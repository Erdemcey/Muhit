import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class MuhitApi {
  // Erdem'in backend adresi
  static const String baseUrl =
      'https://muhit-erzincan-api.wisefig4096.chatgpt.site';

  // Maksimum yanıt bekleme süresi
  static const Duration timeout = Duration(seconds: 60);

  // Yapay zekâ analiz isteği
  static Future<Map<String, dynamic>> analyze({
    required String city,
    required String text,
    String? sector,
    String? deal,
  }) async {
    final uri = Uri.parse('$baseUrl/v3/analyze');

    final Map<String, dynamic> requestBody = {
      'city': city,
      'text': text,
      if (sector != null) 'sector': sector,
      if (deal != null) 'deal': deal,
    };

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(timeout);

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is! Map<String, dynamic>) {
        throw Exception('Beklenmeyen sunucu yanıtı.');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw Exception(data['error']?.toString() ?? 'Analiz alınamadı.');
    } on TimeoutException {
      throw Exception('İstek zaman aşımına uğradı. Lütfen tekrar deneyin.');
    } on SocketException {
      throw Exception('İnternet bağlantınızı kontrol edin.');
    } on http.ClientException {
      throw Exception('Sunucuya bağlanılamadı. Lütfen tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçerli bir yanıt alınamadı.');
    }
  }

  // Rakip işletmeleri listeleme
  static Future<Map<String, dynamic>> getCompetitors({
    required String city,
    required String sector,
    int offset = 0,
    int limit = 250,
  }) async {
    final uri = Uri.parse('$baseUrl/v3/competitors').replace(
      queryParameters: {
        'city': city,
        'sector': sector,
        'offset': offset.toString(),
        'limit': limit.toString(),
      },
    );

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(timeout);

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is! Map<String, dynamic>) {
        throw Exception('Beklenmeyen sunucu yanıtı.');
      }

      if (response.statusCode == 200) {
        return data;
      }

      throw Exception(
        data['error']?.toString() ?? 'Rakip işletmeler alınamadı.',
      );
    } on TimeoutException {
      throw Exception('İstek zaman aşımına uğradı.');
    } on SocketException {
      throw Exception('İnternet bağlantınızı kontrol edin.');
    } on http.ClientException {
      throw Exception('Sunucuya bağlanılamadı.');
    } on FormatException {
      throw Exception('Geçersiz sunucu yanıtı.');
    }
  }
}
