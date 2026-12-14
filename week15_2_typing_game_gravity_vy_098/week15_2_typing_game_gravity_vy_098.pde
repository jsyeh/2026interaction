// week15_2_typing_game_gravity_vy_098
// 修改自 week15_1_typing_game_draw_fruit_vx_vy
// 要有重力加速度, f=ma 跟 加速度加到「速度」裡 模仿 keyboard ninja 鍵盤忍者
void setup() {
  size(600, 500);
}
float fruitX = 100, fruitY = 400, vx = 6, vy = -25;
void draw() {
  background(0);
  fill(#FC1414);
  fruitX += vx; // 位置, 受速度影響
  fruitY += vy;
  vy += 0.98; // 速度, 會受到「加速度」gravity重力加速度
  ellipse(fruitX, fruitY, 60, 60); // 會飛的水果
}
