import 'package:flutter/material.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MaterialBanner(
    leading: const Icon(Icons.wifi_off),
    content: const Text('Offline: showing saved drugs. They may be outdated.'),
    actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
  );
}
