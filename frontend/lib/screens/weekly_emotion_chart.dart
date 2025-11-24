import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/diary_service.dart';
import 'package:fl_chart/fl_chart.dart';

class WeeklyEmotionChart extends StatefulWidget {
  const WeeklyEmotionChart({super.key});

  @override
  State<WeeklyEmotionChart> createState() => _WeeklyEmotionChartState();
}

class _WeeklyEmotionChartState extends State<WeeklyEmotionChart> {
  bool _loading = true;
  List<String> _days = [];
  List<String> _emotions = [];
  List<double> _scores = [];

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    final userId = AuthService.currentUserId;
    if (userId == null) return;

    try {
      final data = await DiaryService.getWeeklyEmotion(userId);

      if (!mounted) return;   // ← 추가

      setState(() {
        _days = (data["days"] as List?)?.cast<String>() ?? [];
        _emotions = (data["emotions"] as List?)?.cast<String>() ?? [];

        final rawScores = data["scores"];

        if (rawScores is List) {
          _scores = rawScores
              .map((e) {
            if (e == null) return 0.0;
            if (e is num) return e.toDouble();
            return 0.0;
          })
              .toList();
        } else {
          _scores = <double>[];
        }

        _loading = false;
      });

    } catch (e) {
      if (!mounted) return;   // ← 추가

      print("❌ 주간 감정 로드 실패: $e");
      setState(() => _loading = false);
    }
  }


  double emotionToValue(String emotion) {
    switch (emotion) {
      case "기쁨":
        return 5;
      case "중립":
        return 4;
      case "불안":
        return 3;
      case "분노":
        return 2;
      case "슬픔":
        return 1;
      default:
        return 0; // 분석 전
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_days.isEmpty) {
      return const Center(child: Text("최근 일기가 없어요."));
    }

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 5,
        gridData: FlGridData(show: true),
        borderData: FlBorderData(show: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index < 0 || index >= _days.length) return Container();
                return Text(_days[index].substring(5), style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 1:
                    return const Text("슬픔");
                  case 2:
                    return const Text("분노");
                  case 3:
                    return const Text("불안");
                  case 4:
                    return const Text("중립");
                  case 5:
                    return const Text("기쁨");
                }
                return const Text("");
              },
            ),
          ),
          rightTitles: AxisTitles(),
          topTitles: AxisTitles(),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              _days.length,
                  (i) => FlSpot(i.toDouble(), _scores.isNotEmpty ? _scores[i] : 0),
            ),
            isCurved: true,
            barWidth: 3,
            color: Colors.deepPurple,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.purple.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }
}
