// week16_6_cave_game_modify_pikmin_drawLeaf_better
// 修改自 week16_5_cave_game_solve_drawRocks_y_problem
// 看結果, 腳很不自然, 需要修改
// Q: 其實根本就不需要腳，就有在動的效果，但是葉子會晃動。
// 可是目前畫出來非常的不真實, 可以修改嗎?
// AI: 我看了您提供的影片，確實可以把腳的動畫拿掉。
// 原本的遊戲透過背景與前景的不斷移動，就已經有很自然的前進效果。
// 仔細觀察影片中的皮克敏，我發現有幾個地方值得修改：
// - 葉片：不是水平的橢圓形，而是細長、有弧度、兩端尖尖的葉子，向後飄動。
// - 頭上的莖：比較細長，而且向後彎曲，會連同葉子一起晃動。
// - 身體：頭比較大、身體比較小，並帶有一些圓潤的立體感。
// - 眼睛：朝向右方，帶有白色眼球和黑色瞳孔。
// - 動畫：不必畫腳，身體稍微上下浮動，再搭配葉片晃動，就可以營造移動感。
// - 角色差異：紅色皮克敏有尖鼻子，黃色有大耳朵，紫色的身體比較胖。

void setup() {
  size(600, 400);
  noStroke();
}

void draw() {
  drawBackground();
  drawPikmin();
  drawForeground();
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
    vertex(x+w, height);  // 新增：往下延伸
    vertex(x-w, height);  // 新增：往下延伸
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

// x, y：角色的位置；c：顏色；s：大小
void pikmin(float x, float y, color c, float s) {
  float t = frameCount*0.13 + x*0.09;
  float bob = sin(t*1.6)*1.2;
  boolean purple = c == #B744CF;
  float bodyW = purple ? 19 : 12;
  float headW = purple ? 23 : 20;
  color light = lerpColor(c, color(255), 0.36);
  color dark = lerpColor(c, #18375A, 0.35);

  pushStyle();
  noStroke();
  // 地面上的淡淡影子，不跟著身體上下晃動
  fill(0, 30, 65, 55);
  ellipse(x, 308, 17*s, 3*s);

  pushMatrix();
  translate(x, y+bob);
  scale(s);

  // 先畫葉子與莖，再畫頭部，遮住莖的根部
  drawLeaf(t, c);

  // 黃色皮克敏的耳朵（側面看見後方的大耳朵）
  if (c == #F9D63D) {
    fill(dark);
    triangle(-7, -17, -18, -24, -10, -8);
    fill(light);
    triangle(-7, -16, -16, -22, -9, -10);
  }

  // 水滴狀的身體，比頭部稍小
  fill(dark);
  beginShape();
  vertex(-4, -5);
  bezierVertex(-bodyW*0.7, 0, -bodyW*0.55, 10, -1, 12);
  bezierVertex(bodyW*0.65, 12, bodyW*0.65, 1, 4, -5);
  endShape(CLOSE);
  fill(c);
  ellipse(-1, 3, bodyW*0.87, 16);
  fill(light);
  ellipse(-3, 1, bodyW*0.40, 9);

  // 紅色皮克敏的尖鼻子
  if (c == #F43A36) {
    fill(c);
    triangle(5, -17, 17, -13, 5, -9);
  }

  // 圓潤的頭部：暗色外輪廓、主色、柔和亮面
  fill(dark);
  ellipse(0, -12, headW, 22);
  fill(c);
  ellipse(-1, -13, headW-2, 20);
  fill(light);
  ellipse(-4, -17, headW*0.55, 9);

  // 側面的一隻眼睛，瞳孔朝右
  fill(#FFF9E7);
  ellipse(6, -12, 7.5, 10);
  fill(#19334C);
  ellipse(8, -12, 3.5, 6);
  fill(255);
  ellipse(8, -14, 1.5, 1.5);

  // 藍色皮克敏的小嘴
  if (c == #496DDC) {
    fill(#B8A7EE);
    ellipse(7, -5, 4, 2);
  }
  popMatrix();
  popStyle();
}

// 莖像柔軟的彈簧，末端的位置隨時間改變
void drawLeaf(float t, color c) {
  pushStyle();
  float dx = sin(t)*4;
  float dy = cos(t)*2.5;
  float tipX = -23+dx;
  float tipY = -38+dy;
  noFill();
  stroke(lerpColor(c, #C0DC68, 0.35));
  strokeWeight(1.7);
  // 從頭頂 (0,-22) 連接到葉片根部 (tipX,tipY)
  bezier(0, -22, -4, -31, tipX+8, tipY+1, tipX, tipY);

  pushMatrix();
  translate(tipX, tipY);
  rotate(sin(t-0.5)*0.24 + 0.13);
  noStroke();
  // 葉尖向左，兩條貝茲曲線形成細長的葉片
  fill(#86B548);
  beginShape();
  vertex(0, 0);
  bezierVertex(-8, -8, -22, -8, -35, -2);
  bezierVertex(-22, -1, -10, 3, 0, 0);
  endShape(CLOSE);
  // 葉片上半部的亮面
  fill(#BDDB69);
  beginShape();
  vertex(0, 0);
  bezierVertex(-8, -8, -22, -8, -35, -2);
  bezierVertex(-21, -5, -8, -3, 0, 0);
  endShape(CLOSE);
  // 葉脈
  noFill();
  stroke(#A4CB5A);
  strokeWeight(0.7);
  bezier(0, 0, -10, -3, -24, -4, -34, -2);
  popMatrix();
  popStyle();
}
