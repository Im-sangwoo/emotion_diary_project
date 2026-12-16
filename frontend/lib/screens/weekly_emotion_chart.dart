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
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    final userId = AuthService.currentUserId;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      if (userId == null) throw StateError('로그인이 필요합니다.');
      final data = await DiaryService.getWeeklyEmotion(userId);
      final days = List<String>.from(data['days'] as List);
      final emotions = List<String>.from(data['emotions'] as List);
      if (days.length != emotions.length) {
        throw const FormatException('주간 기록 형식 오류');
      }
      if (!mounted) return;
      setState(() {
        _days = days;
        _emotions = emotions;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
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

    if (_failed) {
      return Center(
        child: TextButton(
          onPressed: _loadWeeklyData,
          child: const Text('주간 기록을 불러오지 못했어요. 다시 시도'),
        ),
      );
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
                if (value != value.roundToDouble()) return const SizedBox.shrink();
                int index = value.toInt();
                if (index < 0 || index >= _days.length) return Container();
                return Text((_days[index].length == 10 ? _days[index].substring(5) : _days[index]), style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 48,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0:
                    return const Text("미분석");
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
                  (i) => FlSpot(i.toDouble(), emotionToValue(_emotions[i])),
            ),
            isCurved: false,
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
