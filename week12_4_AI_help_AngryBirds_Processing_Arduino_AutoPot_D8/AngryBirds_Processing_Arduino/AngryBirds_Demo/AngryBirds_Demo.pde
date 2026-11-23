// Angry Birds 教學版 — Processing 4 (Java Mode)
// 不接 Arduino 也能玩：用滑鼠拖曳紅鳥並放開發射。
// 連上 MakerUNO 後，會評估 A0/A1 是否有接穩 10kΩ 旋鈕。
// 兩顆可信才自動用旋鈕，否則用滑鼠；無論哪種方式 D8 都會發聲。

import processing.serial.Serial;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;
import javax.sound.sampled.AudioSystem;
import javax.sound.sampled.AudioInputStream;
import javax.sound.sampled.Clip;
import java.io.File;

// Java 內建音訊：不用安裝 Processing Sound Library；WAV 放在 data/ 資料夾。
final int SFX_LAUNCH = 0, SFX_BLOCK = 1, SFX_PIG = 2, SFX_MISS = 3, SFX_RESET = 4;
final String[] SFX_FILES = {"launch.wav", "block.wav", "pig.wav", "miss.wav", "reset.wav"};
Clip[] soundClips = new Clip[SFX_FILES.length];
boolean soundEnabled = true;
boolean gameInitialized = false;

Serial arduino;
// 留空自動搜尋 Windows CH340 / CH341 USB Serial 裝置；也支援 COM 號變動。
// 若想鎖定特定 COM 埠，才填入例如 "COM4"。
final String MANUAL_PORT = "";
final int BAUD_RATE = 115200;
final int HANDSHAKE_TIMEOUT_MS = 3500;
String[] portCandidates = {};
int nextPortCandidate = 0;
int connectStartedAt = 0;
String connectedPort = "";
boolean arduinoReady = false;
// AUTO：依 Arduino 偵測結果決定；MOUSE/KNOB：手動覆寫。
final int CONTROL_AUTO = 0, CONTROL_MOUSE = 1, CONTROL_KNOB = 2;
int controlPreference = CONTROL_AUTO;
boolean potsDetected = false;
boolean useArduino = false; // 僅表示使用旋鈕控制；D8 音效與其無關
boolean fireRequested = false;

final int READY = 0, FLYING = 1, DONE = 2;
int state = READY;
final float gravity = 0.36;
final float slingX = 155, slingY = 345, groundY = 460;
float birdX, birdY, vx, vy;
float angleDeg = 45, launchSpeed = 15;
boolean dragging = false;
boolean pigAlive = true;
int score = 0;
String message = "拖曳紅鳥、放開發射！";

// 積木以矩形表示，讓學生可練習碰撞偵測
float[] bx = {665, 815, 685};
float[] by = {groundY-100, groundY-100, groundY-120};
float[] bw = {25, 25, 155};
float[] bh = {100, 100, 20};
boolean[] blockAlive = {true, true, true};
final float pigX = 752, pigY = groundY - 25, pigR = 25;

void setup() {
  size(960, 540);
  smooth(4);
  textFont(createFont("Microsoft JhengHei", 18));
  loadSoundEffects();
  resetGame();
  gameInitialized = true;
  scanAndConnect();  // 即使沒有 Arduino，也完全不影響滑鼠遊戲。
}

void draw() {
  checkConnectionTimeout();
  drawBackground();
  drawStructure();
  drawSlingBack();

  if (fireRequested) {
    fireRequested = false;
    if (state == DONE) resetGame();
    else if (state == READY && useArduino) launchFromArduino();
  }

  if (state == READY) {
    if (useArduino) {
      birdX = slingX;
      birdY = slingY;
      vx = cos(radians(angleDeg)) * launchSpeed;
      vy = -sin(radians(angleDeg)) * launchSpeed;
    } else if (!dragging) {
      birdX = slingX;
      birdY = slingY;
    }
    drawTrajectory();
  } else if (state == FLYING) {
    // 物理核心：位置 += 速度；垂直速度 += 重力
    birdX += vx;
    birdY += vy;
    vy += gravity;
    checkCollisions();
  }

  if (state != DONE || birdY < groundY-17) drawBird(birdX, birdY);
  drawSlingFront();
  drawHUD();
}

