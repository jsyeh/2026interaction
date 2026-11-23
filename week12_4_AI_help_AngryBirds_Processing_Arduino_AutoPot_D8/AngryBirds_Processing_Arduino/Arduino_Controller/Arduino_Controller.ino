// Arduino UNO / MakerUNO — Angry Birds 控制器
// A0: 10k 可變電阻（角度），A1: 10k 可變電阻（力道）
// D2: 按鈕，另一端接 GND（INPUT_PULLUP）
// D8: MakerUNO 板載蜂鳴器（若型號不支援可外接被動蜂鳴器）
// UART 115200：每 60ms 傳 C,angle,speed；按下時傳 F
// Processing 無論用滑鼠或旋鈕，都會回傳 L/B/H/M/R 給 D8 發聲。

const byte ANGLE_PIN = A0;
const byte POWER_PIN = A1;
const byte BUTTON_PIN = 2;
const byte BUZZER_PIN = 8;

// 偵測是「推測」，不是硬體上的確定接線偵測。
// 有效判斷：連續讀值低雜訊 + 啟用內部上拉後，不會被拉到接近 1023。
// 若旋鈕恰好旋到 5V 端，會保守判成未接；可用 Processing 的 A 強制旋鈕模式。
const byte SAMPLE_COUNT = 24;
const int MAX_NOISE_SPAN = 60;
const int PULLUP_CONNECTED_LIMIT = 1005;
int angleHistory[SAMPLE_COUNT], powerHistory[SAMPLE_COUNT];
byte sampleIndex = 0, samplesFilled = 0;
bool potDetected = false;
byte goodWindows = 0, badWindows = 0;

bool lastButton = HIGH;
unsigned long lastSend = 0;
unsigned long lastReady = 0;

void setup() {
  Serial.begin(115200);
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  pinMode(BUZZER_PIN, OUTPUT);
  Serial.println("AB_READY"); // Processing 以此確認連上正確的控制器
}

void loop() {
  // 每秒重送握手，避免 Processing 開啟序列埠時錯過開機訊息。
  if (millis() - lastReady >= 1000) {
    lastReady = millis();
    Serial.println("AB_READY");
  }
  if (millis() - lastSend >= 60) {
    lastSend = millis();
    int a = analogRead(ANGLE_PIN);
    int p = analogRead(POWER_PIN);
    angleHistory[sampleIndex] = a;
    powerHistory[sampleIndex] = p;
    sampleIndex = (sampleIndex + 1) % SAMPLE_COUNT;
    if (samplesFilled < SAMPLE_COUNT) samplesFilled++;
    // 每收滿 24 組樣本評估一次，避免單一雜訊造成模式反覆切換。
    if (samplesFilled == SAMPLE_COUNT && sampleIndex == 0) {
      int minA = 1023, maxA = 0, minP = 1023, maxP = 0;
      for (byte i = 0; i < SAMPLE_COUNT; i++) {
        minA = min(minA, angleHistory[i]); maxA = max(maxA, angleHistory[i]);
        minP = min(minP, powerHistory[i]); maxP = max(maxP, powerHistory[i]);
      }
      int pullA = readWithPullup(ANGLE_PIN);
      int pullP = readWithPullup(POWER_PIN);
      bool plausible = maxA-minA <= MAX_NOISE_SPAN && maxP-minP <= MAX_NOISE_SPAN
        && pullA < PULLUP_CONNECTED_LIMIT && pullP < PULLUP_CONNECTED_LIMIT;
      if (plausible) {
        goodWindows = min(3, (int)goodWindows + 1); badWindows = 0;
      } else {
        badWindows = min(3, (int)badWindows + 1); goodWindows = 0;
      }
      if (!potDetected && goodWindows >= 2) potDetected = true;
      if (potDetected && badWindows >= 2) potDetected = false;
      Serial.print("P,"); Serial.println(potDetected ? 1 : 0);
      // 可在 Arduino IDE Serial Monitor 觀察；請勿與 Processing 同時開同一 COM。
      Serial.print("D,"); Serial.print(maxA-minA); Serial.print(',');
      Serial.print(maxP-minP); Serial.print(',');
      Serial.print(pullA); Serial.print(','); Serial.println(pullP);
    }
    int angle = map(a, 0, 1023, 15, 75);
    float speed = 8.0 + p * (13.0 / 1023.0);
    Serial.print("C,");
    Serial.print(angle);
    Serial.print(',');
    Serial.println(speed, 1);
  }

  bool button = digitalRead(BUTTON_PIN);
  if (lastButton == HIGH && button == LOW) {
    Serial.println("F");
    // 發射音由 Processing 在真正發射時傳回 L，避免重複發聲。
  }
  lastButton = button;

  // L 發射；B 碰積木；H 打中小豬；M 落空；R 重玩。
  // 無論 Processing 現在是滑鼠模式或旋鈕模式，都可以播放 D8 音效。
  while (Serial.available()) {
    char c = Serial.read();
    switch (c) {
      case 'L': tone(BUZZER_PIN, 750, 120); break;
      case 'B': tone(BUZZER_PIN, 420, 110); break;
      case 'H': tone(BUZZER_PIN, 1047, 280); break;
      case 'M': tone(BUZZER_PIN, 220, 280); break;
      case 'R': tone(BUZZER_PIN, 880, 85); break;
      default: break; // 略過換行字元與未知指令
    }
  }
}

// Arduino AVR 的 INPUT_PULLUP 可暫時將 ADC 腳位透過約 20–50kΩ 拉向 5V。
// 有接 10kΩ 電位器的 wiper 通常會被外部低阻抗拉住；懸空腳位則趨近 1023。
// 高端接近 5V 時無法可靠區分，故這只是保守的偵測啟發式。
int readWithPullup(byte pin) {
  pinMode(pin, INPUT_PULLUP);
  delay(2);
  analogRead(pin);
  int result = analogRead(pin);
  pinMode(pin, INPUT);
  analogRead(pin); // 消除 ADC 多工器切換的殘留影響
  return result;
}
