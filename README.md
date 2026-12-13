# 《哥查德的大冒险 · GODCHARD ADVENTURE》v5.7.0

基于 **Godot 4.2.2-stable (`GL Compatibility`)** 构建的 150 关高密度反套路平台解谜冒险正式版（`v5.7.0`，`version/code=570`）。

## 最新正式版安装包下载（v5.7.0 · 旧版 v5.6.0 及更早包已全部清理）
- **Android 手机横屏正式签名版 (`.apk`)**：[`apk/GodchardAdventure-Android-v5.7.0-release.apk`](apk/GodchardAdventure-Android-v5.7.0-release.apk)
- **Windows x64 电脑桌面原生版 (`.zip`)**：[`pc/GodchardAdventure-PC-Windows-x64-v5.7.0.zip`](pc/GodchardAdventure-PC-Windows-x64-v5.7.0.zip)
- **全平台 GitHub Releases（含 Android / Windows x64 / Linux x86_64）**：[Releases · `v5.7.0`](../../releases/tag/v5.7.0)

## v5.7.0 全150关实机按攻略零死亡通关精修与「设置界面 100% 一切暂停」正式版说明
1. **设置弹窗与局内弹窗 100% 全链路硬冻结（「进入设置期间一切暂停」）**：
   - 进入设置（含标题页与局内 `options`、攻略 `hint`、选关确认 `hall`、退出确认 `exit` 及后台失焦自动暂停 `FOCUS_OUT`/`APPLICATION_PAUSED`）期间，玩家物理、世界渲染时钟 `time_elapsed`、倒计时 `timer_left`、`5.5s` 剧毒读秒、商城 `5.0s` 限时道具（含设置内商城页新购激活道具，关闭设置后才从满 `5.0s` 起算）、炸弹引信、怪物与 Boss 状态机/弹幕、HUD 横幅与声波字幕、局内 Toast 全部实现 **300 帧 `0.0` 漂移冻结**；
   - BGM 主轨/交叉淡入轨与局内 SFX 池全部通过 `stream_paused = true` 原位硬暂停（独立 `ui_sfx_pool` 保留设置点击音效），关闭设置时自动清除按键边缘防误跳/误开枪，且 `0.42s` 死亡延迟期间开关设置绝不吞掉死亡结算框。
2. **46 项底层物理、机关与 Boss 状态机真实卡点修复**：
   - 修复非天平关普通金币误计 `carried_coins` 负重导致跳跃高度腰斩（`Lv.047–075, 125`）、镜面二次反射丢失 `last_mirror_key`（`Lv.099`）、斜镜折射子弹触发 `activate_valve` 未调用 `Sector3Arcadia.activate_valve`（`Lv.141, 150`）、`s3_sun` 俯冲无视石棚遮阳 `roof_probe`（`Lv.141, 146, 149, 150`）、`Lv.140` 裂纹反射云未入 `active_solids`、`Lv.150` 一阶段太阳化身跨区尾随与五阶段破核提前跳过 `x=171.0` 夺旗、全部 Boss 击败瞬间自动清空在途余弹 `enemy_shots`、关内摊位交互误抛配重币（`Lv.015`）及害羞砖地面平走焊死（`Lv.125, 129`）等问题。
3. **全 `150/150` 关（重点深挖 `Lv.051–150` 全部后 100 关及 15 场 Boss 战）Godot 4.2.2 `60FPS` 逐帧实机按攻略零死亡通关与体感打磨**：
   - 不使用任何商店道具、不开辅助模式、零坐标瞬移作弊，全部 **150 关 100% 在真实 `StageEngine.step_frame(1/60)` 物理驱动下从起点一命零死亡夺旗通关**；
   - 彻底清理干扰正常解谜站位与固定弹射落点的恶性 `v54` 重叠杂物、削头低锯（净空全面提升至舒适跳跃窗口）、极限像素断崖与毒门外软锁；全量校准 150 关中英双语三级攻略（`hint_tiers` 6 字段、`hintSteps`、`hintStepsEn`、`solution_steps`），根除“无镜面斜射”与“白花解毒”等失真文案，英文攻略 `0` 中文残留。
