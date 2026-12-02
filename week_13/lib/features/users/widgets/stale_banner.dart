import 'package:flutter/material.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.loading, required this.onRetry});

  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MaterialBanner(
      backgroundColor: colors.tertiaryContainer,
      leading: Icon(Icons.cloud_off, color: colors.onTertiaryContainer),
      content: Text(
        'Saved data · no connection',
        style: TextStyle(color: colors.onTertiaryContainer),
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : onRetry,
          child: loading
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Retry'),
        ),
      ],
    );
  }
}
