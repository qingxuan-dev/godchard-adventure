# 《哥查德的大冒险 · GODCHARD ADVENTURE》v5.0.0

基于 **Godot 4.2.2-stable (`GL Compatibility`)** 构建的 150 关高密度反套路平台解谜冒险正式版（`v5.0.0`，`version/code=500`）。

## 最新正式版安装包下载（v5.0.0 · 旧版包已全部清理）
- **Android 手机横屏正式签名版 (`.apk`)**：[`apk/GodchardAdventure-Android-v5.0.0-release.apk`](apk/GodchardAdventure-Android-v5.0.0-release.apk)
- **Windows x64 电脑桌面原生版 (`.zip`)**：[`pc/GodchardAdventure-PC-Windows-x64-v5.0.0.zip`](pc/GodchardAdventure-PC-Windows-x64-v5.0.0.zip)
- **全平台 GitHub Releases（含 Linux x86_64 版）**：[Releases · `v5.0.0`](../../releases/tag/v5.0.0)

## v5.0.0 真机 80 关实测六大核心缺陷根治说明
1. **存档持久化根治（修复 80 关退出/重启清零至 `0/150`）**：修复 `SaveManager` JSON 反序列化浮点/整数哈希不一致导致的 SHA-256 校验误判，采用 Android 三槽直写校验并在退出与后台切换时强制刷盘，植入 80 关存读档无头冒烟断言。
2. **80 关长时运行防闪退加固**：为 `EventBus` 增加容量上限、为重型背景图引入 LRU-3 缓存并补齐 `UIDirector` 惰性贴图委托与优雅退出流程。
3. **商店道具改为严格单局一次性消耗品 + 移除第 51–100 关滥发永久二段跳**：购买道具仅增加库存数量，本关启用即扣减 `-1` 库存且仅当次有效，过关绝不跨关残留；剥离第二幕滥发的默认二段跳。
4. **三档可变跳跃手感重调与触屏轻跳修复**：修复触屏 `touch_latched_release` 未复位缺陷，精调 `GRAVITY_ACCEL = 1600`、`JUMP_VY_NORMAL = -662` 与松手减速度，实现 **轻点 `1.07 格`（顺畅通过 `Lv.054` 等低顶刺走廊）/ 中按 `1.62–2.10 格` / 满按 `2.76 格`**。
5. **拦截电浆光柱触碰即死 + 全 150 关封顶防越**：未开启的 `signal_gate` / `timed_gate` / `paradox_gate` / `beat_gate` 具备致命电浆伤害，且全 150 关光柱顶部严丝合缝嵌入天花板实心横梁（`y+h >= 11.2`），彻底杜绝跳顶逃课。
6. **反重力关卡强制无底深渊 + 高速动态齿轮履带**：切除反重力机关右侧垫脚地面形成 `>= 9 格` 强制深渊；修复 `Lv.061` 等前置问号砖误关履带问题，补齐无损精绘履带贴图并将全 61 条履带强化至 `|beltVx| >= 240` 悬空架设于真实深渊/刺坑上方。
