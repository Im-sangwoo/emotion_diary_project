import 'dart:async';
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
      
      // 타임아웃 설정 및 재시도 로직
      final response = await http.get(
        Uri.parse('$baseUrl/diaries'),
        headers: headers,
      ).timeout(Duration(seconds: 10));
      
      print('📖 응답 상태: ${response.statusCode}');
      print('📖 응답 내용 (처음 100자): ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}...');
      
      if (response.statusCode == 200) {
        final List<dynamic> diaries = jsonDecode(response.body);
        print('✅ 일기 목록 조회 성공: ${diaries.length}개');
        return diaries;
      } else {
        print('❌ 일기 목록 조회 실패: ${response.statusCode} - ${response.body}');
        return [];
      }
    } on TimeoutException {
      print('❌ 일기 목록 조회 타임아웃: 10초 초과');
      return [];
    } catch (e) {
      print('❌ 일기 목록 조회 에러: $e');
      if (e.toString().contains('Failed to fetch') || e.toString().contains('ClientException')) {
        print('🔄 서버 연결 불가 - ngrok 주소가 변경되었거나 서버가 중단되었을 수 있습니다');
        print('💡 해결 방법: 백엔드 팀에게 새로운 ngrok 주소를 요청하세요');
      }
      return [];
    }
  }
  
  // 일기 작성 (백엔드: POST /diaries)
  static Future<Map<String, dynamic>?> createDiary({
    required String title,
    required String content,
    int userId = 1,  // 기본값 설정
  }) async {
    try {
      print('✍️ 일기 작성 시작: $title');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/diaries'),
        headers: headers,
        body: jsonEncode({
          'title': title,
          'content': content,
          'user_id': userId,
        }),
      );
      
      print('✍️ 일기 작성 응답: ${response.statusCode}');
      print('✍️ 응답 내용: ${response.body}');
      
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('✅ 일기 작성 성공: ID=${result['id']}, 감정=${result['emotion']}');
        return result;
      } else {
        print('❌ 일기 작성 실패: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ 일기 작성 에러: $e');
      return null;
    }
  }
  
  // 감정 분석 요청 (백엔드: POST /emotion/analyze)
  static Future<Map<String, dynamic>?> analyzeEmotion(String content) async {
    try {
      print('🔍 감정 분석 시작: $content');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/emotion/analyze'),
        headers: headers,
        body: jsonEncode({
          'content': content,  // API에서 'content' 필드를 요구함
        }),
      );
      
      print('🔍 감정 분석 응답: ${response.statusCode}');
      print('🔍 응답 내용: ${response.body}');
      
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('✅ 감정 분석 성공: ${result['emotion']}');
        return result;
      } else {
        print('❌ 감정 분석 실패: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ 감정 분석 에러: $e');
      return null;
    }
  }
  
  // 일기 삭제 (백엔드: DELETE /diaries/{diary_id})
  static Future<bool> deleteDiary(int diaryId) async {
    try {
      print('🗑️ 일기 삭제 시작: ID=$diaryId');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/diaries/$diaryId'),
        headers: headers,
      );
      
      print('🗑️ 일기 삭제 응답: ${response.statusCode}');
      print('🗑️ 응답 내용: ${response.body}');
      
      if (response.statusCode == 200) {
        print('✅ 일기 삭제 성공: ID=$diaryId');
        return true;
      } else {
        print('❌ 일기 삭제 실패: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ 일기 삭제 에러: $e');
      return false;
    }
  }
}