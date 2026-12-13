# 轻麦 QingMic

用安卓手机给 Windows 听写。按住圆键说话，松手结束。手机通过经典蓝牙把声音传给电脑，电脑上的输入法负责转成文字。也可以用手机底部的两个大键，在电脑上粘贴和按回车。

**[安卓 APK](https://github.com/baijinming97/QingMic/releases/latest/download/QingMic.apk) · [Windows 接收端](https://github.com/baijinming97/QingMic/releases/latest/download/QingMic.exe) · [完整下载和校验值](https://github.com/baijinming97/QingMic/releases/latest) · [使用说明](使用说明.txt)**

<p>
  <img src="docs/android.png" alt="轻麦手机端，中间为按住说话，底部为粘贴和回车" height="460">
  <img src="docs/windows.png" alt="Windows 接收端以及独立的语音、粘贴和回车选项" height="460">
</p>

图中的电脑名和连接码为演示数据。首次连接请用自己电脑上显示的数字。

这个项目源于一次遥控器没带在身边的经历。感谢 [MoteDeck](https://github.com/HZDavy/MoteDeck) 带来的灵感。轻麦是独立的社区项目，无需安装或修改 MoteDeck。原来已配置好的 VB-CABLE 和输入法可以继续用。建议一次只用一个设备收音。

## 快速使用

1. 准备支持经典蓝牙的安卓 8.0 或更新机型和 Windows 10/11 电脑。下载同一版本的两端程序，在电脑运行 `QingMic.exe`，在手机安装 `QingMic.apk`。Windows 程序未做代码签名。升级时先从托盘退出旧接收端，再替换文件。
2. 先在系统蓝牙里配对。手机打开轻麦，允许附近设备和麦克风权限，点「选择电脑」。首次连接时输入电脑接收端显示的 6 位码，之后打开轻麦会尝试重连。
3. **需要听写时**，电脑另装 [VB-CABLE](https://vb-audio.com/Cable/)。微信输入法选择 `CABLE Output`，将按住说话的快捷键设为左 Ctrl + 左 Alt + 左 Shift。其他软件可取消「同步按住微信语音快捷键」，直接使用 `CABLE Output`。按住手机圆键，看到波形后说话，松手查看文字。
4. **需要按键时**，勾选接收端的「允许粘贴和回车」，再点一下电脑上的目标输入框。首次安装默认关闭，接收端会记住这个选项。只用这两个键无需虚拟声卡。

| 手机操作 | 电脑上的效果 |
| --- | --- |
| 左下角「粘贴」 | 按一次 Ctrl + V，使用电脑剪贴板。轻麦不读取或同步剪贴板，也不会追加回车。 |
| 右下角「回车」 | 按一次 Enter。当前应用决定是发消息、执行命令、确认还是换行。 |

如果文字已进入输入框，确认后只需点「回车」。如果听写结果只到了电脑剪贴板，先点「粘贴」，确认内容再点「回车」。收音时两键暂时禁用。电脑正在按住修饰键、接收端自身位于前台或目标程序以更高权限运行时，快捷键可能无法执行。看到「已发送」表示系统已接收按键，具体效果请看电脑。遇到超时先检查结果，避免重复操作。

电脑端点 ×、按 Alt+F4 或最小化，蓝牙连接会留在托盘继续工作。单击托盘图标或再打开一次接收端可恢复窗口。需要停止时，在托盘菜单选择「断开并退出」，或在窗口内点「退出接收」。

## 连接和音频

正常版本的 Android 清单只声明蓝牙和麦克风权限，不使用网络。先通过系统配对，应用只列出已绑定且支持经典蓝牙的设备。Windows 监听自定义服务，要求链路认证和加密。首次使用还需输入 6 位连接码。Windows 在当前用户的 LocalAppData/QingMic 下保存最近授权设备地址的摘要，安卓在应用私有设置中保存上次电脑的地址，用于重连。忘记手机后会更新连接码。APK 没有后台录音服务。

手机在前台按住 100 ms 以上才启动单声道 PCM16、16 kHz 录音，每帧 20 ms。桌面端把它转换为 48 kHz 双声道，用共享模式 WASAPI 定向输出至 CABLE Input，绝不回退到扬声器。程序没有录音文件或云端识别。微信输入法或其他接收应用的处理方式由其自身决定。

协议版本 QYM1。验证成功后，手机端可发送保活、开始、结束和固定 640 字节的音频帧。单次上限 6000 帧或约 2 分钟。收音结束、超时或断链时，电脑端会清理语音快捷键。1.1.0 扩展了两个固定操作，`V` 表示粘贴，`J` 表示回车。两端都要升级才可使用。电脑仅在已授权、开关打开且没有收音时处理这两个操作，协议不接收任意键码或文本。同一键连续快速点按时会过滤 400 毫秒内的重复点击。手机不会在断开后自动重发按键。

## 从源代码构建

在 64 位 Windows 上，用 PowerShell 7、JDK 17、Android SDK Platform 36 和 Build Tools 36.1.0 执行。电脑端使用 Windows 自带 .NET Framework 编译器。若已有环境变量 ANDROID_HOME 和 JAVA_HOME，可省略路径参数。

~~~powershell
./build.ps1 -Sdk 'D:\Android\Sdk' -Jdk 'D:\Java\jdk-17'
~~~

产物在 out。仅构建 Windows 端可加 -DesktopOnly。首次构建的 Android 签名密钥和受 Windows DPAPI 保护的口令放在本机用户的 LocalAppData/QingMic/signing 下，未打进源码包。后续覆盖安装应保留原密钥。不同电脑生成的签名默认不相同。

## 检查

- 构建时执行 tests/ProtocolCheck.cs，覆盖认证、收音、帧、断开、繁忙、错误顺序、按键映射、重复点击和部分按键发送失败后的释放。测试使用模拟键盘。
- 先点「退出接收」完全退出，再启动 build/RadioCheck.exe，检查本机蓝牙服务发布和清理。tests/WindowCheck.cs 在有蓝牙适配器的 Windows 电脑上检查关窗、托盘还原、最小化、重复打开与两种主动退出方式。
- 在装有 sounddevice 和 numpy 的 Python 环境下运行 tests/loopback.py。用 730 Hz 合成音检查 VB-CABLE 回环，不触发真实键盘快捷键。
- tests/EmulatorBuild.ps1 仅在 build/emulator 下构造测试专用的另一包名。测试版通过 adb reverse 和 tests/TransportCheck.cs 在本机替代蓝牙传输，配对码固定为 123456。测试版不分发，不要把该测试用的安装包复制到手机。
- 正式 APK 已在安卓真机安装并与 Windows 接收端建立蓝牙连接，实测关窗进托盘、恢复窗口时连接保持。模拟连接测试覆盖输入码、按住、传帧、松开和退到后台。合成音通过了虚拟声卡回环测试。不同机型的收音质量和各输入法的出字效果仍需要实测。

## 许可与参考

Copyright © 2026 baijinming97。轻麦采用 [GNU GPL v3.0](LICENSE)（SPDX 标识 `GPL-3.0-only`）。VB-CABLE 和输入法由各自作者提供，未随轻麦分发。

[Android 蓝牙连接接口](https://developer.android.com/develop/connectivity/bluetooth/connect-bluetooth-devices) · [Windows 蓝牙 Winsock 服务](https://learn.microsoft.com/en-us/windows/win32/bluetooth/bluetooth-and-wsasetservice)
