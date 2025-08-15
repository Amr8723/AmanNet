import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/settings.dart';
import '../parental/pin_setup.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pc = PageController();
  int _index = 0;

  void _next() {
    if (_index < 2) {
      _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _setupPin() async {
    final ok = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PinSetupScreen()));
    if (ok == true) {
      if (mounted) {
        await ref.read(settingsProvider.notifier).setOnboarded();
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [
                  _Slide(title: 'Secure Browser', desc: 'Checks links offline before loading to keep you safe.'),
                  _Slide(title: 'Phishing Trainer', desc: 'Learn to spot red flags with realistic simulations.'),
                  _Slide(title: 'Parental Shield', desc: 'Protect kids with app limits and kid mode.'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Skip')),
                  const Spacer(),
                  if (_index < 2)
                    FilledButton(onPressed: _next, child: const Text('Next'))
                  else
                    FilledButton.icon(onPressed: _setupPin, icon: const Icon(Icons.lock), label: const Text('Create Parent PIN')),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  final String title;
  final String desc;
  const _Slide({required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield, size: 90),
          const SizedBox(height: 20),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(desc, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}