# antunes-ipa

imusic 1.1.0 独立 App（未签名 IPA），上游 Antunes 3.1 + 插件 1.1.0 的 9 个补丁。

- 桌面名 imusic，版本 1.1.0，bundle id `com.antunes.app`
- 功能与插件 1.1.0 一致：汽水登录修复、剪贴板导入/导出账号、播放路径自动优先、汽水模式连续播放、顶部胶囊上移、小房子胶囊 + 缩短播放条
- 图标为 imusic 蓝紫音符（`AppIcon.appiconset/`）
- 无签名：用 AltStore / Esign 重签后安装

## 构建

Actions → Build Antunes IPA (iOS) → Run workflow，跑完在 Artifacts 里下载 `Antunes.ipa`（保留 30 天）。

## 注意

- 独立 App 与插件登录数据不互通：装好后重新登录，或用插件里的剪贴板导出、再在 App 里导入。
- 没有 Gnoix 外壳：整个屏幕就是 App 自己。
- 平滑过渡不在这一版（与插件 1.1.0 一致）。
