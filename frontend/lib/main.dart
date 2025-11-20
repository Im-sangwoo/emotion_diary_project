import 'dart:async';
import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/diary_service.dart';
import 'services/user_service.dart';
import 'models/diary.dart';
import 'widgets/auth_wrapper.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(EmotionDiaryApp());
}

class EmotionDiaryApp extends StatelessWidget {
  const EmotionDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '감정 다이어리',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => AuthWrapper(),
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/diary_write': (context) => DiaryWriteScreen(),
        '/analysis': (context) => AnalysisScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Diary> _recentDiaries = [];
  bool _isLoadingDiaries = true;

  @override
  void initState() {
    super.initState();
    _loadRecentDiaries();
  }

  // 최근 일기 목록 로드 (실제 API 호출)
  Future<void> _loadRecentDiaries() async {
    setState(() {
      _isLoadingDiaries = true;
    });

    try {
      print('🔄 최근 일기 로딩 시작...');
      
      final diariesData = await DiaryService.getAllDiaries();
      final diaries = diariesData.map((data) => Diary.fromJson(data)).toList();
      
      // 최신 순으로 정렬하고 최대 5개만 표시
      diaries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      setState(() {
        _recentDiaries = diaries.take(5).toList();
        _isLoadingDiaries = false;
      });
      
      print('✅ 최근 일기 로딩 완료: ${_recentDiaries.length}개');
    } catch (e) {
      print('❌ 최근 일기 로딩 에러: $e');
      setState(() {
        _recentDiaries = [];
        _isLoadingDiaries = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('감정 다이어리'),
        backgroundColor: Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // 프로필 메뉴
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'logout') {
                // 로그아웃 확인 다이얼로그
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('로그아웃'),
                      content: Text('정말 로그아웃 하시겠습니까?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text('취소'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: Text('로그아웃'),
                        ),
                      ],
                    );
                  },
                );
                
