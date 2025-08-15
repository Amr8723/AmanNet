import 'models.dart';

class RiskEngine {
  static RiskResult merge({required RiskPartial url, required CertPartial? cert, required HtmlPartial? html}) {
    int total = 0;
    final reasons = <String>[];

    total += url.lexicalScore;
    reasons.addAll(url.reasons);

    if (cert != null) {
      total += cert.tlsScore;
      reasons.addAll(cert.reasons);
    }
    if (html != null) {
      total += html.htmlScore;
      reasons.addAll(html.reasons);
    }

    if (total > 100) total = 100;

    final top = reasons.toSet().toList().take(3).toList();
    final bucket = _bucket(total);
    return RiskResult(score: total, topReasons: top, bucket: bucket);
  }

  static String _bucket(int score) {
    if (score <= 29) return 'Safe';
    if (score <= 59) return 'Caution';
    if (score <= 79) return 'Likely Phish';
    return 'High Risk';
  }
}