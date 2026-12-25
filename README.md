# wechat-voice-note

把 AI 的声音做成一条微信语音条（Windows）。

思路：用 VB-CABLE 虚拟声卡把「播放」接到「录音」上。微信按住说话时录到的，就是播放出来的 TTS 声音。

## 需要

- Windows
- VB-CABLE 虚拟声卡（https://vb-audio.com/Cable/）
- 微信 PC 版
- Python 3，`pip install av numpy`
- PowerShell

## 用法

1. 装好 VB-CABLE。声音设置里，默认播放设备选 CABLE Input，默认录音设备选 CABLE Output。
2. 打开微信，进要发的那个聊天窗口，窗口放在前台。
3. 设两个环境变量：

   ```
   set MINIMAX_API_KEY=你的key
   set MINIMAX_VOICE_ID=你自己的音色ID
   ```

4. 跑：

   ```
   powershell -ExecutionPolicy Bypass -File .\say.ps1 "要说的话"
   ```

   它会：TTS 生成 mp3 → 转成 wav → 模拟按住右 Alt → SoundPlayer 播 wav → 松开。微信把这段声音录成语音条发出去。

## 踩过的坑

1. 用 WPF 的 MediaPlayer 播 mp3，发出去的语音条全是哑的。必须转 wav 用 SoundPlayer 放。
2. 右 Alt 必须带 KEYEVENTF_EXTENDEDKEY（按下 flags=1，松开 flags=3），不带微信不认。左 Alt 也不行。
3. 点或按住输入框下面的麦克风图标，也不行。
4. 时序：按下右 Alt → 等 800ms → 播 → 播完等 700ms → 松开。
5. 微信窗口必须在前台，说话期间不要动鼠标键盘。
6. 发之前看一眼窗口标题，发错聊天就惨了。
7. 想拿窗口的物理像素坐标，先 SetProcessDPIAware()。
8. 默认播放改成 CABLE Input 以后，网易云之类的声音会听不到。用完记得改回扬声器。

## 文件

- `say.ps1` — 生成 + 发送
- `to_wav.py` — mp3 转 wav（PyAV）
