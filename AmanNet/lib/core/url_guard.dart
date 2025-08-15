import 'dart:async';
import 'package:http/http.dart' as http;
import 'models.dart';

class UrlGuard {
  static final List<String> shorteners = [
    'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'ow.ly', 'is.gd', 'buff.ly'
  ];

  static Future<RiskPartial> analyze(String inputUrl) async {
    final Uri initial = _normalize(inputUrl);
    final List<Uri> chain = await _expandShorteners(initial);
    final Uri canonical = chain.isNotEmpty ? chain.last : initial;
    final lexical = _lexicalScore(canonical);
    final reasons = _lexicalReasons(canonical);
    return RiskPartial(
      canonicalUrl: canonical,
      lexicalScore: lexical,
      reasons: reasons,
      redirectChain: chain,
    );
  }

  static Uri _normalize(String url) {
    Uri uri = Uri.parse(url);
    if (uri.scheme.isEmpty) {
      uri = uri.replace(scheme: 'https');
    }
    final host = uri.host.toLowerCase();
    final port = (uri.hasPort && (uri.port == 80 || uri.port == 443)) ? null : (uri.hasPort ? uri.port : null);
    final normalized = Uri(
      scheme: uri.scheme,
      host: host,
      port: port,
      path: uri.path.isEmpty ? '/' : uri.path,
      queryParameters: Map.fromEntries(uri.queryParametersAll.entries.toList()..sort((a,b)=>a.key.compareTo(b.key))),
      fragment: null,
    );
    return normalized;
  }

  static Future<List<Uri>> _expandShorteners(Uri uri) async {
    final List<Uri> hops = [uri];
    if (!shorteners.contains(uri.host)) return hops;
    Uri current = uri;
    for (int i = 0; i < 5; i++) {
      try {
        final res = await http.head(current).timeout(const Duration(seconds: 4));
        final loc = res.headers['location'];
        if (loc == null) break;
        final next = Uri.parse(loc);
        hops.add(next);
        current = next;
        if (!shorteners.contains(current.host)) break;
      } catch (_) {
        break;
      }
    }
    return hops;
  }

  static int _lexicalScore(Uri uri) {
    int score = 0;
    final host = uri.host;
    final path = uri.path;
    final query = uri.query;

    final ipRegex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
    if (ipRegex.hasMatch(host)) score += 25;

    if (host.contains('xn--')) score += 20;

    if (host.split('.').length - 1 >= 4) score += 10;

    final keywords = [
      'login','verify','bank','otp','gift','update','support','secure','wallet','shipment','gov','bonus'
    ];
    final target = '${host.toLowerCase()} ${path.toLowerCase()} ${query.toLowerCase()}';
    int kwHits = 0;
    for (final k in keywords) {
      if (target.contains(k)) kwHits++;
    }
    if (kwHits >= 2) score += 20;

    final full = uri.toString();
    if (full.length > 75) score += 5;

    return score.clamp(0, 60);
  }

  static List<String> _lexicalReasons(Uri uri) {
    final List<String> reasons = [];
    final host = uri.host;

    final ipRegex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
    if (ipRegex.hasMatch(host)) reasons.add('IP address used in URL');

    if (host.contains('xn--')) reasons.add('Punycode domain');

    if (host.split('.').length - 1 >= 4) reasons.add('Too many subdomains');

    final s = _lexicalScore(uri);
    if (s >= 20) reasons.add('Suspicious keywords / obfuscation');

    return reasons;
  }
}