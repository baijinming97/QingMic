# 轻麦 QingMic

把安卓手机当作 Windows 的蓝牙麦克风。按住说话，松手结束。手机上还能点「粘贴」和「回车」。

**[电脑下载 EXE](https://github.com/baijinming97/QingMic/releases/latest/download/QingMic.exe)　·　[手机下载 APK](https://github.com/baijinming97/QingMic/releases/latest/download/QingMic.apk)　·　[整包和校验值](https://github.com/baijinming97/QingMic/releases/latest)**

> **用手机时可以退出 [MoteDeck](https://github.com/HZDavy/MoteDeck)。** 手机直接连电脑上的轻麦接收端。原来配好的 VB-CABLE 和输入法可以沿用。想用遥控器时再开 MoteDeck。

## 第一次连接

1. **打开两端**　在 Windows 10/11 运行 `QingMic.exe`，在安卓 8.0 及以上手机安装 `QingMic.apk`。两端都要支持经典蓝牙。
2. **系统配对**　在电脑「蓝牙设置」里添加手机，双方确认配对。已经配对过就跳过。
3. **连接轻麦**　手机打开轻麦，点「选择电脑」，按提示允许附近设备和麦克风权限。选中电脑名，输入电脑轻麦窗口里的 **6 位码**。手机显示「蓝牙已连接」就好了。

## 按你的用途设置

听写或收音需要电脑安装 [VB-CABLE](https://vb-audio.com/Cable/)。轻麦自动把声音送到 `CABLE Input`，**在输入法或会议软件里选麦克风 `CABLE Output`**。

| 想做什么 | 电脑上怎么设置 |
| --- | --- |
| 微信输入法听写 | 保持勾选「同步按住微信语音快捷键」。微信输入法的按住说话快捷键设为左 Ctrl + 左 Alt + 左 Shift。 |
| 其他听写或会议软件收音 | 取消「同步按住微信语音快捷键」，在目标软件里开启听写或麦克风。 |
| 用手机粘贴或回车 | 勾选「允许粘贴和回车」。只用这两个键可以跳过 VB-CABLE。 |

**试一次听写**　在电脑记事本里点一下，按住手机圆键，看到波形后说话，松手看文字。单次最多 5 分钟，剩 30 秒时短振并倒计时。如果文字只进了电脑剪贴板，点「粘贴」发送 Ctrl + V。确认内容后再点「回车」发送 Enter，聊天窗口可能会直接发送消息。

**下次怎么连？** 电脑端点 × 会留在托盘。手机锁屏或切到后台会断开。电脑显示「等待手机连接」时，把手机轻麦切回前台，没自动连上就点「选择电脑」。

<details>
<summary>查看手机和电脑界面</summary>

<p>
  <img src="docs/android.png" alt="手机上方显示蓝牙已连接，中间按住说话，底部是粘贴和回车" height="405">
  <img src="docs/windows.png" alt="轻麦接收端显示首次连接码、微信语音快捷键和允许粘贴和回车选项" height="405">
</p>

图中的电脑名和连接码仅作演示，请使用自己电脑上显示的数字。

</details>

[详细说明与常见问题](使用说明.txt) · [开发与测试](docs/development.md) · [反馈问题](https://github.com/baijinming97/QingMic/issues) · [GPL-3.0-only](LICENSE)
