# Angry Birds：Processing × Arduino（期中作品示範）

## 專案結構
- `AngryBirds_Demo/AngryBirds_Demo.pde`：Processing 4、Java Mode。
- `Arduino_Controller/Arduino_Controller.ino`：Arduino UNO / MakerUNO 控制器。

## 第一關：不接 Arduino 先玩
1. 在 Processing 4 設為 **Java Mode**，開啟 `AngryBirds_Demo.pde`。
2. 按執行。用滑鼠點紅鳥、向左下拖曳、放開。
3. `R` 重玩；觀察白色預測軌跡、重力、撞擊積木與小豬。

**提示：** 若電腦插著 Arduino 或其他序列裝置，Processing 可能自動選取序列埠而切成 Arduino 模式。可按 `M` 切回滑鼠；也可暫時把 Processing 的 `PORT_INDEX` 設為 999。

## 第二關：接上 Arduino
接線：
- 10kΩ 可變電阻①：兩側 → 5V、GND；中間 → A0（角度 15°–75°）
- 10kΩ 可變電阻②：兩側 → 5V、GND；中間 → A1（速度 8–21）
- 按鈕：D2 ↔ GND（程式啟用 `INPUT_PULLUP`）
- 蜂鳴器：MakerUNO 的 D8 板載 buzzer；其他板子可外接被動蜂鳴器，+ 接 D8、− 接 GND

步驟：
1. 在 Arduino IDE 開啟 `Arduino_Controller.ino`，選正確開發板、序列埠，上傳。
2. **關閉 Arduino IDE 的 Serial Monitor / Serial Plotter**，避免佔用連接埠。
3. 在 Processing IDE 執行，查看主控台 `可用序列埠：` 的列表。若選錯，把 `PORT_INDEX` 調成對應索引（從 0 開始）。
4. 轉動 A0/A1 旋鈕，看畫面中的白色預測軌跡與數字變化。按 D2 發射。
5. 按 `R` 重玩，或在結束後再按 D2 重置；若要再發射則按第二次。

## 課程分解（可當逐週/逐堂版本）
1. **畫面繪製**：`background()`、`ellipse()`、`rect()`，先畫出鳥、豬、彈弓。
2. **滑鼠互動**：`mousePressed` / `mouseDragged` / `mouseReleased`，計算彈簧拖曳長度。
3. **基礎運動學**：`x += vx`、`y += vy`、`vy += gravity`；Processing y 軸向下為正。
4. **碰撞偵測**：圓–圓距離 `dist()`，圓–矩形最近點 `constrain()`。
5. **Arduino 整合**：`analogRead()`、`INPUT_PULLUP`、序列通訊 `Serial`、蜂鳴器 `tone()`。
6. **學生延伸**：多隻鳥、多個關卡、不同重力、計分、音效節奏、障礙物物理。

## 關鍵物理式
以每一影格為一單位（簡化示範）：
- `x = x + vx`
- `y = y + vy`
- `vy = vy + gravity`
- 預測座標：`x(t)=x0+vx*t`, `y(t)=y0+vy*t+0.5*g*t*t`
- Arduino 控制：`vx = speed*cos(angle)`、`vy = -speed*sin(angle)`

## 常見排錯
- `Serial port ... already in use`：關閉 Arduino Serial Monitor，確認其他程式沒占用。
- 找不到序列埠：請先確認驅動、傳輸線及 `PORT_INDEX`。
- 不想接 Arduino：可單獨玩滑鼠模式，或按 `M` 切換。
- 蜂鳴器沒有聲音：有些 MakerUNO 相容板使用不同接線/蜂鳴器類型，請核對電路板規格。
- 執行 `size()` 出錯：請確認是 Processing 的 Java Mode，而非 Arduino IDE / Python Mode。

> 本教學版採自繪簡化圖形與基本碰撞，**不是**完整的剛體物理引擎。若想做積木倒塌、滾動、接觸力等，可下一步研究 Box2D for Processing。
