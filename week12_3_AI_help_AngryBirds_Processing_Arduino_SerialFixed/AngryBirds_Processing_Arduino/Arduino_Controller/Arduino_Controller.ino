// Arduino UNO / MakerUNO — Angry Birds 控制器
// A0: 10k 可變電阻（角度），A1: 10k 可變電阻（力道）
// D2: 按鈕，另一端接 GND（INPUT_PULLUP）
// D8: MakerUNO 板載蜂鳴器（若型號不支援可外接被動蜂鳴器）
// UART 115200：每 60ms 傳 C,angle,speed；按下時傳 F

const byte ANGLE_PIN = A0;
const byte POWER_PIN = A1;
const byte BUTTON_PIN = 2;
const byte BUZZER_PIN = 8;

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
    tone(BUZZER_PIN, 700, 100);  // 發射提示音
  }
  lastButton = button;

  // Processing 送回 H=擊中、M=未擊中
  if (Serial.available()) {
    char c = Serial.read();
    if (c == 'H') {
      tone(BUZZER_PIN, 1047, 250);
    } else if (c == 'M') {
      tone(BUZZER_PIN, 220, 250);
    }
  }
}
