# Angry Birds：Processing × MakerUNO（A0/A1 自動判斷 + D8 音效版）

## 本版最重要的修正

**自動控制**：Arduino 每 60ms 讀 A0/A1，收集 24 組數值後，檢查波動幅度，並暫時啟用內部上拉電阻檢查腳位是否被外部電位器拉住。兩組連續檢查都符合才判定兩顆旋鈕已接好；否則使用滑鼠。無論使用何種控制方式，Arduino D8 仍會依 Processing 事件發聲。

**重要限制**：未接線的 ADC 不保證會浮動；接線的可變電阻也不保證數值恆定。因此軟體檢查只能做到「保守推測」，無法百分之百辨識有無接線。尤其當旋鈕轉到接近 5V（ADC=1023）時，可能判成未連接。這時可按 `A` 強制旋鈕模式，按 `T` 恢復自動。若需要百分之百確定，必須增加實體連接偵測接點或開關。

## 程式檔案
- `AngryBirds_Demo/AngryBirds_Demo.pde`：Processing 4 Java Mode。
- `AngryBirds_Demo/data/*.wav`：5 個原創 PCM WAV 音效，電腦喇叭播放。
- `Arduino_Controller/Arduino_Controller.ino`：MakerUNO 程式。**必須重新上傳本版**，才能使用 D8 的完整五種音效。

## 三種使用情況
| 配備 | 控制方式 | 音效 |
|---|---|---|
| 沒有 MakerUNO | 滑鼠 | 電腦 WAV |
| MakerUNO 已連線，A0/A1 未接 | **滑鼠（預設）** | 電腦 WAV + MakerUNO D8 |
| MakerUNO 已連線，A0/A1 接妥 | 偵測可信時自動旋鈕；否則滑鼠 | 電腦 WAV + MakerUNO D8 |

## 鍵盤與滑鼠
- **T**：恢復自動判斷 A0/A1。
- **M**：強制使用滑鼠；**不會斷開 MakerUNO**，D8 仍可發聲。
- **A**：強制使用 A0/A1 旋鈕（適用於旋鈕在 5V 邊界而被保守誤判的情況）。
- **C**：重新搜尋 COM 埠，優先尋找 Windows CH340/CH341/USB Serial 名稱，並以 `AB_READY` 驗證。
- **R**：重新開始遊戲。
- **S**：開關**電腦 WAV** 音效；不影響 MakerUNO D8 音效。
- **空白鍵**：旋鈕模式下可代替 D2 按鈕發射。
- **滑鼠**：滑鼠模式拖曳紅鳥並放開發射。

## 兩套聲音
- **Processing 電腦喇叭**：在 `data/` 播放 `launch.wav`、`block.wav`、`pig.wav`、`miss.wav`、`reset.wav`，不需安裝 Processing Sound Library。
- **MakerUNO D8 板載蜂鳴器**：透過 USB Serial 接收以下事件播放 `tone()`：

| Serial 事件 | 遊戲事件 | WAV | D8 音調 |
|---|---|---|---|
| `L` | 發射 | launch.wav | 750 Hz |
| `B` | 撞積木 | block.wav | 420 Hz |
| `H` | 打中小豬 | pig.wav | 1047 Hz |
| `M` | 落空 | miss.wav | 220 Hz |
| `R` | 重玩 | reset.wav | 880 Hz |

**注意：** `M` 鍵是 Processing 切換滑鼠控制；Serial 事件 `M` 是「落空」，兩者是不同層級的操作。

## MakerUNO 接線
- 僅要用 D8 音效：**只需 USB 接線與板載 D8 蜂鳴器**，A0/A1/D2 都不必接。
- 要用旋鈕：10kΩ 可變電阻各自兩端接 5V/GND，中間分別接 A0（角度）、A1（力道）。D2 按鈕另一端接 GND（INPUT_PULLUP）。
- Serial 速率 **115200 baud**。Arduino IDE Serial Monitor/Plotter 必須關閉，避免占用 COM Port。

## 使用步驟
1. 解壓縮 ZIP，保留 `AngryBirds_Demo/data/` 資料夾。
2. Arduino IDE 開啟 `Arduino_Controller.ino` 並上傳至 MakerUNO。
3. Processing 4 Java Mode 開啟 `AngryBirds_Demo.pde` 執行。
4. 程式預設用滑鼠。MakerUNO 識別成功後，畫面顯示 `MakerUNO: COMx (D8 音效)`；拖曳紅鳥發射時，電腦 WAV 與 D8 都會發聲。
5. 約 3 秒後依檢測結果自動決定旋鈕或滑鼠；按 T 重新啟用自動，M 強制滑鼠，A 強制旋鈕。若啟動後才插上 MakerUNO，按 C 重新搜尋。

## 設計限制
- 程式採用簡化碰撞物理；非完整剛體引擎。
- A0/A1 的連線狀態是以噪聲加上拉試驗的**啟發式推測**，無法保證 100% 正確。Arduino 會傳 `P,0`（未確認）或 `P,1`（疑似已接），並傳 `D,noiseA,noiseB,pullA,pullB` 供 Processing console 診斷。
- D8 使用 `tone()` 播放單音提示聲，**不是**直接播放 WAV；WAV 只在電腦播放。
- 已檢查程式修改、音效檔與 ZIP 完整性；尚未在實體 MakerUNO + Processing 4 進行端到端測試。
