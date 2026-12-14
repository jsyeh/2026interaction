// week15_7_typing_game_blood_bar_correct_countDown_green
// 修改自 week15_6_typing_game_correct_green_bad_red
// 打錯字,會扣血、血條會變短、答對會加分, 模仿 keyboard ninja 鍵盤忍者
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
int blood = 10; // 10滴血
int countDown = 0;
void drawGame() {
  if (countDown > 0) {
    countDown--;
    background(#23FC14); // 淡綠色, 代表答對
  }else background(0); // 正常就秀黑色
  rect(0, 0, 60*blood, 50); // 我們的血條 blood bar
  fill(#FC1414);
  fruitX += vx; // 位置, 受速度影響
  fruitY += vy;
  vy += 0.98; // 速度, 會受到「加速度」gravity重力加速度
  ellipse(fruitX, fruitY, 60, 60); // 會飛的水果
  fill(255,255,0); // 黃色的字母
  textSize(60); // 字的大小
  text(fruitC, fruitX, fruitY);
  if (fruitY > 500+30) { // 沒有即時打下來
    blood--;
    background(255, 0, 0); // 紅色扣血
    restartFruit(); // 水果掉出去, 就重生
  }
  if (keyPressed && key==fruitC) { // 即時打下來, 很好!
    countDown = 60; // 綠色背景增加1秒
    if (blood<10) blood++; // 血要增加
    background(0, 255, 0); // 綠色加分
    restartFruit();
  }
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
