// Angry Birds 教學版 — Processing 4 (Java Mode)
// 不接 Arduino 也能玩：用滑鼠拖曳紅鳥並放開發射。
// 接 Arduino：A0 控制角度、A1 控制力道、D2 按鈕發射、D8 蜂鳴器。
// 按 R 重玩；按 M 切換滑鼠 / Arduino（有連接時）。

import processing.serial.*;

Serial arduino;
final int PORT_INDEX = 0;  // 若接錯序列埠，從主控台 Serial.list() 查詢後修改
boolean useArduino = false;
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
  resetGame();
  println("可用序列埠：", Serial.list());
  // 若沒有 Arduino，會自動使用滑鼠模式。
  try {
    if (Serial.list().length > PORT_INDEX) {
      arduino = new Serial(this, Serial.list()[PORT_INDEX], 115200);
      arduino.bufferUntil('\n');
      useArduino = true;
      message = "Arduino 已連線：旋鈕瞄準、按鈕發射";
    }
  } catch (Exception ex) {
    println("序列埠無法開啟，改用滑鼠：" + ex.getMessage());
    arduino = null;
  }
}

void draw() {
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
      break;
    }
  }
  if (birdY >= groundY-17 || birdX > width+20 || birdX < -20) {
    birdY = min(birdY, groundY-17);
    state = DONE;
    if (pigAlive) {
      message = "這次沒打中小豬，按 R 重玩";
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
  text("模式：" + (useArduino ? "Arduino" : "滑鼠") + "   R：重玩   M：切換模式", 26, 99);
  if (useArduino) {
    text("角度：" + nf(angleDeg, 0, 0) + "°   力道：" + nf(launchSpeed, 0, 1), 26, 125);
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
}

void keyPressed() {
  if (key == 'r' || key == 'R') resetGame();
  if (key == 'm' || key == 'M') {
    if (arduino != null) {
      useArduino = !useArduino;
      resetGame();
      message = useArduino ? "Arduino 模式" : "滑鼠模式";
    } else message = "尚未接上 Arduino，目前只能使用滑鼠";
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
}

// Arduino 傳來：C,45,15.2 或 F
void serialEvent(Serial port) {
  String s = port.readStringUntil('\n');
  if (s == null) return;
  s = trim(s);
  if (s.equals("F")) {
    fireRequested = true;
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

void signalArduino(char code) {
  if (arduino != null && useArduino) arduino.write(code + "\n");
}