void drawBackground() {
  background(169, 222, 246);
  noStroke();
  fill(255, 255, 255, 205);
  ellipse(165, 90, 155, 55);
  ellipse(410, 145, 115, 42);
  ellipse(760, 88, 160, 50);
  fill(143, 207, 142);
  ellipse(300, 515, 570, 220);
  ellipse(760, 505, 600, 240);
  fill(103, 177, 96);
  rect(0, groundY, width, height-groundY);
  fill(85, 143, 73);
  rect(0, groundY, width, 7);
}

void drawSlingBack() {
  stroke(105, 61, 32);
  strokeWeight(17);
  line(slingX, groundY-5, slingX, slingY-10);
  line(slingX, slingY-10, slingX-22, slingY-44);
  line(slingX, slingY-10, slingX+22, slingY-44);
  if (state == READY) {
    stroke(67, 43, 30);
    strokeWeight(5);
    line(slingX-22, slingY-44, birdX, birdY);
  }
  noStroke();
}

void drawSlingFront() {
  if (state == READY) {
    stroke(88, 51, 32);
    strokeWeight(5);
    line(slingX+22, slingY-44, birdX, birdY);
    noStroke();
  }
}

void drawBird(float x, float y) {
  noStroke();
  fill(202, 47, 44);
  ellipse(x, y, 34, 34);
  fill(245);
  ellipse(x+7, y-5, 12, 12);
  fill(31);
  ellipse(x+9, y-5, 5, 5);
  fill(250, 183, 58);
  triangle(x+10, y+1, x+27, y+5, x+10, y+10);
  stroke(63, 30, 25);
  strokeWeight(3);
  line(x+3, y-13, x+17, y-16);
  noStroke();
}

void drawStructure() {
  for (int i=0; i<bx.length; i++) {
    if (!blockAlive[i]) continue;
    fill(189, 127, 66);
    stroke(118, 73, 37);
    strokeWeight(3);
    rect(bx[i], by[i], bw[i], bh[i], 3);
    line(bx[i]+4, by[i]+6, bx[i]+bw[i]-4, by[i]+bh[i]-6);
  }
  noStroke();
  if (pigAlive) {
    fill(117, 190, 76);
    ellipse(pigX, pigY, pigR*2, pigR*2);
    ellipse(pigX-15, pigY-19, 17, 20);
    ellipse(pigX+15, pigY-19, 17, 20);
    fill(77, 135, 47);
    ellipse(pigX, pigY+7, 25, 18);
    fill(35);
    ellipse(pigX-8, pigY-5, 5, 5);
    ellipse(pigX+8, pigY-5, 5, 5);
    ellipse(pigX-5, pigY+7, 3, 4);
    ellipse(pigX+5, pigY+7, 3, 4);
  }
}

void drawTrajectory() {
  float pvx = vx, pvy = vy;
  if (!useArduino) {
    pvx = constrain((slingX-birdX)*0.18, -22, 22);
    pvy = constrain((slingY-birdY)*0.18, -22, 22);
  }
  noStroke();
  fill(255, 255, 255, 180);
  for (int t=6; t<=72; t+=6) {
    float xx = slingX + pvx*t;
    float yy = slingY + pvy*t + 0.5*gravity*t*t;
    if (yy > groundY || xx > width) break;
    ellipse(xx, yy, 7, 7);
  }
}

void checkCollisions() {
  // 圓形對圓形：鳥與豬
  if (pigAlive && dist(birdX, birdY, pigX, pigY) < 17 + pigR) {
    pigAlive = false;
    score += 100;
    message = "成功擊中小豬！按 R 重玩";
    playSound(SFX_PIG);
    signalArduino('H');
    state = DONE;
    return;
  }
  // 圓形對矩形：使用「最近點」演算法
  for (int i=0; i<bx.length; i++) {
    if (!blockAlive[i]) continue;
    float nearX = constrain(birdX, bx[i], bx[i]+bw[i]);
    float nearY = constrain(birdY, by[i], by[i]+bh[i]);
    if (dist(birdX, birdY, nearX, nearY) < 17) {
      blockAlive[i] = false;
      score += 20;
      vx *= 0.7;
      vy = -abs(vy)*0.55 - 1.5;
      message = "碰到積木！繼續觀察飛行軌跡";
      playSound(SFX_BLOCK);
      signalArduino('B');
      break;
    }
  }
  if (birdY >= groundY-17 || birdX > width+20 || birdX < -20) {
    birdY = min(birdY, groundY-17);
    state = DONE;
    if (pigAlive) {
      message = "這次沒打中小豬，按 R 重玩";
      playSound(SFX_MISS);
      signalArduino('M');
    }
  }
}

