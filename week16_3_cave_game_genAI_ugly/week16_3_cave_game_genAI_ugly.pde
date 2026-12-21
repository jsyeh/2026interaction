// week16_3_cave_game_genAI_ugly
// 我想模仿皮克敏, 地下洞窟的移動, 有多層的前景會往後移
// 我利用 Processing 先寫出了背景層、皮克敏、前景層
// 程式如下, 請幫我看看, 如何修改前景層, 不要太單調。
// 最好加上函式包起來, 讓 void draw() 不要太多行。
// 給長方形, 得到長方形 or 變形一下

// 模仿自 week16_3_cave_game_many_layers_noise
// 模仿皮克敏地下洞窟的多層視差移動
void setup() {
  size(600, 400);
  noStroke();
}

void draw() {
  background(#0646C4);
  drawBackground();
  drawPikmin();
  drawForeground();
}

// 遠方背景
void drawBackground() {
  fill(#675AFF);
  float shift2 = frameCount % 350 / 5.0;
  for (int i=0; i<10; i++) {
    rect(i*70-shift2, 150, 40, 150);
  }

  // 中間距離的岩石
  drawRocks(0.5, 85, 210, 280, #4442A4, 100);
}

// 畫出皮克敏
void drawPikmin() {
  fill(#FF0818); ellipse(250, 250, 18, 38);
  fill(#FFDD2E); ellipse(220, 250, 18, 38);
  fill(#0017FF); ellipse(190, 250, 18, 38);
  fill(#D502E5); ellipse(160, 250, 23, 43);
}

// 比較近的前景
void drawForeground() {
  drawRocks(1.0, 90, 240, 310, #231C74, 200);
  drawRocks(2.0, 70, 330, 380, #14113F, 300);
}

// 畫出不規則的岩石圖層
void drawRocks(float speed, int spacing,
               int minY, int maxY, color c, int seed) {
  float shift = frameCount * speed;
  int start = floor(shift / spacing);

  fill(c);

  for (int i=start-1; i<start+width/spacing+3; i++) {
    float x = i * spacing - shift;

    // 利用 noise() 改變岩石的高度及寬度
    float y = map(noise(i*0.7+seed), 0, 1, minY, maxY);
    float w = map(noise(i*0.9+seed+50), 0, 1,
                  spacing*0.4, spacing*0.95);

    // 利用多邊形畫出不規則的岩石
    beginShape();
    vertex(x, height);
    vertex(x, y+45);
    vertex(x+w*0.2, y+15);
    vertex(x+w*0.5, y);
    vertex(x+w*0.8, y+20);
    vertex(x+w, y+45);
    vertex(x+w, height);
    endShape(CLOSE);
  }
}
