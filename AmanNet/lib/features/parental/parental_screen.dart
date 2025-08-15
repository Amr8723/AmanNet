import 'package:flutter/material.dart';

class ParentalScreen extends StatelessWidget {
  const ParentalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parental Shield')),
      body: const Center(
        child: Text('Setup rules, limits, and VPN/Accessibility here'),
      ),
    );
  }
}