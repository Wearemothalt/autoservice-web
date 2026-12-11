import 'package:flutter/material.dart';
import '../state/work_order_list_notifier.dart';

class LoadStateView extends StatelessWidget {
  final LoadStatus status;
  final String? error;
  final bool isEmpty;
  final String emptyMessage;
  final VoidCallback onRetry;
  final Widget child;

  const LoadStateView({
    super.key,
    required this.status,
    required this.error,
    required this.isEmpty,
    required this.emptyMessage,
    required this.onRetry,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      LoadStatus.idle || LoadStatus.loading =>
        const Center(child: CircularProgressIndicator()),
      LoadStatus.error => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error ?? 'Ошибка'),
              const SizedBox(height: 8),
              FilledButton(onPressed: onRetry, child: const Text('Повторить')),
            ],
          ),
        ),
      LoadStatus.success when isEmpty => Center(child: Text(emptyMessage)),
      LoadStatus.success => child,
    };
  }
}
