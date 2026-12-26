import 'package:flutter/material.dart';

/// Хоосон болон алдааны төлөв.
class MessageView extends StatelessWidget {
  const MessageView(this.message, {super.key, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            if (onRetry != null)
              TextButton(
                  onPressed: onRetry, child: const Text('Дахин оролдох')),
          ],
        ),
      );
}
