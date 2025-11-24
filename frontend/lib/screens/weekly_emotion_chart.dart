import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

class WeeklyEmotionChart extends StatefulWidget {
  const WeeklyEmotionChart({super.key});

  @override
  State<WeeklyEmotionChart> createState() => _WeeklyEmotionChartState();
}

class _WeeklyEmotionChartState extends State<WeeklyEmotionChart> {
  List<String> days = [];
  List<String> emotions = [];
  bool loading = true;

  // 감정 → 수치 매핑 (그래프를 위해 숫자로 바꿔야 함)
  final Map<String, double> emotionToValue = {
    "기쁨": 4,
    "중립": 3,
    "불안": 2,
    "슬픔": 1,
    "분노": 0,
  };

  // 수치 → 감정 라벨
  final Map<double, String> valueToEmotion = {
    4: "기쁨",
    3: "중립",
    2: "불안",
    1: "슬픔",
    0: "분노",
  };

  @override
  void initState() {
    super.initState();
    fetchWeeklyStats();
  }

  Future<void> fetchWeeklyStats() async {
    try {
      final res = await http.get(
        Uri.parse("http://127.0.0.1:8000/emotion/stats/weekly"),
      );

      final data = json.decode(res.body);

      setState(() {
        days = List<String>.from(data["days"]);
        emotions = List<String>.from(data["emotions"]);
        loading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (days.isEmpty || emotions.isEmpty) {
      return const Center(child: Text("최근 일기가 없어요."));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 4,
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (valueToEmotion.containsKey(value)) {
                    return Text(valueToEmotion[value]!,
                        style: const TextStyle(fontSize: 12));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  int idx = value.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox();
                  return Text(
                    days[idx].substring(5), // 월-일만 표시
                    style: const TextStyle(fontSize: 11),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                emotions.length,
                    (i) => FlSpot(i.toDouble(), emotionToValue[emotions[i]]!),
              ),
              isCurved: true,
              barWidth: 3,
              color: Colors.blueAccent,
              dotData: const FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }
}
