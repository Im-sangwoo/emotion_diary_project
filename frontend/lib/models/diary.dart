class Diary {
  final int? id;
  final int userId;
  final String title;
  final String content;
  final Map<String, dynamic>? emotions; // JSON 형태의 감정 분석 결과
  final Map<String, dynamic>? score;    // JSON 형태의 점수
  final String? primaryEmotion;         // 주요 감정
  final String? aiFeedback;             // AI 피드백
  final DateTime createdAt;

  Diary({
    this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.emotions,
    this.score,
    this.primaryEmotion,
    this.aiFeedback,
    required this.createdAt,
  });

  // JSON에서 Diary 객체로 변환 (백엔드 응답 → Flutter 객체)
  factory Diary.fromJson(Map<String, dynamic> json) {
    return Diary(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      emotions: json['emotions'],
      score: json['score'],
      primaryEmotion: json['primary_emotion'],
      aiFeedback: json['ai_feedback'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  // Diary 객체를 JSON으로 변환 (Flutter 객체 → 백엔드 요청)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'title': title,
      'content': content,
      if (emotions != null) 'emotions': emotions,
      if (score != null) 'score': score,
      if (primaryEmotion != null) 'primary_emotion': primaryEmotion,
      if (aiFeedback != null) 'ai_feedback': aiFeedback,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // 일기 미리보기 텍스트 (최대 50자)
  String get preview {
    if (content.length <= 50) {
      return content;
    }
    return '${content.substring(0, 50)}...';
  }

  // 날짜를 한국어 형태로 포맷 (예: "11월 8일")
  String get formattedDate {
    return '${createdAt.month}월 ${createdAt.day}일';
  }

  // 주요 감정에 따른 이모지
  String get emotionEmoji {
    switch (primaryEmotion?.toLowerCase()) {
      case 'joy':
      case '기쁨':
        return '😊';
      case 'sadness':
      case '슬픔':
        return '😢';
      case 'anger':
      case '분노':
        return '😡';
      case 'fear':
      case '두려움':
        return '😰';
      case 'surprise':
      case '놀라움':
        return '😲';
      case 'disgust':
      case '혐오':
        return '😤';
      case 'neutral':
      case '중성':
      case '평온':
        return '😐';
      default:
        return '🤔';
    }
  }

  // 복사본 생성 (일부 필드 수정용)
  Diary copyWith({
    int? id,
    int? userId,
    String? title,
    String? content,
    Map<String, dynamic>? emotions,
    Map<String, dynamic>? score,
    String? primaryEmotion,
    String? aiFeedback,
    DateTime? createdAt,
  }) {
    return Diary(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      emotions: emotions ?? this.emotions,
      score: score ?? this.score,
      primaryEmotion: primaryEmotion ?? this.primaryEmotion,
      aiFeedback: aiFeedback ?? this.aiFeedback,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}