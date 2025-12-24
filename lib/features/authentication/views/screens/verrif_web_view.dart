import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sovangels/utils/components/appbar/simple_app_bar.dart';

class VeriffWebViewScreen extends StatefulWidget {
  final String sessionUrl;

  const VeriffWebViewScreen({super.key, required this.sessionUrl});

  @override
  State<VeriffWebViewScreen> createState() => _VeriffWebViewScreenState();
}

class _VeriffWebViewScreenState extends State<VeriffWebViewScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          Fluttertoast.showToast(msg: "Identity verification not completed.");
        }
      },
      child: Scaffold(
        appBar: SimpleAppBar(
          title: "Identity Verification",
          showBackButton: true,
          leadingTap: () {
            Fluttertoast.showToast(msg: "Identity verification not completed.");
            context.pop(false);
          },
        ),
        body: Stack(
          children: [
            InAppWebView(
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
              },
              onLoadStop: (controller, url) {
                setState(() => _isLoading = false);
              },
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                final url = navigationAction.request.url.toString();

                if (url.contains("verification-success")) {
                  context.pop(true);
                  return NavigationActionPolicy.CANCEL;
                }

                if (url.contains("verification-cancel")) {
                  context.pop(false);
                  return NavigationActionPolicy.CANCEL;
                }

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
