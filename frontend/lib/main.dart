import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/diary_service.dart';
import 'services/user_service.dart';
import 'models/diary.dart';
import 'widgets/auth_wrapper.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

// ★ 오늘 감정 데이터 추가
  String _todayEmotion = "로딩 중...";
  String _todayEmoji = "⏳";



  @override
  void initState() {
    super.initState();
    _loadRecentDiaries();
    _loadTodayEmotion();   // ★ 추가
  }


  Future<void> _loadTodayEmotion() async {
    try {
      final emotionData = await DiaryService.getTodayEmotion();

      if (!mounted) return;

      setState(() {
        _todayEmotion = emotionData["emotion"] ?? "분석 없음";
        _todayEmoji = emotionData["emoji"] ?? "😐";
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _todayEmotion = "불러오기 실패";
        _todayEmoji = "❌";
      });
    }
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

      diaries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (!mounted) return;   // ← 추가

      setState(() {
        _recentDiaries = diaries.take(5).toList();
        _isLoadingDiaries = false;
      });

    } catch (e) {
      print('❌ 최근 일기 로딩 에러: $e');

      if (!mounted) return;   // ← 추가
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
                    '$_todayEmoji $_todayEmotion',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '당신의 하루 감정을 분석했어요!',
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


            else ..._recentDiaries.map((diary) {
                return Dismissible(
                  key: Key(diary.id.toString()),
                  direction: DismissDirection.endToStart, // 오른쪽 → 왼쪽 스와이프
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: Icon(Icons.delete, color: Colors.white, size: 28),
                  ),

                  confirmDismiss: (direction) async {
                    return await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text("삭제하시겠습니까?"),
                        content: Text("삭제된 일기는 복구할 수 없습니다."),
                        actions: [
                          TextButton(
                            child: Text("취소"),
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                          TextButton(
                            child: Text("삭제", style: TextStyle(color: Colors.red)),
                            onPressed: () => Navigator.of(context).pop(true),
                          ),
                        ],
                      ),
                    );
                  },

                  onDismissed: (direction) async {
                    bool ok = await DiaryService.deleteDiary(diary.id!);

                    if (ok) {
                      setState(() {
                        _recentDiaries.remove(diary);
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("일기가 삭제되었습니다.")),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("삭제 실패")),
                      );
                    }
                  },

                  child: Card(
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
                      onTap: () {
                        // TODO: 상세보기 구현 가능
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("일기 상세보기: ${diary.title}")),
                        );
                      },
                    ),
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
      final saveSuccess = await DiaryService.createDiary(
        content: diaryContent,
        emotion: 'analyzing', title: '', // 분석 중 상태
      );

      if (!saveSuccess) {
        throw Exception('일기 저장에 실패했습니다');
      }

      // 2. 감정 분석 요청 (실제 API 호출)
      final analysisResult = await DiaryService.analyzeEmotion(diaryContent);

      print('✅ 일기 저장 및 분석 완료');

      setState(() => _isAnalyzing = false);

      // 분석 결과 화면으로 이동 (결과 데이터 전달)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnalysisScreen(
            analysisResult: analysisResult,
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

      // 백엔드에서 보낸 에러 메시지 그대로 보여주기
      final message = e.toString()
          .replaceAll("Exception:", "")
          .replaceAll("Unhandled Exception:", "")
          .trim();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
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
class AnalysisScreen extends StatelessWidget {
  final Map<String, dynamic>? analysisResult;
  final String? diaryContent;

  const AnalysisScreen({
    super.key,
    this.analysisResult,
    this.diaryContent,
  });

  @override
  Widget build(BuildContext context) {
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
                  Text('😊', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 12),
                  Text(
                    '긍정적',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '85% 긍정적인 감정이 감지되었습니다',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // 감정 분포 차트
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '감정 분포',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    _buildEmotionBar('기쁨', 0.4, Colors.yellow),
                    _buildEmotionBar('만족', 0.3, Colors.green),
                    _buildEmotionBar('평온', 0.15, Colors.blue),
                    _buildEmotionBar('우울', 0.1, Colors.grey),
                    _buildEmotionBar('분노', 0.05, Colors.red),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // 키워드 분석 - 백엔드 데이터: keywords 배열
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '주요 키워드',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: ['친구', '성공', '기쁨', '만족', '성취감']
                          .map((keyword) => Chip(label: Text(keyword)))
                          .toList(),
                    ),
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

  Widget _buildEmotionBar(String emotion, double value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 60, child: Text(emotion)),
          Expanded(
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          SizedBox(width: 8),
          Text('${(value * 100).toInt()}%'),
        ],
      ),
    );
  }
}
