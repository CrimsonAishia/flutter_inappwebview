import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_inappwebview_windows/src/in_app_webview/custom_platform_view.dart';
import 'package:flutter_inappwebview_windows/src/in_app_webview/_static_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = IN_APP_WEBVIEW_STATIC_CHANNEL;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'createInAppWebView') {
        throw PlatformException(
          code: 'CREATE_CONTROLLER_FAILED',
          message: 'Error -2147024809: 参数错误',
        );
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('CustomPlatformViewController.dispose completes cleanly even after initialize failure', () async {
    final controller = CustomPlatformViewController();

    // 故障注入：initialize 抛出异常
    Object? caughtError;
    try {
      await controller.initialize();
    } catch (e) {
      caughtError = e;
    }
    expect(caughtError, isA<PlatformException>());

    // 验证：dispose() 能够顺利完成，不会因为 ready 的错误而被中断，也不会抛错
    await expectLater(controller.dispose(), completes);
  });

  testWidgets('CustomPlatformView handles creation failure, renders error UI, and disposes without unhandled exception', (
    tester,
  ) async {
    Object? reportedError;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomPlatformView(
            onPlatformViewError: (error) {
              reportedError = error;
            },
          ),
        ),
      ),
    );

    // 等待异步调用完成并触发 setState
    await tester.runAsync(() async {
      await Future.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    // 验证：错误被捕获并展示在内联错误界面
    expect(reportedError, isA<PlatformException>());
    expect(find.text('WebView 原生视图创建失败'), findsOneWidget);
    expect(find.textContaining('-2147024809'), findsOneWidget);

    // 模拟窗口尺寸变化（触发 _reportSurfaceSize 和 _reportWidgetPosition）
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(800, 600));
    await tester.pump();

    // 销毁组件（模拟弹窗关闭），验证整个 dispose() 流程顺利完成，无未处理异常
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}

