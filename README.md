# imusic IPA — Antunes 的独立 App 版

把 Anyu1014/Antunes（聚合音乐客户端：网易云 / QQ / 酷狗 / 汽水 / 波点）
做成独立 iOS App（未签名 IPA，自己签名安装）。桌面名 **imusic**，
当前版本 **1.3.1**（插件版停在 1.3.0，本版只修 IPA）。

## 1.3.1 是什么

只修 IPA：1.3.0 插件版交叉淡化无缝、IPA 过渡仍有一点卡顿。
两边代码一致，差异在环境——插件继承旧数据目录有整首缓存命中
本地文件，预装载瞬间就绪；IPA 冷沙盒走远程流，暂停中的第二
播放器默认缓冲受限，预装载常达不到就绪标准而回退尾巴路径。
修法：预装载提前到过渡长度+20 秒、item 强制前向缓冲 20 秒、
就绪缓冲门槛 3 秒降到 2 秒、过渡点 item 已 readyToPlay 就直接
淡化、远程 URL 走 CDNHost 优选与正常装载一致。未经手机验证。

## 1.3.0 是什么

与插件版同步：真正的双播放器交叉淡化。下一首提前预解析装载到
第二播放器，过渡点直接 play 淡入、旧歌淡出重叠，淡化开始提升
新歌为当前。预装载失败回退尾巴路径。不用 preroll、不搬活 item。
未经手机验证。

## 1.2.9 是什么

与插件版同步：1.2.8 过渡生效但接力断档、淡出后静默约 1 秒。
提前 2 秒准备尾巴，接力重叠到尾巴真正在播才摘引擎，尾巴
play 立刻出声。不用 preroll。未经手机验证。

## 1.2.8 是什么

与插件版同步：1.2.7 不闪退但交叉淡化没生效（seek 完成瞬间判
readyToPlay 恒失败放弃淡化）。改为轮询等尾巴 item 真正就绪后
重新对齐 seek 再接力，看门狗兜底，不用 preroll。未经手机验证。

## 1.2.7 是什么

与插件版同步：1.2.6 手机实测过渡依然闪退（插件与 IPA 均有），回到
1.2.4 已验证不闪退的接力骨架，砍掉提前 arm / 未来接力点 seek /
preroll 预热 / 轮询换手，保留按真实时间的淡化曲线。未经手机验证。

## 1.2.6 是什么

修 IPA 1.2.5 交叉淡化过渡点闪退（插件版同代码不闪退）：尾巴改用
独立 AVURLAsset，不再与引擎共用同一 asset 实例；取消接力时 150ms
双播重叠，改为 preroll 成功后同步摘引擎；接力点/尾巴就绪/preroll
结果全部加守卫，不满足就放弃淡化原样播完。手机实测依然闪退，1.2.7 回退骨架。

## 1.2.5 是什么

与插件版 1.2.5 同步修复交叉淡化过渡点闪退（尾巴新建干净 item、
seek 成功才切歌、租约转存尾巴名下）。插件版已手机验证，IPA 版
过渡仍闪退，由 1.2.6 修。

## 1.2.3 是什么

基于 Antunes **3.6**，与插件版 1.2.3 同一套功能改动，只差底部位置：

1. **底部导航折叠**：迷你播放栏向左收缩，竖屏导航折叠成与播放栏
   同一排等高齐平的小房子胶囊（相距约一毫米），点一下向上弹出
   竖排胶囊选板块（账号切换、搜索、主页、我的），点选/点外自动
   收起。没有宿主底栏，歌词条+播放栏+小房子整体下移到屏幕
   最下面贴安全区（`bottomOffset` 恢复上游 -14；横屏保持上游布局）。
2. **汽水主页简单宫格**：听歌模式改回简单方块宫格，选中绿色填充。
3. **AutoMix 交叉淡化（简化版）**：设置里 AutoMix 一组（开关默认开、
   过渡长度 3/6/10 秒默认 6、跳过安静的开头、淡化曲线等功率/线性）。
   手动切歌、单曲循环、睡眠定时、短歌（≤45 秒）、离线时不淡化。
4. **关于页**：作者 dlyuanfen、仓库指向插件仓库、软件名 imusic。

## 补丁链（patches/，按序套到 Antunes 3.6）

| 补丁 | 作用 |
|---|---|
| `QishuiFix.patch` | 汽水防崩+简单宫格：验证 JS 与模式图标改从 `Bundle(for:)`/`Bundle.main`/`Kumone_KumoneCore.bundle` 多路查找，找不到也不崩；汽水主页改简单宫格 |
| `BottomSwap.patch` | 底部互换+导航折叠+AutoMix 交叉淡化（与插件版同一补丁的 IPA 变体：`bottomOffset` -14 贴底、横屏恢复上游） |
| `About.patch` | 关于页作者/仓库/名字/版本 |
| `Sources/Kumone/AlbumDetailViewInitFix.swift` | 不是补丁：拷进上游树，补两个专辑详情构造器 |

插件版的 `KumonePaths.patch`（宿主注入数据目录）和桥接文件
`AntunesPluginBridge.swift` 不打：独立 App 有自己的沙盒，
登录数据存 App 自己的 Library/Application Support/Kumone。

汽水资源：上游 `ios/project.yml` 把 `Sources/Kumone/Resources`
拷进 App，SwiftPM 还会嵌 `Kumone_KumoneCore.bundle`；
`QishuiFix.patch` 的多路查找覆盖这两种落点。打包步骤里有断言：
编出的 `.app` 里必须能找到验证 JS 和模式图标，找不到构建失败。

## 构建

GitHub Actions（`.github/workflows/build-ipa.yml`）：checkout 本仓库 +
Antunes（tag `3.6`），换 imusic 图标，拷构造器修复文件，按上表套补丁，
`Scripts/configure-ios.sh` 后 xcodebuild 未签名 Release，
产物 `Antunes.ipa`（bundle id `com.antunes.app`，桌面名 imusic）。
下载后用 AltStore / SideStore / Feather / ESign 重签安装。

## 许可

上游 Antunes 为 LGPL-3.0，本仓库同。
