import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class MuhitApi {
  static const String baseUrl =
      'https://muhit-erzincan-api.wisefig4096.chatgpt.site';

  static const Duration timeout = Duration(seconds: 60);

  static const List<int> radiusOptions = [400, 800, 1500];

  static const Map<String, String> headers = {
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/json',
  };

  // ANA ANALİZ SERVİSİ

  static Future<Map<String, dynamic>> analyze({
    required String city,
    required String text,
    String? sector,
    String? deal,
    String? profile,
    String? district,
    int radiusM = 800,
    num? budget,
    num? minArea,
    int? limit,
    String? bakeryMode,
    num? dailyKg,
    bool includeBalance = false,
    Map<String, dynamic>? economics,
    Map<String, dynamic>? branch,
    List<Map<String, dynamic>>? candidates,
  }) async {
    final requestBody = <String, dynamic>{
      'city': city.trim(),
      'text': text,
      'radiusM': radiusM,

      if (sector != null && sector.isNotEmpty) 'sector': sector,

      if (deal != null && deal.isNotEmpty) 'deal': deal,

      if (profile != null && profile.isNotEmpty) 'profile': profile,

      if (district != null && district.isNotEmpty) 'district': district,

      if (budget != null) 'budget': budget,

      if (minArea != null) 'minArea': minArea,

      if (limit != null) 'limit': limit,

      if (bakeryMode != null) 'bakeryMode': bakeryMode,

      if (dailyKg != null) 'dailyKg': dailyKg,

      if (includeBalance) 'includeBalance': true,

      if (economics != null) 'economics': economics,

      if (branch != null) 'branch': branch,

      if (candidates != null) 'candidates': candidates,
    };

    return analyzeRequest(requestBody);
  }

  // TAKİP SORULARI VE YENİDEN ANALİZ

  static Future<Map<String, dynamic>> analyzeRequest(
    Map<String, dynamic> request,
  ) async {
    final body = Map<String, dynamic>.from(request);

    body.removeWhere((key, value) => value == null);

    final text = body['text'];

    if (text is! String || text.trim().isEmpty) {
      throw Exception('Lütfen bir analiz isteği yazın.');
    }

    if (text.length > 600) {
      throw Exception('Mesajınız en fazla 600 karakter olabilir.');
    }

    final radius = body['radiusM'] ?? 800;

    if (!radiusOptions.contains(radius)) {
      throw Exception('Geçerli bir analiz mesafesi seçin.');
    }

    body['radiusM'] = radius;

    final encodedBody = utf8.encode(jsonEncode(body));

    if (encodedBody.length > 49152) {
      throw Exception('Gönderilen veri izin verilen boyutu aşıyor.');
    }

    return _sendRequest(
      () => http.post(
        Uri.parse('$baseUrl/v3/analyze'),
        headers: headers,
        body: encodedBody,
      ),
    );
  }

  // RAKİP İŞLETMELER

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

    return _sendRequest(() => http.get(uri, headers: headers));
  }

  // VERİ KAYNAKLARI

  static Future<Map<String, dynamic>> getSources() {
    return _sendRequest(
      () => http.get(Uri.parse('$baseUrl/v4/sources'), headers: headers),
    );
  }

  // İŞLETME KURALLARI

  static Future<Map<String, dynamic>> getRules() {
    return _sendRequest(
      () => http.get(Uri.parse('$baseUrl/v4/rules'), headers: headers),
    );
  }

  // FİNANSAL SENARYO OLUŞTURMA

  static Map<String, dynamic> createEconomics({
    required double fixedCosts,
    required double unitMargin,
    required double dailyOrders,
    required int days,
  }) {
    if (!fixedCosts.isFinite ||
        !unitMargin.isFinite ||
        !dailyOrders.isFinite ||
        fixedCosts < 0 ||
        unitMargin <= 0 ||
        dailyOrders < 0 ||
        days < 1 ||
        days > 31) {
      throw Exception('Finansal değerleri kontrol edin.');
    }

    return {
      'fixedCosts': fixedCosts,
      'unitMargin': unitMargin,
      'dailyOrders': dailyOrders,
      'days': days,
    };
  }

  // ORTAK HTTP İSTEK YÖNETİMİ

  static Future<Map<String, dynamic>> _sendRequest(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(timeout);

      if (response.statusCode == 503) {
        throw Exception('Servis şu anda yoğun. Lütfen tekrar deneyin.');
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Sunucudan beklenmeyen bir yanıt alındı.');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final errorMessage = decoded['error']?.toString();

      switch (response.statusCode) {
        case 400:
          throw Exception(errorMessage ?? 'Gönderilen bilgiler geçersiz.');

        case 413:
          throw Exception(errorMessage ?? 'Gönderilen veri çok büyük.');

        case 415:
          throw Exception(errorMessage ?? 'Desteklenmeyen veri biçimi.');

        case 429:
          throw Exception('Çok fazla istek gönderildi. Biraz bekleyin.');

        case 500:
          throw Exception('Sunucuda bir sorun oluştu.');

        default:
          throw Exception(
            errorMessage ?? 'İşlem gerçekleştirilemedi. Tekrar deneyin.',
          );
      }
    } on TimeoutException {
      throw Exception('İstek zaman aşımına uğradı. Tekrar deneyin.');
    } on SocketException {
      throw Exception('İnternet bağlantınızı kontrol edin.');
    } on http.ClientException {
      throw Exception('Sunucuya bağlanılamadı. Tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçerli bir yanıt alınamadı.');
    }
  }
}
