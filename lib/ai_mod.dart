import 'dart:ffi';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// FFI 標註: 對應 C 函式
typedef PredictFunc = Double Function(Double, Double, Double);
typedef PredictFuncDart = double Function(double, double, double);

class ToiletPredictor {
  late DynamicLibrary dylib;
  late PredictFuncDart predictFunc;

  ToiletPredictor() {
    // Windows -> dll,Android -> .so
    dylib =
        DynamicLibrary.open('libbaby_toilet_predictor.so'); // Windows 改 .dll

    predictFunc = dylib
        .lookup<NativeFunction<PredictFunc>>('predict_next_toilet_time')
        .asFunction();
  }

  double predict(
      double lastInterval, double lastFeedTime, double activityStatus) {
    return predictFunc(lastInterval, lastFeedTime, activityStatus);
  }
}

class ToiletPredictorPage extends StatefulWidget {
  @override
  _ToiletPredictorPageState createState() => _ToiletPredictorPageState();
}

class _ToiletPredictorPageState extends State<ToiletPredictorPage> {
  final ToiletPredictor predictor = ToiletPredictor();
  double? predictedTime;

  Future<Map<String, dynamic>?> _getLatestData() async {
    final db = await openDatabase('C:/MQTT_API_ISU_WEN/mqtt_data.db');
    final result = await db.query('data',
        orderBy: 'mqtt_received_timestamp DESC', limit: 1);

    if (result.isNotEmpty) {
      return result.first;
    } else {
      return null;
    }
  }

  Future<void> _runPrediction() async {
    final data = await _getLatestData();
    if (data == null) {
      print("No data available");
      return;
    }

    // 這裡請將資料轉成排泄相關特徵 (示範用固定值)
    double lastInterval = 2.0; // 例如: 上次排泄距今2小時
    double lastFeedTime = 1.5; // 例如: 最近一次喝奶1.5小時前
    double activityStatus = 1.0; // 活動狀態 (休息0 / 活動1)

    double result =
        predictor.predict(lastInterval, lastFeedTime, activityStatus);
    setState(() {
      predictedTime = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('嬰兒排泄時間預測'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _runPrediction,
          )
        ],
      ),
      body: Center(
        child: predictedTime != null
            ? Text('預測下次排泄時間剩餘:${predictedTime!.toStringAsFixed(2)} 小時',
                style: TextStyle(fontSize: 20))
            : Text('請點擊上方刷新按鈕進行預測', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
