# flutter\_inappwebview\_windows

The Windows WebView2 implementation of [`flutter_inappwebview`](https://pub.dev/packages/flutter_inappwebview).

This repository maintains the BakaBox fork of `flutter_inappwebview_windows` 0.6.0, with fixes for multi-window host lifecycle, controller creation failures, cleanup, and child-window positioning.

See [FORK_MAINTENANCE.md](FORK_MAINTENANCE.md) for upstream provenance, maintenance, and validation instructions. The original [LICENSE](LICENSE) is preserved.

## Usage

This package is [endorsed](https://flutter.dev/docs/development/packages-and-plugins/developing-packages#endorsed-federated-plugin),
which means you can simply use `flutter_inappwebview`
normally. This package will be automatically included in your app when you do,
so you do not need to add it to your `pubspec.yaml`.

However, if you `import` this package to use any of its APIs directly, you
should add it to your `pubspec.yaml` as usual.