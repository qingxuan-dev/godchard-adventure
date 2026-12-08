# 《哥查德的大冒险 · GODCHARD ADVENTURE》v5.2.0

基于 **Godot 4.2.2-stable (`GL Compatibility`)** 构建的 150 关高密度反套路平台解谜冒险正式版（`v5.2.0`，`version/code=520`）。

## 最新正式版安装包下载（v5.2.0 · 旧版 v5.1.1 及更早包已全部清理）
- **Android 手机横屏正式签名版 (`.apk`)**：[`apk/GodchardAdventure-Android-v5.2.0-release.apk`](apk/GodchardAdventure-Android-v5.2.0-release.apk)
- **Windows x64 电脑桌面原生版 (`.zip`)**：[`pc/GodchardAdventure-PC-Windows-x64-v5.2.0.zip`](pc/GodchardAdventure-PC-Windows-x64-v5.2.0.zip)
- **全平台 GitHub Releases（含 Android / Windows x64 / Linux x86_64）**：[Releases · `v5.2.0`](../../releases/tag/v5.2.0)

## v5.2.0 全套原生九宫格贴图 UI 重制、顶头跳跃零瞬移与第 28 关及全 150 关真解谜闭环说明
1. **彻底淘汰全界面 `StyleBoxFlat` 线条框，重制商业级原生九宫格贴图 UI**：全新绘制主界面 21:9/16:9 满月魔剑动态主视觉、金属水晶翼剑徽章 Logo 与 6 枚中英浮雕主菜单按钮，并将选关大厅、设置、CG 图鉴、商城、成就、战败、三级提示与退出弹窗全面升级为 `StyleBoxTexture` 九宫格黑曜金边/绯红铜边原生贴图组件；三级提示蓝图升级为实景贴图微缩战术沙盘，关卡内防弹玻璃与时滞气泡升级为原生水晶/时计贴图。
2. **根治第 28 关（倒计时三兄弟）“怪消失 + 二号钟幽灵桥 + 悖论门误杀 + 40s 限时过紧”**：修复 `_step_s1_enemy` 在 32 位浮点 `Rect2` 下触碰高玻璃墙时的 `0.0px` 贴边攀墙越界瞬移漏洞并为破窗追兵增设解谜区防逃逸束缚；修复 `Sector1And2Mechanics.is_signal_bridge_on()` 忽略 `bridge_on` 导致的可见信号桥漏空 Bug；将未开启的 `paradox_gate` 从即死激光门改为非致命实体阻挡 + 悖论接触标记，放宽本关解谜时限。
3. **根治全关卡“头顶有障碍，跳跃就会回到原地”水平瞬移 Bug**：修复 Y 轴撞顶 `0.0px` 零间距在 32 位浮点下产生 `1 ULP` 重叠、进而被次帧前置 X 轴碰撞误判为侧墙并水平弹飞至天花板边缘的底层缺陷（补齐 `+0.5px` 撞顶分离间隙、`1.2px` X 轴纵向探针内缩与正反重力四向对称 MTV 解嵌，全 150 关 608 处高空天花板实测 `0` 水平回弹）。
4. **三路智能体全 150 关源码级真通关闭环审计 + Xvfb 真 OpenGL (`opengl3`) 回归验证**：全量核验并修复 001–150 关机关信号组、逻辑图动作动词与全 15 章 Boss 破甲事件分支，并在 CI 实机渲染冒烟测试中加入第 28 关追兵破窗/搭桥/悖论门与顶头跳跃零瞬移强断言。
