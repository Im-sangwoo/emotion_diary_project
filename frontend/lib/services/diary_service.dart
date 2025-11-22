import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class DiaryService {
  static const String baseUrl = AuthService.baseUrl;

  // 모든 일기 가져오기 (백엔드: GET /diaries)
  static Future<List<dynamic>> getAllDiaries() async {
    try {
      print('📖 일기 목록 조회 시작: $baseUrl/diaries');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.get(
        Uri.parse("$baseUrl/diaries"),
        headers: await AuthService.getAuthHeaders(),
      );
      
      print('📖 응답 상태: ${response.statusCode}');
      print('📖 응답 내용: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> diaries = jsonDecode(response.body);
        print('✅ 일기 목록 조회 성공: ${diaries.length}개');
        return diaries;
      } else {
        print('❌ 일기 목록 조회 실패: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ 일기 목록 조회 에러: $e');
      return [];
    }
  }



  // 일기 작성 (백엔드: POST /diaries - 추후 구현 예정)
  static Future<bool> createDiary({
    required String title,
    required String content, required String emotion,
  }) async {
    try {
      print('✍️ 일기 작성 시작');

      final headers = await AuthService.getAuthHeaders();

      final userId = AuthService.currentUser?.id;  // 🔥 로그인한 유저 ID 필요

      final body = {
        'user_id': userId,
        'title': title,
        'content': content,
      };

      print('📤 요청 바디: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse('$baseUrl/diaries'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('✍️ 일기 작성 응답: ${response.statusCode}');
      print('✍️ 응답 내용: ${response.body}');

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('❌ 일기 작성 에러: $e');
      return false;
    }
  }


  // 감정 분석 요청 (백엔드: POST /emotion/analyze - 추후 구현 예정)
  static Future<Map<String, dynamic>?> analyzeEmotion(String content) async {
    try {
      print('🔍 감정 분석 시작');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/emotion/analyze'),
        headers: headers,
        body: jsonEncode({
          'content': content,
        }),
      );
      
      print('🔍 감정 분석 응답: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('✅ 감정 분석 성공');
        return result;
      } else {
        print('❌ 감정 분석 실패: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ 감정 분석 에러: $e');
      return null;
    }
  }
}