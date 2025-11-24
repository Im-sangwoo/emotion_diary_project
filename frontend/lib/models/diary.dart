class Diary {
  final int id;
  final String primaryEmotion;
  final double? score;
  final String title;
  final int userId;
  final String content;
  final String? emotions;     // ← 문자열로 통일
  final String? aiFeedback;
  final DateTime createdAt;

  Diary({
    required this.id,
    required this.primaryEmotion,
    required this.score,
    required this.title,
    required this.userId,
    required this.content,
    this.emotions,
    this.aiFeedback,
    required this.createdAt,
  });

  factory Diary.fromJson(Map<String, dynamic> json) {
    return Diary(
      id: json['id'],
      primaryEmotion: json['primary_emotion'],
      score: json['score'] == null ? null : (json['score'] as num).toDouble(),
      title: json['title'] ?? "",
      userId: json['user_id'],
      content: json['content'],
      emotions: json['emotions']?.toString(),
      aiFeedback: json['ai_feedback']?.toString(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'content': content,
      'primary_emotion': primaryEmotion,
      if (score != null) 'score': score,
      if (emotions != null) 'emotions': emotions,
      if (aiFeedback != null) 'ai_feedback': aiFeedback,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get preview {
    if (content.length <= 50) {
      return content;
    }
    return '${content.substring(0, 50)}...';
  }

  String get formattedDate {
    return '${createdAt.month}월 ${createdAt.day}일';
  }

  String get emotionEmoji {
    switch (primaryEmotion.toLowerCase()) {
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

  Diary copyWith({
    int? id,
    String? primaryEmotion,
    double? score,
    String? title,
    int? userId,
    String? content,
    String? emotions,
    String? aiFeedback,
    DateTime? createdAt,
  }) {
    return Diary(
      id: id ?? this.id,
      primaryEmotion: primaryEmotion ?? this.primaryEmotion,
      score: score ?? this.score,
      title: title ?? this.title,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      emotions: emotions ?? this.emotions,
      aiFeedback: aiFeedback ?? this.aiFeedback,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
