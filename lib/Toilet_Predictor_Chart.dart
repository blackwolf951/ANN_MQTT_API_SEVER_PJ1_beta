import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:async';

class ToiletChartPage extends StatefulWidget {
  @override
  _ToiletChartPageState createState() => _ToiletChartPageState();
}

class _ToiletChartPageState extends State<ToiletChartPage> {
  List<FlSpot> _chartData = [];
  List<FlSpot> _aiPredictionData = [];
  List<String> _deviceList = [];
  String? _selectedDevice;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadDeviceList();
    _loadChartData();
    _refreshTimer = Timer.periodic(Duration(seconds: 10), (timer) {
      _loadChartData();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadDeviceList() async {
    final db = await openDatabase('C:/MQTT_API_ISU_WEN/mqtt_data.db');
    final result = await db.rawQuery('SELECT DISTINCT mqtt_topic FROM data');

    setState(() {
      _deviceList = result.map((e) => e['mqtt_topic'] as String).toList();
      if (_deviceList.isNotEmpty) {
        _selectedDevice = _deviceList.first;
      }
    });
  }

  Future<void> _loadChartData() async {
    if (_selectedDevice == null) return;

    final db = await openDatabase('C:/MQTT_API_ISU_WEN/mqtt_data.db');
    final result = await db.query('data',
        where: 'mqtt_topic = ?',
        whereArgs: [_selectedDevice],
        orderBy: 'mqtt_received_timestamp ASC');

    Map<int, int> hourCounts = {for (int i = 0; i < 24; i++) i: 0};

    for (var row in result) {
      try {
        String valueStr = row['value'] as String;
        if (valueStr == '0') continue; // 跳過 value 為 0

        String timeOnly = row['time'] as String;
        String today = DateTime.now().toIso8601String().split('T')[0];
        String fullDateTime = '${today}T$timeOnly';

        DateTime time = DateTime.parse(fullDateTime);
        hourCounts[time.hour] = hourCounts[time.hour]! + 1;
      } catch (e) {
        print('解析時間失敗: ${row['time']}');
      }
    }

    List<FlSpot> spots = [];
    for (int hour = 0; hour < 24; hour++) {
      if (hourCounts[hour]! > 0) {
        spots.add(FlSpot(hour.toDouble(), hourCounts[hour]!.toDouble()));
      }
    }

    // 簡單的AI預測: 將過去3小時次數平均,平移3小時
    List<FlSpot> predictionSpots = [];
    for (int hour = 0; hour <= 20; hour++) {
      double avg = 0;
      int count = 0;
      for (int offset = 0; offset < 3; offset++) {
        var spot = spots.firstWhere((e) => e.x == (hour + offset).toDouble(),
            orElse: () => FlSpot(-1, 0));
        if (spot.x != -1) {
          avg += spot.y;
          count++;
        }
      }
      if (count > 0) {
        predictionSpots.add(FlSpot(hour + 3.0, avg / count));
      }
    }

    setState(() {
      _chartData = spots.isNotEmpty ? spots : [FlSpot(0, 0)];
      _aiPredictionData = predictionSpots;
    });
  }

  Widget _bottomTitleWidgets(double value, TitleMeta meta) {
    final style = TextStyle(color: Colors.black, fontSize: 10);
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text('${value.toInt()}h', style: style),
    );
  }

  Widget _leftTitleWidgets(double value, TitleMeta meta) {
    final style = TextStyle(color: Colors.black, fontSize: 10);
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text('${value.toInt()}', style: style),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('24小時嬰兒排泄次數圖表'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadChartData,
            tooltip: '重新整理資料',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<String>(
              value: _selectedDevice,
              items: _deviceList
                  .map((device) => DropdownMenuItem(
                        value: device,
                        child: Text(device),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDevice = value;
                  _loadChartData();
                });
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: 23,
                  minY: 0,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: _bottomTitleWidgets,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: _leftTitleWidgets,
                      ),
                    ),
                  ),
                  gridData: FlGridData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _chartData,
                      isCurved: true,
                      color: Colors.blueAccent,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withOpacity(0.3),
                      ),
                    ),
                    LineChartBarData(
                      spots: _aiPredictionData,
                      isCurved: true,
                      color: Colors.orangeAccent,
                      barWidth: 2,
                      dashArray: [5, 5],
                    )
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: ElevatedButton.icon(
              icon: Icon(Icons.arrow_back),
              label: Text('返回登入畫面'),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
