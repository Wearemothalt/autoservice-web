import 'package:autoservice/state/work_order_list_notifier.dart';
import 'package:autoservice/widgets/load_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loading shows spinner', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: LoadStateView(
        status: LoadStatus.loading,
        error: null,
        isEmpty: false,
        emptyMessage: '',
        onRetry: _noop,
        child: Text('x'),
      ),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty message', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: LoadStateView(
        status: LoadStatus.success,
        error: null,
        isEmpty: true,
        emptyMessage: 'Заказов не найдено',
        onRetry: _noop,
        child: Text('x'),
      ),
    ));
    expect(find.text('Заказов не найдено'), findsOneWidget);
  });

  testWidgets('error with retry', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: LoadStateView(
        status: LoadStatus.error,
        error: 'Сервер недоступен',
        isEmpty: false,
        emptyMessage: '',
        onRetry: () {},
        child: const Text('x'),
      ),
    ));
    expect(find.textContaining('Сервер'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
  });
}

void _noop() {}