void drawHUD() {
  fill(32, 52, 55);
  textSize(25);
  text("Angry Birds：Processing × Arduino", 24, 38);
  textSize(17);
  text("分數：" + score, 26, 73);
  text("控制：" + (useArduino ? "A0/A1 旋鈕" : "滑鼠") +
       "   MakerUNO：" + (arduinoReady ? connectedPort + " (D8 音效)" : "未連線"), 26, 99);
  text("T：自動   M：滑鼠   A：強制旋鈕   C：搜尋 COM   R：重玩   S：電腦音效", 26, 125);
  text("S：音效" + (soundEnabled ? "開" : "關"), 785, 73);
  if (arduinoReady) {
    text("A0/A1：" + (potsDetected ? "疑似已接線" : "未確認接線") +
         "   模式：" + (controlPreference == CONTROL_AUTO ? "自動" : "手動"), 26, 151);
  }
  if (useArduino) {
    text("角度：" + nf(angleDeg, 0, 0) + "°   力道：" + nf(launchSpeed, 0, 1), 26, 151);
  }
  fill(24, 57, 43);
  text(message, 26, 510);
}

void launchFromArduino() {
  if (state != READY) return;
  birdX = slingX;
  birdY = slingY;
  vx = cos(radians(angleDeg)) * launchSpeed;
  vy = -sin(radians(angleDeg)) * launchSpeed;
  state = FLYING;
  message = "發射中：觀察重力造成的拋物線！";
  playSound(SFX_LAUNCH);
  signalArduino('L');
}

void mousePressed() {
  if (!useArduino && state == READY && dist(mouseX, mouseY, birdX, birdY) < 43) dragging = true;
}

void mouseDragged() {
  if (!dragging || useArduino) return;
  float dx = mouseX-slingX, dy = mouseY-slingY;
  float d = max(1, sqrt(dx*dx + dy*dy));
  float ratio = min(1, 110/d);
  birdX = slingX + dx*ratio;
  birdY = slingY + dy*ratio;
}

void mouseReleased() {
  if (!dragging || useArduino) return;
  dragging = false;
  vx = constrain((slingX-birdX)*0.18, -22, 22);
  vy = constrain((slingY-birdY)*0.18, -22, 22);
  state = FLYING;
  message = "發射中：觀察重力造成的拋物線！";
  playSound(SFX_LAUNCH);
  signalArduino('L');
}

void keyPressed() {
  if (key == 'r' || key == 'R') resetGame();
  if (key == 's' || key == 'S') {
    soundEnabled = !soundEnabled;
    if (!soundEnabled) stopSoundEffects();
    println("音效：" + (soundEnabled ? "開" : "關"));
  }
  if (key == 'c' || key == 'C') scanAndConnect();
  if (key == 't' || key == 'T') {
    controlPreference = CONTROL_AUTO;
    applyControlSelection();
    message = "自動判斷 A0/A1（保守判定，不確定時使用滑鼠）";
  }
  if (key == 'm' || key == 'M') {
    controlPreference = CONTROL_MOUSE;
    useArduino = false;
    resetGame();
    message = arduinoReady ? "滑鼠控制；MakerUNO D8 仍播放遊戲音效" : "滑鼠控制（未接 MakerUNO）";
  }
  if (key == 'a' || key == 'A') {
    if (arduinoReady && arduino != null) {
      controlPreference = CONTROL_KNOB;
      useArduino = true;
      resetGame();
      message = "手動強制 A0/A1 控制，T 恢復自動、M 返回滑鼠";
    } else message = "尚未連接 MakerUNO；使用滑鼠，按 C 重搜";
  }
  if (key == ' ' && useArduino && state == READY) launchFromArduino();
}

void resetGame() {
  state = READY;
  birdX = slingX;
  birdY = slingY;
  vx = 0;
  vy = 0;
  dragging = false;
  fireRequested = false;
  pigAlive = true;
  score = 0;
  for (int i=0; i<blockAlive.length; i++) blockAlive[i] = true;
  message = "拖曳紅鳥、放開發射！";
  if (gameInitialized) {
    playSound(SFX_RESET);
    signalArduino('R');
  }
}

