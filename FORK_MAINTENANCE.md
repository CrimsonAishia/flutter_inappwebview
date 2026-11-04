# BakaBox Windows WebView 插件维护说明

## 来源与初始状态

- 包名：flutter_inappwebview_windows。
- 上游仓库：https://github.com/pichillilorenzo/flutter_inappwebview.git。
- 上游包目录：flutter_inappwebview_windows。
- 基于发布版本：0.6.0。
- 发布归档：https://pub.dev/api/archives/flutter_inappwebview_windows-0.6.0.tar.gz。
- 发布归档 SHA-256：8b4d3a46078a2cdc636c4a3d10d10f2a16882f6be607962dbfff8874d1642055。
- 本地仓库初始化日期：2026-11-04。
- 初始提交保存的是已经包含 BakaBox 修复的源码快照，不代表原始上游 0.6.0 的未修改内容。
- 保留上游 LICENSE、包名及兼容的版本约束；暂不向 pub.dev 发布。

## 本地修复范围

- 统一注册 Win32 宿主窗口类，不在单个插件实例析构时注销共享类。
- 验证父窗口、客户区和宿主窗口创建结果，提供可定位的 Win32 错误。
- WebView2 同步及异步创建失败均结束创建请求，防止重复回传与空 controller 访问。
- 创建失败清理宿主窗口，并将错误传递到 Flutter 组件。
- 创建失败时的尺寸上报、位置上报及 dispose 能处理 ready Future 的异常。
- 按 WS_CHILD 区分坐标空间；子窗口使用父客户区坐标，其他窗口转换为屏幕坐标。
- 增加创建失败、错误界面和销毁流程的回归测试。

## 仓库与主项目的关系

本目录是可独立提交的本地 Git 仓库，开发分支为 main。upstream remote 仅记录上游地址。

主项目当前继续通过 pubspec.yaml 的 path override 使用本目录，并按普通文件跟踪插件源码。独立仓库的 .git 元数据不会随主项目提交；从主项目新检出时仍可直接使用源码，但不包含这个本地仓库的独立提交历史。

修改后，需要分别在插件仓库提交修复，并在主仓库提交插件源码及相关集成变更。不要在没有可用远程仓库地址时把主项目中的目录转换为 gitlink 或 submodule。

如果以后创建独立远程 fork，可将其设为 origin，再选择让主项目继续保留源码、使用固定 commit 的 Git 依赖，或改用带明确 URL 的 submodule。切换之前需确保当前修复已推送，并验证全新检出的构建流程。

## 日常维护

在本目录执行：

```powershell
git status --short
git diff
git add -- lib windows test
git commit -m "fix(windows): describe the change"
```

测试在本目录运行：

```powershell
flutter pub get
flutter test test/flutter_inappwebview_windows_test.dart
flutter analyze
```

在 BakaBox 根目录运行集成回归：

```powershell
flutter test test/core/flutter_inappwebview_windows_test.dart test/core/app_web_view_widget_test.dart test/core/login_webview_logic_test.dart
flutter build windows --debug
```

C++ 变更需要完全退出应用并重新构建；Hot Reload 不能验证原生修改。还需运行多窗口创建与销毁、失败后重试，以及原生菜单和提示定位场景。

## 更新上游

upstream 是多包仓库，而本地仓库根目录只包含 Windows 包，且初始快照没有继承上游 Git 历史。因此不要直接 git pull upstream master 合并整个多包仓库。

更新时先选定上游发布版本或 commit，在独立工作目录提取对应的 flutter_inappwebview_windows 包，与本地源码比较；逐项迁移修复，更新本文件中的来源、版本和归档校验值，再运行回归测试并提交。不要用上游整目录覆盖当前修复。

初始快照使用本地 tag bakabox-initial 标记，后续维护应保留该 tag 以便对比与回退。
