import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class DiaryService {
  static const String baseUrl = AuthService.baseUrl;

  // 모든 일기 가져오기 (백엔드: GET /diaries?user_id=2)
  static Future<List<dynamic>> getAllDiaries() async {
    try {
      final userId = AuthService.currentUserId;

      if (userId == null) {
        print("❌ userId 없음. 로그인 필요.");
        return [];
      }

      print('📖 일기 목록 조회 시작: $baseUrl/diaries?user_id=$userId');

      final response = await http.get(
        Uri.parse("$baseUrl/diaries?user_id=$userId"),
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

  // 일기 작성 (백엔드: POST /diaries)
  static Future<bool> createDiary({
    required String title,
    required String content,
    required String emotion,
  }) async {
    try {
      print('✍️ 일기 작성 시작');

      final headers = await AuthService.getAuthHeaders();
      final userId = AuthService.currentUserId;

      if (userId == null) {
        print("❌ userId 없음. 로그인 필요.");
        return false;
      }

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

      // 🚨 백엔드에서 보낸 에러 메시지를 그대로 UI에 띄우기 위해 throw
      if (response.statusCode >= 400) {
        final error = jsonDecode(response.body);

        throw Exception(error['detail'] ?? "알 수 없는 오류가 발생했습니다.");
      }

      return true;
    } catch (e) {
      print('❌ 일기 작성 에러: $e');
      throw e; // ❗ 여기서 다시 던져야 화면에서 잡을 수 있음
    }
  }

  static Future<bool> deleteDiary(int diaryId) async {
    try {
      print('🗑️ 일기 삭제 시작: $diaryId');

      final headers = await AuthService.getAuthHeaders();

      final response = await http.delete(
        Uri.parse('$baseUrl/diaries/$diaryId'),
        headers: headers,
      );

      print('🗑️ 삭제 응답 상태: ${response.statusCode}');
      print('🗑️ 삭제 응답 내용: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('❌ 일기 삭제 에러: $e');
      return false;
    }
  }


  // 감정 분석 요청 (백엔드: POST /emotion/analyze)
  static Future<Map<String, dynamic>?> analyzeEmotion(String content) async {
    try {
      print('🔍 감정 분석 시작');

      final headers = await AuthService.getAuthHeaders();

      final response = await http.post(
        Uri.parse('$baseUrl/emotion/analyze'),
        headers: headers,
        body: jsonEncode({'content': content}),
      );

      print('🔍 감정 분석 응답: ${response.statusCode}');
      print('🔍 응답 내용: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('❌ 감정 분석 실패: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ 감정 분석 에러: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> getTodayEmotion() async {
    final url = Uri.parse("$baseUrl/emotion/today");

    final response = await http.get(url, headers: {
      "Content-Type": "application/json",
    });

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("오늘 감정 불러오기 실패: ${response.body}");
    }
  }
}
