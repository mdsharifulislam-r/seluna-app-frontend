import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/services/permissions/permission_helper.dart';
import 'package:travel_seluna_app/utils/constants/app_colors.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

/// Runs the Veriff flow inside the app.
///
/// When Veriff sends the user to the session callback (the backend's
/// `/verification/complete` page) or to `seluna://...`, the screen closes
/// itself and calls [onFinished] with `true`; closing it by hand passes
/// `false`. Nothing depends on a browser opening the
/// app again, which Chrome Custom Tabs and Safari do not do reliably.
class VeriffWebViewScreen extends StatefulWidget {
  const VeriffWebViewScreen({
    super.key,
    required this.url,
    required this.onFinished,
  });

  static const routeName = '/veriff-web-view';

  final String url;
  final ValueChanged<bool> onFinished;

  /// True for the page Veriff redirects to once the user is done.
  @visibleForTesting
  static bool isReturnUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.scheme == 'seluna' || uri.scheme == 'intent') return true;
    return uri.path.endsWith('/verification/complete');
  }

  @override
  State<VeriffWebViewScreen> createState() => _VeriffWebViewScreenState();
}

class _VeriffWebViewScreenState extends State<VeriffWebViewScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _start();
  }

  WebViewController _createController() {
    final PlatformWebViewControllerCreationParams params =
        WebViewPlatform.instance is WebKitWebViewPlatform
            ? WebKitWebViewControllerCreationParams(
                // The camera preview must play inline, without a tap.
                allowsInlineMediaPlayback: true,
                mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
              )
            : const PlatformWebViewControllerCreationParams();

    final controller = WebViewController.fromPlatformCreationParams(
      params,
      // Veriff asks for the camera to photograph the ID and the face.
      onPermissionRequest: (request) => request.grant(),
    )
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (VeriffWebViewScreen.isReturnUrl(request.url)) {
              _finish(completed: true);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onUrlChange: (change) {
            final url = change.url;
            if (url != null && VeriffWebViewScreen.isReturnUrl(url)) {
              _finish(completed: true);
            }
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      );

    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    }
    return controller;
  }

  Future<void> _start() async {
    // The WebView can only use the camera once the app has the permission.
    await PermissionHelper.camera();
    if (!mounted) return;
    await _controller.loadRequest(Uri.parse(widget.url));
  }

  void _finish({bool completed = false}) {
    if (_finished) return;
    _finished = true;
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    widget.onFinished(completed);
  }

  @override
  Widget build(BuildContext context) {
    const colors = ThemeColor.dark;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else {
          _finish();
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.background,
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text('Verify identity'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close',
            onPressed: _finish,
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

/// Opens [VeriffWebViewScreen] without waiting for it to close.
bool openVeriffWebView(
  String url, {
  required ValueChanged<bool> onFinished,
}) {
  Get.to<void>(
    () => VeriffWebViewScreen(url: url, onFinished: onFinished),
    routeName: VeriffWebViewScreen.routeName,
  );
  return true;
}

/// Closes [VeriffWebViewScreen] if it is the screen in front.
void closeVeriffWebView() {
  if (Get.currentRoute == VeriffWebViewScreen.routeName) {
    Get.back<void>();
  }
}
