import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../core/url_guard.dart';
import '../../core/cert_inspector_channel.dart';
import '../../core/html_inspector.dart';
import '../../core/risk_engine.dart';
import '../../core/models.dart';
import 'warning_sheet.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  final TextEditingController _controller = TextEditingController(text: 'https://www.google.com');
  InAppWebViewController? _webController;

  Future<bool> _preflightAndMaybeWarn(String url) async {
    try {
      final urlPart = await UrlGuard.analyze(url);
      final certFuture = CertInspectorChannel.check(urlPart.canonicalUrl.host);
      CertPartial? certPart = await certFuture;

      HtmlPartial? htmlPart;
      if (urlPart.lexicalScore < 60) {
        htmlPart = await HtmlInspector.inspectHead(urlPart.canonicalUrl);
      }

      final result = RiskEngine.merge(url: urlPart, cert: certPart, html: htmlPart);
      if (result.score >= 60) {
        if (!mounted) return false;
        await showModalBottomSheet(
          context: context,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (ctx) {
            return WarningSheet(
              score: result.score,
              reasons: result.topReasons,
              onBack: () => Navigator.of(ctx).pop(),
              onProceedOnce: () {
                Navigator.of(ctx).pop();
                _webController?.loadUrl(urlRequest: URLRequest(url: WebUri(urlPart.canonicalUrl.toString())));
              },
            );
          },
        );
        return false;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(
              controller: _controller,
              onGo: () async {
                final url = _controller.text.trim();
                if (await _preflightAndMaybeWarn(url)) {
                  await _webController?.loadUrl(urlRequest: URLRequest(url: WebUri(url)));
                }
              },
            ),
            Expanded(
              child: InAppWebView(
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  useHybridComposition: true,
                  mediaPlaybackRequiresUserGesture: false,
                  allowsInlineMediaPlayback: true,
                ),
                onWebViewCreated: (c) => _webController = c,
                shouldOverrideUrlLoading: (controller, action) async {
                  final uri = action.request.url;
                  if (uri == null) return NavigationActionPolicy.ALLOW;
                  final allow = await _preflightAndMaybeWarn(uri.toString());
                  return allow ? NavigationActionPolicy.ALLOW : NavigationActionPolicy.CANCEL;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onGo;
  const _TopBar({required this.controller, required this.onGo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x0FFFFFFF),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Type a URL',
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => onGo(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(onPressed: onGo, icon: const Icon(Icons.arrow_forward), label: const Text('Go')),
        ],
      ),
    );
  }
}