// 優先使用 Windows 裝置管理員的友善名稱（例如 USB-SERIAL CH340 (COM4)）。
// Processing Serial.list() 大多只提供 COM4，不包含裝置描述，因此用
// Windows PowerShell 查詢 PnP 名稱；查詢失敗仍能靠逐埠握手正常工作。
String[] preferredUsbPorts() {
  String[] found = {};
  if (!System.getProperty("os.name", "").toLowerCase().contains("win")) return found;
  Process proc = null;
  try {
    String script = "Get-CimInstance Win32_PnPEntity | Where-Object { $_.Name -match 'CH340|CH341|USB[- ]?SERIAL|USB Serial Port' } | Select-Object -ExpandProperty Name";
    proc = new ProcessBuilder("powershell.exe", "-NoProfile", "-NonInteractive", "-Command", script)
      .redirectErrorStream(true).start();
    if (!proc.waitFor(2500, TimeUnit.MILLISECONDS)) {
      proc.destroyForcibly();
      println("Windows 裝置名稱查詢逾時，改用 COM 掃描。");
      return found;
    }
    BufferedReader reader = new BufferedReader(new InputStreamReader(proc.getInputStream()));
    String line;
    while ((line = reader.readLine()) != null) {
      // 從「USB-SERIAL CH340 (COM4)」取得 COM4，不依賴固定 Port Index。
      java.util.regex.Matcher m = java.util.regex.Pattern.compile("\\((COM[0-9]+)\\)", java.util.regex.Pattern.CASE_INSENSITIVE).matcher(line);
      if (m.find()) {
        String port = m.group(1).toUpperCase();
        if (!containsPort(found, port)) {
          found = append(found, port);
          println("找到 USB Serial 裝置：" + line.trim());
        }
      }
    }
  } catch (Exception ex) {
    println("無法取得 Windows 裝置名稱，改用 COM 掃描：" + ex.getMessage());
  } finally {
    if (proc != null) proc.destroy();
  }
  return found;
}

boolean containsPort(String[] ports, String port) {
  for (String p : ports) if (p.equalsIgnoreCase(port)) return true;
  return false;
}

void addCandidateIfAvailable(String wanted, String[] available) {
  for (String actual : available) {
    if (actual.equalsIgnoreCase(wanted) && !containsPort(portCandidates, actual)) {
      portCandidates = append(portCandidates, actual);
      return;
    }
  }
}

// 搜尋流程：手動設定 > CH340/CH341/USB Serial 名稱 > 其餘 COM 埠。
// 自動模式不探測傳統 COM1；真正確認仍需收到 AB_READY 握手。
void scanAndConnect() {
  closeArduino();
  useArduino = false;
  potsDetected = false;
  String[] available = Serial.list();
  println("目前可用序列埠：", available);
  portCandidates = new String[0];
  if (trim(MANUAL_PORT).length() > 0) {
    addCandidateIfAvailable(trim(MANUAL_PORT), available);
  } else {
    String[] preferred = preferredUsbPorts();
    for (String name : preferred) addCandidateIfAvailable(name, available);
    // 若驅動名稱查不到，仍能依握手識別 COM3、COM4、COM5...等。
    for (String name : available) {
      if (!name.equalsIgnoreCase("COM1") && name.toUpperCase().matches("COM[0-9]+")) {
        addCandidateIfAvailable(name, available);
      }
    }
  }
  println("Arduino 候選埠：", portCandidates);
  nextPortCandidate = 0;
  if (portCandidates.length == 0) {
    println("沒有找到候選 COM 埠，繼續使用滑鼠。按 C 可重新搜尋。");
    message = "沒有 Arduino：滑鼠操作正常，按 C 重新搜尋";
    return;
  }
  tryNextPort();
}

void tryNextPort() {
  closeArduino();
  while (nextPortCandidate < portCandidates.length) {
    String name = portCandidates[nextPortCandidate++];
    try {
      arduino = new Serial(this, name, BAUD_RATE);
      arduino.bufferUntil('\n');
      connectedPort = name;
      connectStartedAt = millis();
      println("嘗試 " + name + "，等待 Arduino 回覆 AB_READY...");
      // 保持滑鼠模式直到收到有效握手。
      return;
    } catch (Exception ex) {
      println("無法開啟 " + name + "：" + ex.getMessage());
      closeArduino();
    }
  }
  message = "找不到可用的 Arduino，改用滑鼠；按 C 可重試";
}

void checkConnectionTimeout() {
  if (arduino != null && !arduinoReady &&
      millis() - connectStartedAt >= HANDSHAKE_TIMEOUT_MS) {
    println(connectedPort + " 未收到 AB_READY，試下一個 COM 埠。");
    tryNextPort();
  }
}

