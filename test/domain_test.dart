import 'package:autoservice/core/api_exceptions.dart';
import 'package:autoservice/core/validators.dart';
import 'package:autoservice/models/app_user.dart';
import 'package:autoservice/models/work_order.dart';
import 'package:autoservice/repositories/mock_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('валидаторы', () {
    test('required', () {
      expect(V.required()(''), isNotNull);
      expect(V.required()('ok'), isNull);
    });
    test('passwordStrong', () {
      expect(V.passwordStrong()('short'), isNotNull);
      expect(V.passwordStrong()('goodpass1!'), isNull);
    });
    test('vin', () {
      expect(V.vin()('SHORT'), isNotNull);
      expect(V.vin()('XTA210990Y1234567'), isNull);
    });
  });

  test('расчёт стоимости: subtotal и total со скидкой', () {
    final order = WorkOrder(
      id: 'w',
      vehicleId: 'v',
      customerId: 'c',
      status: WorkOrderStatus.draft,
      discountPercent: 10,
      createdAt: DateTime(2024),
      lines: const [
        WorkOrderLine(
          id: '1',
          workOrderId: 'w',
          kind: 'service',
          itemId: 's',
          title: 'A',
          quantity: 2,
          unitPrice: 1000,
        ),
      ],
    );
    expect(order.subtotal, 2000);
    expect(order.total, 1800);
  });

  test('роли: manager выше mechanic', () {
    expect(Role.manager.level > Role.mechanic.level, isTrue);
    expect(Role.client.level >= Role.manager.level, isFalse);
  });

  test('конфликт поста', () {
    final store = MockStore.instance;
    final a = store.appointments.first;
    expect(
      () => store.assertNoBayConflict(
        bayId: a.bayId,
        startsAt: a.startsAt,
        endsAt: a.endsAt,
      ),
      throwsA(isA<ConflictException>()),
    );
  });

  test('fromJson work order defaults', () {
    final o = WorkOrder.fromJson({'id': 1});
    expect(o.lines, isEmpty);
    expect(o.status, WorkOrderStatus.draft);
  });

  test('Role.fromString', () {
    expect(Role.fromString('manager'), Role.manager);
    expect(Role.fromString(null), Role.client);
  });
}
