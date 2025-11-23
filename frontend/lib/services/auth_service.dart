import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = "https://emotiondiaryproject-production.up.railway.app";

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile', 'openid'],
    serverClientId: "117522615292-kqffqtbb54t6rplh86avnps6m90i19mu.apps.googleusercontent.com",
    forceCodeForRefreshToken: true,
  );

  static User? _currentUser;
  static int? currentUserId; // 🔥 user_id 저장용

  static User? get currentUser => _currentUser;

  // Google 로그인
  // Google 로그인
  static Future<User?> signInWithGoogle() async {
    try {
      print('🔐 Google 로그인 시작');

      final account = await _googleSignIn.signIn();
      if (account == null) {
        print("❌ 로그인 취소됨");
        return null;
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) {
        print("❌ ID Token 없음");
        return null;
      }

      final response = await http.post(
        Uri.parse("$baseUrl/auth/google"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id_token": idToken}),
      );

      // 🔥🔥 서버 상세 로그 출력
      print("📡 요청 URL: $baseUrl/auth/google");
      print("📤 요청 Body: ${jsonEncode({"id_token": idToken})}");
      print("📥 응답 코드: ${response.statusCode}");
      print("📥 응답 Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("🔥 서버 응답 전체: $data");

        AuthService.currentUserId = data['user']['id'];
        print("🔐 저장된 user_id: ${AuthService.currentUserId}");

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', data['jwt_token']);

        _currentUser = User.fromJson(data['user']);
        await prefs.setString('user_data', jsonEncode(_currentUser!.toJson()));

        currentUserId = data['user']['id'];
        print("🔐 저장된 user_id: $currentUserId");

        return _currentUser;
      }

      print("❌ 서버 로그인 실패: ${response.statusCode}");
      return null;
    } catch (e, stack) {
      print("❌ 로그인 오류: $e");
      print(stack);
      return null;
    }
  }

  // 로그아웃
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _currentUser = null;
      currentUserId = null;
      print("🚪 로그아웃 완료");
    } catch (e) {
      print("❌ 로그아웃 오류: $e");
    }
  }

  // JWT 토큰 가져오기
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('jwt_token');
    } catch (e) {
      return null;
    }
  }

  // API 호출 헤더
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // 로그인 상태 확인
  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      final userData = prefs.getString('user_data');

      if (token != null && userData != null) {
        _currentUser = User.fromJson(jsonDecode(userData));
        currentUserId = _currentUser?.id; // 🔥 user_id 복원
        print("🔄 로그인 상태 복원됨: user_id = $currentUserId");
        return true;
      }

      print("ℹ️ 로그인 상태 아님");
      return false;
    } catch (e) {
      print("❌ isLoggedIn 오류: $e");
      return false;
    }
  }

  // 테스트 모드 getter (사용 중)
  static bool get isTestMode => false;


}
