import 'package:flutter/services.dart';
import 'models.dart';

class CertInspectorChannel {
  static const MethodChannel _ch = MethodChannel('com.aman.amanet/tls');

  static Future<CertPartial?> check(String host) async {
    try {
      final map = await _ch.invokeMethod<Map<dynamic, dynamic>>('check', {
        'host': host,
      });
      if (map == null) return null;
      final sanMismatch = map['sanMismatch'] == true;
      final handshakeFailed = map['handshakeFailed'] == true;
      final ageDays = (map['ageDays'] ?? 0) as int;
      final daysToExpiry = (map['daysToExpiry'] ?? 0) as int;

      int score = 0;
      final reasons = <String>[];
      if (handshakeFailed) {
        score += 20;
        reasons.add('HTTPS handshake failure');
      }
      if (sanMismatch) {
        score += 25;
        reasons.add('Certificate SAN/CN mismatch');
      }
      if (ageDays < 7) {
        score += 15;
        reasons.add('Certificate issued < 7 days');
      }
      if (daysToExpiry > 0 && daysToExpiry < 14) {
        score += 5;
        reasons.add('Certificate expires soon');
      }
      return CertPartial(
        sanMismatch: sanMismatch,
        handshakeFailed: handshakeFailed,
        ageDays: ageDays,
        daysToExpiry: daysToExpiry,
        tlsScore: score.clamp(0, 30),
        reasons: reasons,
      );
    } on PlatformException {
      return null;
    }
  }
}