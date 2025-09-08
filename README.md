# MQTT API Web Server with ESP32

## 專案介紹
此專案以 **ESP32** 為核心，利用 **MQTT 協定**進行感測資料傳輸，並建立 API Server 供應前端或 Web 即時監控。  
此架構可應用於 **智慧尿布監控系統** 或其他醫療照護 IoT 應用。

## 技術堆疊
- 硬體：ESP32
- 通訊：MQTT
- 後端：Dart API Server
- 前端：Flutter
- 資料格式：JSON
- 儲存：SQLite

## 功能
- ESP32 收集濕度/環境資料並上傳 MQTT
- API Server 轉換訊息並提供 JSON
- Flutter App 即時顯示資料與提醒通知
- 支援本地端與遠端監控

## 系統架構
ESP32 → MQTT Broker → API Server → Flutter App

## 成果展示
- [系統架構圖]
- [Demo 影片連結]

## 開發心得
透過此專案，學會整合 **硬體、通訊、後端與前端**，建立完整 IoT 解決方案。




# school_web_mqtt_api_sever_isu

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
