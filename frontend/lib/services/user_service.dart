import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class UserService {
  static const String baseUrl = AuthService.baseUrl;
  
  // 모든 사용자 가져오기 (백엔드: GET /users)
  static Future<List<dynamic>> getAllUsers() async {
    try {
      print('👥 사용자 목록 조회 시작: $baseUrl/users');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: headers,
      );
      
      print('👥 응답 상태: ${response.statusCode}');
      print('👥 응답 내용: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> users = jsonDecode(response.body);
        print('✅ 사용자 목록 조회 성공: ${users.length}개');
        return users;
      } else {
        print('❌ 사용자 목록 조회 실패: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ 사용자 목록 조회 에러: $e');
      return [];
    }
  }
  
  // 특정 사용자 정보 가져오기 (백엔드: GET /users/{user_id} - 추후 구현 예정)
  static Future<Map<String, dynamic>?> getUser(String userId) async {
    try {
      print('👤 사용자 정보 조회: $userId');
      
      final headers = await AuthService.getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/users/$userId'),
        headers: headers,
      );
      
      print('👤 사용자 조회 응답: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final user = jsonDecode(response.body);
        print('✅ 사용자 조회 성공');
        return user;
      } else {
        print('❌ 사용자 조회 실패: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ 사용자 조회 에러: $e');
      return null;
    }
  }
}