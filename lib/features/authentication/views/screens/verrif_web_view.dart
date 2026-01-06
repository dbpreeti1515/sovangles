import 'dart:async';
import 'dart:math';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

import '../../../../utils/routes/app_constants.dart';

class VeriffWebViewScreen extends StatefulWidget {
  final String sessionUrl;

  const VeriffWebViewScreen({super.key, required this.sessionUrl});

  @override
  State<VeriffWebViewScreen> createState() => _VeriffWebViewScreenState();
}

class _VeriffWebViewScreenState extends State<VeriffWebViewScreen> {
  bool _isLoading = true;
  StreamSubscription? _subscription;
  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _subscription = AppLinks().uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _handleDeepLink(Uri uri) {
    if (uri.host == 'sovangels.com' && uri.path == '/verify-identity') {
      final status = uri.queryParameters['status'];
      debugPrint('✅ VERIFF DEEPLINK STATUS: $status');
      if (context.mounted) {
        context.pop(false);
      }
    }
  }

  Future<void> _requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (!cameraStatus.isGranted || !micStatus.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera & microphone permissions are required'),
          ),
        );
        context.pop(false);
      }
    }
  }

  void _logUrl(String source, Uri? url) {

    debugPrint('''
================ VERIFF WEBVIEW ================
SOURCE : $source
URL    : ${url?.toString()}
SCHEME : ${url?.scheme}
HOST   : ${url?.host}
PATH   : ${url?.path}
QUERY  : ${url?.query}
===============================================
''');
  }

  bool _detectCallback(Uri? uri) {
    if (uri == null) return false;

    /// ✅ CASE 1: Website callback
    if (uri.scheme == 'https' &&
        uri.host == 'yourdomain.com' &&
        uri.path.contains('veriff-callback')) {
      final status = uri.queryParameters['status'];
      debugPrint('✅ VERIFF CALLBACK STATUS: $status');

      context.pop(status == 'approved');
      return true;
    }

    /// ✅ CASE 2: Deep link callback
    if (uri.scheme == 'myapp' && uri.host == 'veriff-result') {
      final status = uri.queryParameters['status'];
      debugPrint('✅ VERIFF DEEPLINK STATUS: $status');

      context.pop(status == 'approved');
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          Fluttertoast.showToast(
            msg: AppStrings.identityVerificationNotCompleted(context),
          );
        }
      },
      child: Scaffold(
        appBar: SimpleAppBar(
          title: AppStrings.identityVerificationTitle(context),
          showBackButton: true,
          leadingTap: () {
            Fluttertoast.showToast(
              msg: AppStrings.identityVerificationNotCompleted(context),
            );
            context.pop(false);
          },
        ),
        body: Stack(
          children: [
            SafeArea(
              child: InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri.uri(Uri.parse(widget.sessionUrl)),
                ),
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  mediaPlaybackRequiresUserGesture: false,
                  allowsInlineMediaPlayback: true,
                  useHybridComposition: true,
                ),
                onPermissionRequest: (controller, request) async {
                  return PermissionResponse(
                    resources: request.resources,
                    action: PermissionResponseAction.GRANT,
                  );
                },
                onLoadStart: (controller, url) {
                  setState(() => _isLoading = true);
                  _logUrl('onLoadStart', url);
                },
                onLoadStop: (controller, url) {
                  setState(() => _isLoading = false);

                  _logUrl('onLoadStop', url);

                  // _detectCallback(url);
                },
                shouldOverrideUrlLoading: (controller, navigationAction) async {
                  final uri = navigationAction.request.url;
                  _logUrl('shouldOverrideUrlLoading', uri);

                  //    return _detectCallback(uri)
                  //        ? NavigationActionPolicy.CANCEL
                  //        : NavigationActionPolicy.ALLOW;
                  return NavigationActionPolicy.ALLOW;
                },
              ),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                useHybridComposition: true,
              ),
              onPermissionRequest: (controller, request) async {
                return PermissionResponse(
                  resources: request.resources,
                  action: PermissionResponseAction.GRANT,
                );
              },
              onReceivedHttpError: (controller, url, error) {
                setState(() => _isLoading = false);
                _logUrl('onReceivedHttpError', url.url);

              },
              onLoadStart: (controller, url) {
                setState(() => _isLoading = true);
                _logUrl('onLoadStart', url);
              },
              onLoadStop: (controller, url) {
                setState(() => _isLoading = false);

                _logUrl('onLoadStop', url);

                // _detectCallback(url);
              },
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                final uri = navigationAction.request.url;
                _logUrl('shouldOverrideUrlLoading', uri);

                //    return _detectCallback(uri)
                //        ? NavigationActionPolicy.CANCEL
                //        : NavigationActionPolicy.ALLOW;
                return NavigationActionPolicy.ALLOW;
              },
            ),

            /// 🔄 Loader overlay
            if (_isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.2),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
