import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class DiaryService {
  static const String baseUrl = AuthService.baseUrl;

  // -------------------------
  //  모든 일기 조회
  // -------------------------
  static Future<List<dynamic>> getAllDiaries() async {
    try {
      final userId = AuthService.currentUserId;
      if (userId == null) return [];

      final response = await http.get(
        Uri.parse("$baseUrl/diaries?user_id=$userId"),
        headers: await AuthService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // -------------------------
  //  일기 직접 작성 (사용 가능)
  // -------------------------
  static Future<bool> createDiary({
    required String title,
    required String content,
    required String emotion,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final userId = AuthService.currentUserId;

      final body = {
        'user_id': userId,
        'title': title,
        'content': content,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/diaries'),
        headers: headers,
        body: jsonEncode(body),
      );

      return response.statusCode == 200;
    } catch (e) {
      rethrow;
    }
  }

  // -------------------------
  //  🔥 새로운 API: 일기 저장 + 감정 분석 한번에
  // -------------------------
  static Future<Map<String, dynamic>> analyzeAndSaveDiary({
    required String content,
    String title = '',
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final userId = AuthService.currentUserId;

      final body = {
        'user_id': userId,
        'title': title,
        'content': content,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/diaries/analyze_and_save'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception("일기 저장 및 분석 실패: ${response.body}");
      }
    } catch (e) {
      rethrow;
    }
  }

  // -------------------------
  //  일기 삭제
  // -------------------------
  static Future<bool> deleteDiary(int diaryId) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/diaries/$diaryId'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> getWeeklyEmotion(int userId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/emotion/stats/weekly?user_id=$userId"),
      headers: await AuthService.getAuthHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('주간 기록 조회 실패 (${response.statusCode})');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
