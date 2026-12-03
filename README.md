# 《哥查德的大冒险 · GODCHARD ADVENTURE》v5.1.0

基于 **Godot 4.2.2-stable (`GL Compatibility`)** 构建的 150 关高密度反套路平台解谜冒险正式版（`v5.1.0`，`version/code=510`）。

## 最新正式版安装包下载（v5.1.0 · 旧版 v5.0.0 及更早包已全部清理）
- **Android 手机横屏正式签名版 (`.apk`)**：[`apk/GodchardAdventure-Android-v5.1.0-release.apk`](apk/GodchardAdventure-Android-v5.1.0-release.apk)
- **Windows x64 电脑桌面原生版 (`.zip`)**：[`pc/GodchardAdventure-PC-Windows-x64-v5.1.0.zip`](pc/GodchardAdventure-PC-Windows-x64-v5.1.0.zip)
- **全平台 GitHub Releases（含 Android / Windows x64 / Linux x86_64）**：[Releases · `v5.1.0`](../../releases/tag/v5.1.0)

## v5.1.0 真机闪退根治、1280×720 高清序章 CG 与全 150 关防死关重构说明
1. **彻底根治第 8 关点进即闪退与渲染期贴图隐患**：修复 `UIDirector._sync_hint_button_lock_visual()` 在单关死亡满 5 次解锁提示按钮时的无条件自递归栈溢出（`SIGSEGV`），解除游戏运行期重型背景贴图误淘汰风险，并在无头 `--smoke-test` 植入第 8 关 `>=5 次死亡` 提示解锁回归断言。
2. **全新重制 6 幕 1280×720 高清序章开场 CG + 全 34 张剧情 CG 双线性锐利渲染**：替换原 `192×108` 低清序章图，升级全套 34 张剧情/结局 CG 为 `1280×720` 标准 `16:9` 双线性滤波画质，首次进入第 1 关自动播放 6 幕序章开场 CG（选关大厅支持一键回看）。
3. **导弹骑乘与假地面彻底解耦 + 冷蓝导轨/裂纹弹视觉区分**：修复导弹类型键名错写，骑乘态完全屏蔽 `fake_plat` 碎裂干扰并补齐假地面扫描线微线索；修正 `Lv.005 / 007 / 010 / 050` 发车序列、三层高度重叠与撞墙下车台面唇边。
4. **第 8 关与全 150 关“死关/屎山”全量清剿**：作用域时钟改为可反复射击切换状态且全程显示同色控制连线；解谜关键怪免死且受击激怒冲撞破窗，反射子弹亦可直接击碎可撞玻璃墙（`Lv.008` 支持引怪破窗与 `22°` 斜镜平射破窗双路线）；全 150 关经 6 组并行 60Hz/120Hz 真机物理与几何弹道复核 100% 零死锁通关。
