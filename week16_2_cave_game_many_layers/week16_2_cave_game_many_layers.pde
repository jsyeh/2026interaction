// week16_2_cave_game_many_layers
// 修改自 week16_1_cave_game_ellipse_rect_shift_frameCount
// 模仿皮克敏, 地下洞窟的移動, 有多層的前景會往後移
void setup() {
  size(600, 400);
}
void draw() {
  background(#0646C4);
  fill(#675AFF); // 比較遠的背景,先畫
  float shift2 = frameCount%350 / 5.0; // 往左移較慢
  for (int i=0; i<10; i++) {
    rect(i*70-shift2, 150, 40, 150);
  }
  fill(#FF0818); ellipse(250, 250, 18, 38);
  fill(#FFDD2E); ellipse(220, 250, 18, 38);
  fill(#0017FF); ellipse(190, 250, 18, 38);
  fill(#D502E5); ellipse(160, 250, 23, 43);
  // 下面是比較近的前景, 在後面畫
  fill(#231C74);
  int shift = frameCount%70; // 往左移的位移量
  for (int i=0; i<10; i++) {
    rect(i*70-shift, 250, 50, 150);
  }
}
