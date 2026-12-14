// week15_8_typing_game_drawEnding_blood_combo
// 修改自week15_7_typing_game_blood_bar_correct_countDown_green 
// 血條扣完:失敗, combo連續5次:成功 模仿 keyboard ninja 鍵盤忍者
void setup() {
  size(600, 500);
  restartFruit();
}
float fruitX = 100, fruitY = 400, vx = 6, vy = -25;
void draw() {
  if (state==0) drawWaiting(); // 等待準備好再開始
  if (state==1) drawGame(); // 開始玩遊戲
  if (state==2) drawEnding(); // 結束畫面
}
int state = 0; // 0: 等待開始, 1: 玩遊戲, 2: 結束
void drawEnding() { // 結束的畫面, 分兩種: 失敗、成功
  if (blood <= 0) { // 失敗的結束
    background(0); // 黑背景
    fill(255, 0, 0); // 紅色的字
    textAlign(CENTER,CENTER); // 對齊中間
    text("You Lose!", 300, 250);
  }
  if (combo >=5) { // 成功的結束
    background(0, 255, 0); // 綠背景
    fill(255, 255, 0); // 黃色的字
    textAlign(CENTER,CENTER); // 對齊中間
    text("You Win!", 300, 250);
  }
}
void drawWaiting() {
  background(#FFFFF2); // 黃背景
  fill(#1477FC); // 藍色字
  textSize(30);
  text("Please change BoPoMoFo to English", 50, 200); 
  text("Then ENTER the game", 50, 300);
  if (keyPressed && (key==ENTER || key==RETURN)) state = 1;
}
int blood = 10, combo = 0; // 10滴血
int countDown = 0;
void drawGame() {
  if (blood <= 0) state = 2; // 失敗的結束
  if (combo >=5) state = 2; // 成功的結束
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
  text("COMBO: "+combo, 200, 150);
  if (fruitY > 500+30) { // 沒有即時打下來
    combo = 0;
    blood--;
    background(255, 0, 0); // 紅色扣血
    restartFruit(); // 水果掉出去, 就重生
  }
  if (keyPressed && key==fruitC) { // 即時打下來, 很好!
    combo++;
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
