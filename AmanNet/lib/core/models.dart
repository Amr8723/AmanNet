class RiskPartial {
  final Uri canonicalUrl;
  final int lexicalScore;
  final List<String> reasons;
  final List<Uri> redirectChain;
  RiskPartial({required this.canonicalUrl, required this.lexicalScore, required this.reasons, required this.redirectChain});
}

class CertPartial {
  final bool sanMismatch;
  final bool handshakeFailed;
  final int ageDays;
  final int daysToExpiry;
  final int tlsScore;
  final List<String> reasons;
  CertPartial({required this.sanMismatch, required this.handshakeFailed, required this.ageDays, required this.daysToExpiry, required this.tlsScore, required this.reasons});
}

class HtmlPartial {
  final int htmlScore;
  final List<String> reasons;
  HtmlPartial({required this.htmlScore, required this.reasons});
}

class RiskResult {
  final int score;
  final List<String> topReasons;
  final String bucket;
  RiskResult({required this.score, required this.topReasons, required this.bucket});
}