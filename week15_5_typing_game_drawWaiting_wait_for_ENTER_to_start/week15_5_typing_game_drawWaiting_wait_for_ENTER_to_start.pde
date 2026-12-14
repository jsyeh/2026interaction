// week15_5_typing_game_drawWaiting_wait_for_ENTER_to_start
// 修改自 week15_4_typing_game_typing_fruitC_string_alphabet_charAt_text
// 有開始的畫面, 等到使用者準備好, 再開始
// 要有亂數挑字母、顯示字母、打字、爆破 模仿 keyboard ninja 鍵盤忍者
void setup() {
  size(600, 500);
  restartFruit();
}
float fruitX = 100, fruitY = 400, vx = 6, vy = -25;
void draw() {
  if (state==0) drawWaiting(); // 等待準備好再開始
  if (state==1) drawGame(); // 開始玩遊戲
}
int state = 0; // 0: 等待開始, 1: 玩遊戲
void drawWaiting() {
  background(#FFFFF2); // 黃背景
  fill(#1477FC); // 藍色字
  textSize(30);
  text("Please change BoPoMoFo to English", 50, 200); 
  text("Then ENTER the game", 50, 300);
  if (keyPressed && (key==ENTER || key==RETURN)) state = 1;
}
void drawGame() {
  background(0);
  fill(#FC1414);
  fruitX += vx; // 位置, 受速度影響
  fruitY += vy;
  vy += 0.98; // 速度, 會受到「加速度」gravity重力加速度
  ellipse(fruitX, fruitY, 60, 60); // 會飛的水果
  fill(255,255,0); // 黃色的字母
  textSize(60); // 字的大小
  text(fruitC, fruitX, fruitY);
  if (fruitY > 500+30) restartFruit(); // 水果掉出去, 就重生
}
char fruitC; // 要顯示的字母
void restartFruit() { // 重生我們的水果
  String alphabet = "abcdefghijklmnopqrstuvwxyz;";
  fruitC = alphabet.charAt(int(random(alphabet.length())));
  fruitX = random(100, 500); // 亂數決定位置
  fruitY = 500+30; // 地平面以下往上
  vx = random(3, 6); // 決定 x 方向的速度
  if (fruitX > 300) vx = -vx; // 如果偏右, 改向左飛
  vy = random(-24, -30); // y方向的速度, 也用亂數
} 
