# ANN + MQTT API Server for Smart Diaper System (Beta)

## 一句話介紹  
整合 ANN（人工神經網路）預測模型與 IoT 通訊的智慧尿布系統後端，透過 MQTT 收集數據並提供 API 服務。

## 專案背景  
本專案為智慧尿布監控系統的 Beta 版本，具備資料收集、預測與 API 調用功能，可廣泛應用於健康照護與智慧居家監控領域。

## 技術堆疊  
- **硬體設備**：ESP32 IoT 裝置  
- **通訊協定**：MQTT  
- **後端服務**：Python Flask + Paho-MQTT  
- **ANN 模型**：機器學習模組，用於尿布濕度預測  
- **前端支援**：API 提供 JSON 格式資料，可供 Web / App 串接  
- **輔助平台**：支援跨平台使用，包括 Web / Android / iOS

## 核心功能  
1. 收集 ESP32 送出的尿布濕度資訊，透過 MQTT 接收並處理  
2. ANN 模型進行數據預測（例如：尿布濕度超標預警）  
3. 提供 RESTful API 回傳即時與預測結果  
4. 可跨裝置串接（Web App、Flutter App、其他 UI）

## 系統架構（簡要）  

ESP32 → MQTT Broker → Flask API Server (含 ANN 模型) → API 回傳 JSON → 前端顯示 / 控制


## 使用說明  
1. 啟動 MQTT Broker（如 Mosquitto）  
2. 部署 Flask API Server （含 ANN 模型檔）並設定正確的 MQTT 連線資訊  
3. 前端（Web / App）透過 HTTP 請求調用 API，取得即時數據與預測結果  

## 成果展示  
- 放置系統架構圖或流程圖  
- Demo 操作影片（視覺化即時監控介面）  
- 測試資料範例與 API 輸出格式  

## 開發心得  
- 此專案讓我統整 IoT 系統開發流程，從硬體串接、資料傳輸、機器學習模型、到後端 API 整合完整體系。  
- 學習了如何結合 MQTT 與 Flask，並整合 ANN 模型提高系統智慧度。  
- Beta 階段重點是功能整合與可用性，未來版本可考慮增加資料儲存 (如 Database)、前端可視化、模型優化等功能。
