# 开发说明

## 当前开发版

- `1.0.7+10`，对应预发布 `v1.0.7`
- 界面换成了 iOS 风格的分组列表：系统配色、分段控件、卡片行；胶片选择面板单独成页
- 画幅、调色两页还没在真机上逐页核对
- README 里的两张界面截图还是旧界面

## 新机器恢复

1. Clone 仓库。
2. 准备工具链，目录里放 `flutter/`、`jdk/`、`android-sdk/`、`pub-cache/`、`gradle-home/`。把 `SPK_TOOLCHAIN` 指到这个目录，或改 `tool/env.ps1` 里的默认路径。
3. 进项目目录，执行：

```powershell
. .\tool\env.ps1
.\tool\fetch-engine.ps1
.\tool\fetch-libraw.ps1
.\tool\build-shaders.ps1
flutter test
flutter build apk --release --target-platform android-arm64
```

工具链版本：

| 组件 | 版本 |
|---|---|
| Flutter | 3.47.2 stable（Dart 3.13.2） |
| JDK | 17（Temurin 17.0.20.1） |
| Android SDK | platform 36，build-tools 36.0.0 |
| NDK | 28.2.13676358（要用到里面的 glslc） |
| CMake | 3.22.1 |

### 不入库的东西

- `third_party/`：引擎和 LibRaw，由上面两个脚本拉取
- `build/`、`android/.gradle`：构建产物
- `.workbuddy/`：截图、临时文件、当天的工作记录

### 改引擎

引擎源码不在仓库里。要改引擎，改完把 diff 写进 `tool/patches/engine-android.patch`，下次 `fetch-engine.ps1` 会打上去。直接改 `third_party/` 下的文件下次拉取就没了。

## 发版

1. 改 `pubspec.yaml` 的版本号，格式 `1.0.x+N`，N 每次加一，覆盖安装才会生效。
2. 提交、打 tag、推送：`git tag -a v1.0.x -m "v1.0.x"`，master 和 tag 一起推。
3. 建草稿 release：

```powershell
gh release create v1.0.x --draft --title "半档 Halfstop v1.0.x" --notes-file notes.md
```

4. 传 APK。三十多 MB 的包直接在 `create` 里带上容易断，先建草稿再单独传：

```powershell
$rid = gh release view v1.0.x --json databaseId --jq ".databaseId"
curl.exe -X POST -H "Authorization: Bearer $(gh auth token)" ^
  -H "Content-Type: application/octet-stream" ^
  --data-binary "@build\app\outputs\flutter-apk\app-release.apk" ^
  "https://uploads.github.com/repos/unnyXD/halfstop/releases/$rid/assets?name=halfstop-v1.0.x-arm64.apk"
```

草稿状态下按 tag 查 release 会 404，只能按 databaseId 取。

5. 转正：`gh release edit v1.0.x --draft=false`，开发版加 `--prerelease`。

## 还没做的

- 画幅、调色两页在真机上看一遍
- README 的两张截图换成新界面
- 相纸的 LUT 说明行、片边的「重置 / 换一张」按钮，还没按 iOS 文本按钮的规格统一
- 数字中间片、扩展动态范围、色彩管理，都卡在输出格式上，暂时没动
