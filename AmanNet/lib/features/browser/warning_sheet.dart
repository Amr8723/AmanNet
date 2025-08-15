import 'package:flutter/material.dart';

class WarningSheet extends StatelessWidget {
  final int score;
  final List<String> reasons;
  final VoidCallback onBack;
  final VoidCallback onProceedOnce;
  const WarningSheet({super.key, required this.score, required this.reasons, required this.onBack, required this.onProceedOnce});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF131A2A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(99))),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(radius: 28, backgroundColor: Colors.red.withValues(alpha: 0.2), child: Text('$score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent))),
              const SizedBox(width: 12),
              const Expanded(child: Text('High Risk — Potential phishing detected', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 12),
          ...reasons.take(3).map((r) => Row(children:[const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 18), const SizedBox(width: 8), Expanded(child: Text(r))])),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onBack,
                  child: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Go back')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onLongPress: onProceedOnce,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    alignment: Alignment.center,
                    child: const Text('Proceed once (long‑press)'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}