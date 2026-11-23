# Angry Birds：Processing × Arduino（Windows USB Serial 自動辨識版）

## 檔案
- `AngryBirds_Demo/AngryBirds_Demo.pde`：Processing 4 Java Mode。
- `Arduino_Controller/Arduino_Controller.ino`：Arduino UNO / MakerUNO 控制器。

## 修正重點
1. **不依賴 Port Index 或固定 COM3、COM4**：Windows 安裝 CH341SER 驅動後，裝置管理員可能顯示 `USB-SERIAL CH340 (COM4)`、`USB Serial Port (COM5)` 等名稱。本程式優先以 PowerShell 讀取 Windows PnP 裝置名稱，解析括號內的 COM 編號。
2. **實際握手才能確認 Arduino**：即使名稱符合 USB Serial，也必須收到本專案 Arduino 傳出的 `AB_READY` 才會切換 Arduino 模式，避免誤連其他 USB Serial 裝置。
3. **查不到裝置名稱也能自動搜尋**：Processing `Serial.list()` 一般只回傳 COM 埠名稱，不提供 Windows 裝置管理員的友善名稱。若 PowerShell 無法查詢，就逐一嘗試目前可用的 COM 埠（預設跳過傳統 COM1），依握手識別，不限 COM3/COM4。
4. **無 Arduino 也能玩**：沒有插板、COM 被占用或握手失敗時，遊戲維持滑鼠模式；按 **C** 重新搜尋。
5. 若要固定某個 COM 埠，可在 `.pde` 設定 `MANUAL_PORT = "COM5"`，預設留空即自動搜尋。

## 操作
1. 不接 Arduino 也可直接執行 Processing；用滑鼠抓住紅鳥，往左下拉開再放開。
2. 使用 Arduino 前，先用 Arduino IDE 上傳**這份修正版** `Arduino_Controller.ino`。Arduino IDE 的 Serial Monitor 和 Serial Plotter 需關閉，否則可能占用 COM 埠。
3. 插上 Arduino，按 Processing 畫面內的 **C** 重新搜尋；看到 `Arduino 已確認：COMx` 後，可使用 A0（角度）、A1（力道）、D2（發射）控制。
4. 按 **M** 在 Arduino/滑鼠模式間切換（需曾成功握手）；按 **R** 重玩；Arduino 模式亦可用空白鍵發射。

## Arduino 接線
- 10kΩ 可變電阻 A0：兩端接 5V/GND，中間接 A0（角度 15–75°）。
- 10kΩ 可變電阻 A1：兩端接 5V/GND，中間接 A1（速度 8–21）。
- 按鈕 D2 ↔ GND（使用 INPUT_PULLUP）。
- 蜂鳴器 D8（MakerUNO 板載或外接適用的被動蜂鳴器）。
- USB 傳輸速率 115200 baud。

## 教學順序
1. Processing 繪製鳥、豬、彈弓與積木。
2. 滑鼠事件與拉伸力道。
3. 拋物線：`x += vx`、`y += vy`、`vy += gravity`。
4. 圓形–圓形、圓形–矩形碰撞與計分。
5. Arduino 讀 A0/A1/D2，使用 Serial 傳 `C,angle,speed`、`F`，並接收 `H`/`M` 音效事件。
6. COM 埠搜尋、握手驗證、無硬體的降級使用（Graceful Degradation）。

## 常見問題
- **無 Arduino**：直接玩滑鼠；不需手動更改連線設定。
- **上傳完 Arduino 程式仍無連線**：關閉 Serial Monitor，按 C 重搜，查看 Processing Console 的候選埠與錯誤訊息。
- **Arduino 出現在 COM5/COM6**：不需修改程式；按 C 重新搜尋。只有想固定某埠時才需設定 `MANUAL_PORT`。
- **另一個 USB Serial 裝置也被偵測到**：只在收到 `AB_READY` 才切成 Arduino 模式。
- **查不到 USB Serial 友善名稱**：程式會退回逐一掃描 COM2 以上可用埠；Windows PowerShell / WMI 若被學校管理政策停用也可使用。
- **已有舊版 Arduino 程式**：必須重新上傳新版 `.ino`，新版才會定期發出 `AB_READY`。

本範例使用簡化遊戲物理（非 Box2D 剛體引擎），非常適合課堂演示。
