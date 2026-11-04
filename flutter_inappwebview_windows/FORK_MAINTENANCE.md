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

独立公开仓库：https://github.com/CrimsonAishia/flutter_inappwebview。维护分支为 bakabox-windows-0.6.0，包位于 flutter_inappwebview_windows 子目录。origin 指向该仓库，upstream 记录原始上游地址。

该维护分支继承现有仓库 master 的历史和其他平台内容，仅将 Windows 包替换为已验证的 0.6.0 修复快照。原 master 和 disable-windows 分支保持不变。

BakaBox 通过 pubspec.yaml 的 dependency_overrides 引用本仓库，Git path 为 flutter_inappwebview_windows，ref 固定为完整 commit SHA。主项目不再保留 packages/flutter_inappwebview_windows 副本，依赖源码由 pub get 下载到 Pub Cache。

日常开发应在单独的工作目录 clone 本仓库并切换到 bakabox-windows-0.6.0 分支，修改、验证并推送修复后，再更新 BakaBox 的 Git ref 和 pubspec.lock。不要直接修改 Pub Cache。

需要本地联调时，可临时用未提交的 pubspec_overrides.yaml 指向独立工作目录；提交 BakaBox 前恢复固定 commit 的依赖并重新执行 pub get 与回归测试。

## 日常维护

在独立仓库根目录执行：

```powershell
git status --short
git diff
git add -- flutter_inappwebview_windows
git commit -m "fix(windows): describe the change"
```

测试在独立仓库的 flutter_inappwebview_windows 子目录运行：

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

维护分支保留上游多包仓库结构。更新前应先选定上游发布版本或 commit，核对 Windows 包与 flutter_inappwebview、platform_interface 的版本约束，再比较 flutter_inappwebview_windows 子目录并逐项迁移修复。

不要直接用上游整目录覆盖当前修复，也不要在未验证 API 兼容性时合并最新 master。更新后记录来源、版本和归档校验值，运行回归测试，再提交并更新主项目固定的 commit。

初始快照使用本地 tag bakabox-initial 标记，后续维护应保留该 tag 以便对比与回退。