                if (shouldLogout == true) {
                  await AuthService.signOut();
                  Navigator.of(context).pushReplacementNamed('/');
                }
              } else if (value == 'profile') {
                // 프로필 정보 다이얼로그
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('프로필 정보'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundImage: user?.profileImage != null
                                ? NetworkImage(user!.profileImage!)
                                : null,
                            backgroundColor: Color(0xFF6C63FF),
                            child: user?.profileImage == null
                                ? Icon(Icons.person, color: Colors.white, size: 40)
                                : null,
                          ),
                          SizedBox(height: 16),
                          Text(
                            user?.name ?? '사용자',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            user?.email ?? '',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('닫기'),
                        ),
                      ],
                    );
                  },
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, color: Color(0xFF6C63FF)),
                    SizedBox(width: 8),
                    Text('프로필'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('로그아웃'),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: CircleAvatar(
                radius: 18,
                backgroundImage: user?.profileImage != null
                    ? NetworkImage(user!.profileImage!)
                    : null,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: user?.profileImage == null
                    ? Icon(Icons.person, color: Colors.white, size: 20)
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadRecentDiaries,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          physics: AlwaysScrollableScrollPhysics(), // pull-to-refresh 활성화
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // 사용자 인사말 카드
            if (user != null)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6C63FF).withOpacity(0.1), Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: user.profileImage != null
                            ? NetworkImage(user.profileImage!)
                            : null,
                        backgroundColor: Color(0xFF6C63FF),
                        child: user.profileImage == null
                            ? Icon(Icons.person, color: Colors.white, size: 30)
                            : null,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${user.name}님, 안녕하세요! 👋',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6C63FF),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '오늘도 소중한 하루를 기록해보세요',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            SizedBox(height: 16),
            
            // 오늘의 감정 카드 - 백엔드 API: GET /api/emotion/today
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade300, Colors.purple.shade300],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '오늘의 감정',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '😊 긍정적',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '전반적으로 밝은 하루를 보내고 계시네요!',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24),
            
            // 빠른 액션 버튼들
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    // 일기 작성 화면으로 이동
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => DiaryWriteScreen()),
                      );
                      
                      // 일기 작성 완료 후 목록 새로고침
                      if (result == true) {
                        _loadRecentDiaries();
                      }
                    },
                    icon: Icon(Icons.edit),
                    label: Text('일기 쓰기'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AnalysisScreen()),
                      );
                    },
                    icon: Icon(Icons.analytics),
                    label: Text('감정 분석'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '최근 일기',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                if (_isLoadingDiaries)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // 최근 일기 목록 (실제 API 데이터 사용)
            if (_isLoadingDiaries)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_recentDiaries.isEmpty)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.book_outlined, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        '아직 작성된 일기가 없습니다',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '첫 번째 일기를 작성해보세요!',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._recentDiaries.map((diary) {
                return Card(
                  margin: EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey.shade100,
                      child: Text(
                        diary.emotionEmoji,
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(diary.formattedDate),
                    subtitle: Text(
                      diary.title.isNotEmpty ? diary.title : diary.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      // 일기 상세보기 화면으로 이동
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DiaryDetailScreen(diary: diary),
                        ),
                      );
                      
                      // 상세보기에서 삭제 등의 작업 후 돌아온 경우 목록 새로고침
                      if (result == true) {
                        _loadRecentDiaries();
                      }
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DiaryWriteScreen()),
          );
          
          // 일기 작성 완료 후 목록 새로고침
          if (result == true) {
            _loadRecentDiaries();
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

// 일기 작성 화면
class DiaryWriteScreen extends StatefulWidget {
  const DiaryWriteScreen({super.key});

  @override
  _DiaryWriteScreenState createState() => _DiaryWriteScreenState();
}

class _DiaryWriteScreenState extends State<DiaryWriteScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isAnalyzing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('일기 쓰기'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isAnalyzing ? null : _analyzeEmotion,
            child: Text('분석하기'),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${DateTime.now().year}년 ${DateTime.now().month}월 ${DateTime.now().day}일',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            
            SizedBox(height: 20),
            
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration(
                    hintText: '오늘 하루는 어땠나요?\n자유롭게 적어보세요...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null : _analyzeEmotion,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isAnalyzing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('분석 중...'),
                        ],
                      )
                    : Text('감정 분석하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _analyzeEmotion() async {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('일기를 작성해주세요.')),
      );
      return;
    }

    setState(() => _isAnalyzing = true);
    
    try {
      print('📝 일기 저장 및 감정 분석 시작...');
      
      final currentUser = AuthService.currentUser;
      if (currentUser == null) {
        throw Exception('로그인이 필요합니다');
      }

      // 1. 일기 저장 (실제 API 호출)
      final diaryContent = _controller.text.trim();
      final saveResult = await DiaryService.createDiary(
        title: '${DateTime.now().month}월 ${DateTime.now().day}일 일기',
        content: diaryContent,
        userId: 1,
      );

      if (saveResult == null) {
        throw Exception('일기 저장에 실패했습니다');
      }

      // 2. 서버에서 이미 감정 분석이 완료되었으므로 결과 사용
      final serverEmotion = saveResult['emotion'] ?? '중립';
      
      // 더 자세한 감정 분석이 필요한 경우 (선택사항)
      final detailedAnalysis = await DiaryService.analyzeEmotion(diaryContent);
      
      print('✅ 일기 저장 및 분석 완료: 서버 감정=$serverEmotion');
      
      setState(() => _isAnalyzing = false);
      
      // 분석 결과 화면으로 이동 (서버 결과와 상세 분석 결과 모두 전달)
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnalysisScreen(
            analysisResult: {
              'server_emotion': serverEmotion,
              'detailed_analysis': detailedAnalysis,
              'diary_id': saveResult['id'],
            },
            diaryContent: diaryContent,
          ),
        ),
      );

      // 일기 작성 완료 후 홈 화면 새로고침을 위한 이벤트
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('일기가 성공적으로 저장되었습니다!'),
          backgroundColor: Colors.green,
        ),
      );

      // 성공 시 홈 화면으로 돌아가면서 새로고침 신호 전달
      Navigator.of(context).pop(true);
      
    } catch (e) {
      print('❌ 일기 저장/분석 에러: $e');
      
      setState(() => _isAnalyzing = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('오류가 발생했습니다: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// 감정 분석 결과 화면
class AnalysisScreen extends StatefulWidget {
  final Map<String, dynamic>? analysisResult;
  final String? diaryContent;
  
  const AnalysisScreen({
    super.key,
    this.analysisResult,
    this.diaryContent,
  });

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  Map<String, dynamic>? latestDiary;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLatestDiary();
  }

  Future<void> _loadLatestDiary() async {
    try {
      final diaries = await DiaryService.getAllDiaries();
      if (diaries.isNotEmpty) {
        // 최신 일기 선택 (날짜순 정렬 후 첫 번째)
        // JSON Map에서 created_at 필드로 정렬
        diaries.sort((a, b) {
          final dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
          final dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
          return dateB.compareTo(dateA);
        });
        
        setState(() {
          latestDiary = diaries.first;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('최신 일기 로딩 에러: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('감정 분석 결과'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('최신 일기 분석 중...'),
            ],
          ),
        ),
      );
    }

    if (latestDiary == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('감정 분석 결과'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sentiment_neutral, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('분석할 일기가 없습니다.'),
              SizedBox(height: 8),
              Text('먼저 일기를 작성해 주세요.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('감정 분석 결과'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // 주요 감정 표시 - 백엔드 API: GET /api/emotion/analysis/{diary_id}
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade300, Colors.pink.shade300],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(_getEmotionEmoji(), style: TextStyle(fontSize: 64)),
                  SizedBox(height: 12),
                  Text(
                    _getEmotionName(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _getEmotionDescription(),
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24),
            
            // 감정 분석 상세 정보 - 백엔드 실제 데이터 사용
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.analytics, color: Color(0xFF6C63FF)),
                        SizedBox(width: 8),
                        Text(
                          '분석 정보',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    _buildInfoRow('감정', _getEmotionName()),
                    _buildInfoRow('일기 제목', latestDiary?['title'] ?? '제목 없음'),
                    _buildInfoRow('작성일', _formatDate(latestDiary?['created_at']) ?? '알 수 없음'),
                    _buildInfoRow('일기 ID', '${latestDiary?['id'] ?? 'N/A'}'),
                    _buildInfoRow('내용 미리보기', _getContentPreview()),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 24),
            
            // AI 피드백 받기 버튼 - 백엔드 API: POST /api/feedback/generate
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: AI 피드백 화면으로 이동
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('피드백 기능은 백엔드 연동 후 구현됩니다.')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text('맞춤 피드백 받기'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
  
  // 서버에서 받은 감정 분석 결과 처리 메서드들
  String _getEmotionEmoji() {
    // 최신 일기의 감정 사용 (JSON Map에서 접근)
    return latestDiary?['emotion_emoji'] ?? '😐';
  }
  
  String _getEmotionName() {
    // 최신 일기의 감정 사용 (JSON Map에서 접근)
    return latestDiary?['primary_emotion'] ?? '중립';
  }
  
  String _getEmotionDescription() {
    final emotion = latestDiary?['primary_emotion'] ?? '중립';
    
    // 날짜 포맷팅
    String diaryDate = '알 수 없음';
    if (latestDiary?['created_at'] != null) {
      try {
        final date = DateTime.parse(latestDiary!['created_at']);
        diaryDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      } catch (e) {
        diaryDate = '알 수 없음';
      }
    }
    
    switch (emotion) {
      case '기쁨':
      case '행복':
        return '긍정적인 감정이 감지되었습니다 ($diaryDate 작성)';
      case '슬픔':
        return '슬픈 감정이 감지되었습니다 ($diaryDate 작성)';
      case '분노':
        return '화난 감정이 감지되었습니다 ($diaryDate 작성)';
      case '놀람':
        return '놀라는 감정이 감지되었습니다 ($diaryDate 작성)';
      case '두려움':
        return '두려운 감정이 감지되었습니다 ($diaryDate 작성)';
      case '혐오':
        return '불쾌한 감정이 감지되었습니다 ($diaryDate 작성)';
      default:
        return '중립적인 감정입니다 ($diaryDate 작성)';
    }
  }
  
  String? _formatDate(String? dateString) {
    if (dateString == null) return null;
    try {
      final date = DateTime.parse(dateString);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return null;
    }
  }
  
  String _getContentPreview() {
    final content = latestDiary?['content'];
    if (content == null || content.toString().isEmpty) {
      return '내용 없음';
    }
    
    final contentStr = content.toString();
    return contentStr.length > 30 
        ? '${contentStr.substring(0, 30)}...' 
        : contentStr;
  }
}

// 일기 상세보기 화면
class DiaryDetailScreen extends StatefulWidget {
  final Diary diary;
  
  const DiaryDetailScreen({
    super.key,
    required this.diary,
  });

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  bool _isDeleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isDeleted ? '일기 삭제됨' : '일기 상세보기'),
        backgroundColor: _isDeleted ? Colors.red[50] : Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: _isDeleted ? [] : [
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () => _showDeleteDialog(context),
          ),
        ],
      ),
      body: _isDeleted 
        ? _buildDeletedView()
        : SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // 감정 헤더
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getEmotionColors(),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    widget.diary.emotionEmoji,
                    style: TextStyle(fontSize: 64),
                  ),
                  SizedBox(height: 8),
                  Text(
                    widget.diary.primaryEmotion ?? '중립',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    widget.diary.formattedDate,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24),
            
            // 제목
            if (widget.diary.title.isNotEmpty) ...[
              Text(
                '제목',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Text(
                  widget.diary.title,
                  style: TextStyle(fontSize: 16),
                ),
              ),
              SizedBox(height: 24),
            ],
            
            // 내용
            Text(
              '내용',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Text(
                widget.diary.content,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),
            
            SizedBox(height: 24),
            
            // 감정 분석 결과
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.psychology, color: Color(0xFF6C63FF)),
                        SizedBox(width: 8),
                        Text(
                          '감정 분석 결과',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      '주요 감정: ${widget.diary.primaryEmotion ?? '중립'}',
                      style: TextStyle(fontSize: 16),
                    ),
                    if (widget.diary.id != null) ...[
                      SizedBox(height: 4),
                      Text(
                        '일기 ID: ${widget.diary.id}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  List<Color> _getEmotionColors() {
    switch (widget.diary.primaryEmotion) {
      case '기쁨':
      case '행복':
        return [Colors.orange.shade300, Colors.yellow.shade300];
      case '슬픔':
        return [Colors.blue.shade300, Colors.indigo.shade300];
      case '분노':
        return [Colors.red.shade300, Colors.pink.shade300];
      case '놀람':
        return [Colors.purple.shade300, Colors.deepPurple.shade300];
      case '두려움':
        return [Colors.grey.shade400, Colors.blueGrey.shade400];
      case '혐오':
        return [Colors.brown.shade300, Colors.grey.shade500];
      default:
        return [Colors.grey.shade300, Colors.blueGrey.shade300];
    }
  }
  
  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('일기 삭제'),
          content: Text('이 일기를 삭제하시겠습니까?\n삭제된 일기는 복구할 수 없습니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('취소'),
            ),
            TextButton(
              onPressed: () => _deleteDiary(context),
              child: Text('삭제', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
  
  void _deleteDiary(BuildContext context) async {
    // 다이얼로그 닫기
    Navigator.of(context).pop();
    
    print('🗑️ 삭제 시작: ID=${widget.diary.id}');
    
    // 삭제 API 호출만 수행 (Navigator 사용 안함)
    try {
      final success = await DiaryService.deleteDiary(widget.diary.id!);
      
      if (success) {
        print('✅ 삭제 성공! 뒤로가기 버튼을 눌러 목록으로 돌아가세요.');
        
        // setState로 UI만 업데이트
        if (mounted) {
          setState(() {
            _isDeleted = true;
          });
        }
      } else {
        print('❌ 삭제 실패');
      }
      
    } catch (e) {
      print('❌ 삭제 오류: $e');
    }
  }

  Widget _buildDeletedView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 80,
            ),
            SizedBox(height: 24),
            Text(
              '일기가 삭제되었습니다',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 16),
            Text(
              '뒤로가기 버튼을 눌러 목록으로 돌아가세요',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              icon: Icon(Icons.arrow_back),
              label: Text('목록으로 돌아가기'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
