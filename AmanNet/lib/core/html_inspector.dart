import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class HtmlInspector {
  static Future<HtmlPartial?> inspectHead(Uri url, {int maxBytes = 200 * 1024}) async {
    try {
      final res = await http.get(url, headers: {
        'Range': 'bytes=0-${maxBytes - 1}',
        'User-Agent': 'AmanNet/1.0',
      }).timeout(const Duration(seconds: 4));
      if (res.statusCode >= 400) return null;
      final body = utf8.decode(res.bodyBytes, allowMalformed: true);
      return _analyze(body, url.host);
    } catch (_) {
      return null;
    }
  }

  static HtmlPartial _analyze(String html, String host) {
    int score = 0;
    final reasons = <String>[];

    final formAction = RegExp(r'''<form[^>]*action=['"]?([^'">\s]+)''', caseSensitive: false).firstMatch(html);
    if (formAction != null) {
      final actionUrl = formAction.group(1) ?? '';
      if (actionUrl.startsWith('http')) {
        final aHost = Uri.tryParse(actionUrl)?.host;
        if (aHost != null && aHost != host) {
          score += 25;
          reasons.add('Password form posts to external domain');
        }
      }
    }

    final overlayRegex = RegExp(r'position\s*:\s*fixed[^;]+z-index\s*:\s*(\d{3,})', caseSensitive: false);
    if (overlayRegex.hasMatch(html)) {
      final z = int.tryParse(overlayRegex.firstMatch(html)!.group(1)!);
      if (z != null && z > 999) {
        score += 10;
        reasons.add('Full-page overlay detected');
      }
    }

    final base64Regex = RegExp(r'(?:(?:atob|btoa|eval)\s*\(|[A-Za-z0-9+/]{200,}={0,2})');
    if (base64Regex.hasMatch(html)) {
      score += 10;
      reasons.add('Obfuscated scripts detected');
    }

    return HtmlPartial(htmlScore: score.clamp(0, 30), reasons: reasons);
  }
}