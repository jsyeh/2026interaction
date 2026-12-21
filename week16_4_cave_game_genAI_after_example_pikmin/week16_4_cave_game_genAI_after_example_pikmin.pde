// week16_4_cave_game_genAI_after_example_pikmin
// 給一個美術設計的範例圖, 請它嘗試學習、模仿前端美術設計
// ChatGPT: 長方形改成「不規則的岩壁剪影」，再加入藍色漸層、發光水晶、植物及鐘乳石

// 下面是生成的程式
// week16_3_cave_game_blue_cave
// 模仿皮克敏地下洞窟：藍色光影、多層視差、水晶與植物
void setup() {
  size(600, 400);
  noStroke();
}

void draw() {
  drawBackground();
  drawPikmin();
  drawForeground();
  // 由上而下的藍色漸層
  /*for (int y=0; y<height; y++) {
    color c = lerpColor(#07345E, #168ED5, y/float(height));
    stroke(c);
    line(0, y, width, y);
  }
  noStroke();*/
  /*
  // 洞窟中央的柔和藍光
  for (int r=440; r>0; r-=20) {
    fill(62, 190, 255, 70);
    ellipse(320, 245, r*1.5, r*0.75);
  }*/

}

void drawBackground() {
  // 由上而下的藍色漸層
  for (int y=0; y<height; y++) {
    color c = lerpColor(#07345E, #168ED5, y/float(height));
    stroke(c);
    line(0, y, width, y);
  }
  noStroke();

  // 洞窟中央的柔和藍光
  for (int r=440; r>0; r-=20) {
    fill(62, 190, 255, 7);
    ellipse(320, 245, r*1.5, r*0.75);
  }

  drawPillars();
  drawRocks(0.35, 305, 85, 100, #176FA2, 10);
  drawCeiling(0.45, 365, 125, 95, #10527E, 20);

  // 地面與遠處的小水晶
  fill(#137DB5);
  rect(0, 305, width, 95);
  drawDecorations(0.5, 308, 170, 0.35, 30);
}

void drawForeground() {
  // 前景：鐘乳石、發光水晶、植物、岩石
  drawCeiling(1.0, 384, 145, 115, #093B60, 40);
  drawDecorations(1.0, 367, 155, 0.90, 50);
  drawRocks(1.0, 370, 125, 115, #10516C, 60);
  drawRocks(1.8, 397, 45, 75, #07334F, 70);
}

// 不規則的遠方岩柱：上下相連，形成洞窟的開口
void drawPillars() {
  float shift = frameCount*0.2;
  int start = floor(shift/200);
  fill(#125B91);
  for (int i=start-1; i<start+width/200+3; i++) {
    float x = i*200-shift;
    float w = map(noise(i*0.8+90), 0, 1, 45, 110);
    beginShape();
    vertex(x-w, 0);
    bezierVertex(x+w*0.1, 80, x-w*0.8, 190, x-w, 310);
    vertex(x+w, 310);
    bezierVertex(x+w*0.1, 220, x+w*0.8, 100, x+w, 0);
    endShape(CLOSE);
  }
}

// 連續地形 + 高低不一的岩石
// speed: 速度, baseY: 基準地面, tall: 最大岩石高度
void drawRocks(float speed, float baseY, float tall,
               int spacing, color c, int seed) {
  float shift = frameCount*speed;
  int start = floor(shift/spacing);
  fill(c);

  // 連續起伏的地面：在世界座標中取樣 noise()
  beginShape();
  vertex(-20, height);
  for (int x=-20; x<=width+20; x+=10) {
    float y = baseY - 30*noise((x+shift)*0.012+seed);
    vertex(x, y);
  }
  vertex(width+20, height);
  endShape(CLOSE);

  // 岩石的高度、寬度、位置都固定在世界座標
  for (int i=start-1; i<start+width/spacing+3; i++) {
    float x = i*spacing-shift;
    x += spacing*0.3*noise(i*0.7+seed+5);
    float h = tall*map(noise(i*0.9+seed+10), 0, 1, 0.25, 1);
    float w = spacing*map(noise(i*0.6+seed+20), 0, 1, 0.18, 0.65);
    float y = baseY-10;
    beginShape();
    vertex(x-w, y);
    bezierVertex(x-w*0.30, y-5, x-w*0.27, y-h, x, y-h);
    bezierVertex(x+w*0.17, y-h, x+w*0.25, y-10, x+w, y);
    endShape(CLOSE);
  }
}

// 將地面上下顛倒，變成洞窟上方的岩石
void drawCeiling(float speed, float baseY, float tall,
                 int spacing, color c, int seed) {
  pushMatrix();
  translate(0, height);
  scale(1, -1);
  drawRocks(speed, baseY, tall, spacing, c, seed);
  popMatrix();
}

// 水晶與植物跟著各自的岩石圖層移動
void drawDecorations(float speed, float y, int spacing,
                     float s, int seed) {
  float shift = frameCount*speed;
  int start = floor(shift/spacing);
  for (int i=start-1; i<start+width/spacing+3; i++) {
    float x = i*spacing-shift;
    float k = s*map(noise(i*0.8+seed), 0, 1, 0.7, 1.3);
    // 不是每個位置都畫相同的裝飾
    if (noise(i*0.9+seed+10)>0.48) drawCrystal(x, y, k);
    else drawPlant(x, y, k);
  }
}

void drawCrystal(float x, float y, float s) {
  pushMatrix();
  translate(x, y);
  scale(s);
  noStroke();
  // 半透明光暈
  for (int r=150; r>0; r-=15) {
    fill(50, 220, 255, 8);
    ellipse(0, -35, r, r);
  }
  shard(-20, -5, 58, 14);
  shard(8, 0, 90, 21);
  shard(29, -3, 43, 12);
  popMatrix();
}

void shard(float x, float y, float h, float w) {
  fill(#259BBE);
  quad(x-w, y-h*0.55, x, y-h, x+w, y-h*0.55, x, y);
  fill(#9BEFFF);
  triangle(x-w, y-h*0.55, x, y-h, x, y-h*0.37);
  fill(#43CFE7);
  triangle(x, y-h*0.37, x+w, y-h*0.55, x, y);
}

void drawPlant(float x, float y, float s) {
  pushMatrix();
  translate(x, y);
  scale(s);
  fill(#125B6C);
  beginShape();
  vertex(0, 0);
  bezierVertex(-10, -25, -36, -55, -43, -75);
  bezierVertex(-10, -64, 1, -25, 0, 0);
  endShape(CLOSE);
  beginShape();
  vertex(0, 0);
  bezierVertex(4, -42, 30, -62, 45, -83);
  bezierVertex(14, -70, -3, -36, 0, 0);
  endShape(CLOSE);
  noFill();
  stroke(#237E88);
  strokeWeight(2);
  bezier(0, 0, -17, -55, 29, -65, 23, -39);
  noStroke();
  popMatrix();
}

void drawPikmin() {
  pikmin(250, 294, #FF0818, 1.0);
  pikmin(220, 294, #FFDD2E, 1.0);
  pikmin(190, 294, #395DFF, 1.0);
  pikmin(160, 294, #D502E5, 1.2);
}

void pikmin(float x, float y, color c, float s) {
  float t = frameCount*0.2+x*0.12;
  pushMatrix();
  translate(x, y+sin(t*2)*2);
  scale(s);
  stroke(c);
  strokeWeight(3);
  // 左右腳交替擺動
  line(-3, 7, -3+sin(t)*6, 19);
  line(3, 7, 3-sin(t)*6, 19);
  // 頭上的莖
  noFill();
  bezier(0, -14, -3, -25, -7, -33, -15, -35);
  noStroke();
  fill(#78B94C);
  ellipse(-19, -35, 20, 5);
  fill(c);
  ellipse(0, 0, 16, 27);
  ellipse(0, -11, 19, 19);
  fill(255);
  ellipse(6, -13, 6, 9);
  fill(30);
  ellipse(8, -13, 3, 5);
  popMatrix();
}