void closeArduino() {
  if (arduino != null) {
    try { arduino.stop(); }
    catch (Exception ex) { println("關閉序列埠：" + ex.getMessage()); }
  }
  arduino = null;
  arduinoReady = false;
  potsDetected = false;
  useArduino = false;
  connectedPort = "";
}

// Arduino 傳來：AB_READY、C,45,15.2 或 F
void serialEvent(Serial port) {
  if (port != arduino) return;
  String s;
  try { s = port.readStringUntil('\n'); }
  catch (Exception ex) { return; }
  if (s == null) return;
  s = trim(s);
  if (s.equals("AB_READY")) {
    if (!arduinoReady) {
      arduinoReady = true;
      potsDetected = false; // 等待 Arduino 的 P,1 / P,0 判定
      applyControlSelection();
      resetGame();
      message = "MakerUNO " + connectedPort + " 已連線，D8 可發聲；正在判斷 A0/A1...";
      println(message);
    }
    return;
  }
  if (!arduinoReady) return;
  if (s.startsWith("P,")) {
    potsDetected = s.equals("P,1");
    applyControlSelection();
    return;
  }
  if (s.startsWith("D,")) {
    println("A0/A1 診斷：" + s);
    return;
  }
  if (s.equals("F")) {
    if (useArduino) fireRequested = true; // 滑鼠模式忽略 D2 發射訊號
  } else if (s.startsWith("C,")) {
    String[] parts = split(s, ',');
    if (parts.length == 3) {
      try {
        angleDeg = constrain(float(parts[1]), 15, 75);
        launchSpeed = constrain(float(parts[2]), 8, 21);
      } catch (Exception ex) {
        println("略過無效封包：" + s);
      }
    }
  }
}

void applyControlSelection() {
  boolean next = arduinoReady &&
    (controlPreference == CONTROL_KNOB ||
     (controlPreference == CONTROL_AUTO && potsDetected));
  if (next == useArduino) return;
  useArduino = next;
  dragging = false;
  // 飛行途中不重設，等下一輪才使用新控制方式。
  if (state == READY) {
    birdX = slingX; birdY = slingY; vx = 0; vy = 0;
  }
  message = next ? "A0/A1 判定有效：使用旋鈕及 D2 發射" :
    "A0/A1 未確認：滑鼠控制，MakerUNO D8 繼續播放音效";
}

void signalArduino(char code) {
  // 控制方式與聲音完全解耦：滑鼠模式也會傳音效事件到 MakerUNO D8。
  if (arduino != null && arduinoReady) {
    try { arduino.write(code + "\n"); }
    catch (Exception ex) {
      println("寫入 Arduino 失敗，切回滑鼠：" + ex.getMessage());
      closeArduino();
      useArduino = false;
      message = "MakerUNO 已斷線，滑鼠仍可操作；按 C 重新搜尋";
    }
  }
}

// 不使用 Sound Library，直接以 javax.sound.sampled 播放 data/ 內的 PCM WAV。
// 個別音效檔案如果不存在或電腦無音效裝置，遊戲依然能執行。
void loadSoundEffects() {
  for (int i = 0; i < SFX_FILES.length; i++) {
    try {
      File file = new File(dataPath(SFX_FILES[i]));
      if (!file.isFile()) {
        println("略過找不到的音效：" + file.getAbsolutePath());
        continue;
      }
      AudioInputStream stream = AudioSystem.getAudioInputStream(file);
      Clip clip = AudioSystem.getClip();
      try { clip.open(stream); }
      finally { stream.close(); }
      soundClips[i] = clip;
      println("音效載入成功：" + SFX_FILES[i]);
    } catch (Exception ex) {
      println("無法載入 " + SFX_FILES[i] + "，遊戲仍可使用：" + ex.getMessage());
    }
  }
}

void playSound(int which) {
  if (!soundEnabled || which < 0 || which >= soundClips.length) return;
  Clip clip = soundClips[which];
  if (clip == null) return;
  try {
    if (clip.isRunning()) clip.stop();
    clip.setFramePosition(0);
    clip.start();
  } catch (Exception ex) {
    println("播放音效失敗，略過：" + ex.getMessage());
  }
}

void stopSoundEffects() {
  for (Clip clip : soundClips) {
    if (clip != null && clip.isRunning()) clip.stop();
  }
}

void dispose() {
  closeArduino();
  for (Clip clip : soundClips) {
    if (clip != null) {
      try { clip.stop(); clip.close(); }
      catch (Exception ex) { println("關閉音效：" + ex.getMessage()); }
    }
  }
}
