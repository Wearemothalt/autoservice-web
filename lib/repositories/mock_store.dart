import '../data/seed.dart';
import '../models/appointment.dart';
import '../models/bay.dart';
import '../models/customer.dart';
import '../models/list_query.dart';
import '../models/mechanic.dart';
import '../models/page_result.dart';
import '../models/part.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';
import '../models/work_order.dart';
import '../core/api_exceptions.dart';

/// Единое in-memory хранилище (USE_MOCK=true).
class MockStore {
  MockStore._() {
    customers = [...seedCustomers];
    vehicles = [...seedVehicles];
    mechanics = [...seedMechanics];
    services = [...seedServices];
    parts = [...seedParts];
    bays = [...seedBays];
    appointments = [...seedAppointments];
    orders = [...seedOrders];
  }

  static final instance = MockStore._();

  late List<Customer> customers;
  late List<Vehicle> vehicles;
  late List<Mechanic> mechanics;
  late List<ServiceItem> services;
  late List<Part> parts;
  late List<Bay> bays;
  late List<Appointment> appointments;
  late List<WorkOrder> orders;
  final List<Payment> payments = [];

  int _seq = 100;
  String nextId(String prefix) => '$prefix${_seq++}';

  Future<void> delay() => Future.delayed(const Duration(milliseconds: 250));

  PageResult<T> page<T>(List<T> all, ListQuery q) {
    final total = all.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size).clamp(0, total);
    final items = from >= total ? <T>[] : all.sublist(from, to);
    return PageResult(items: items, page: q.page, size: q.size, total: total);
  }

  /// Проверка пересечения интервалов на посту (изюминка п.20).
  void assertNoBayConflict({
    required String bayId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? excludeId,
  }) {
    final clash = appointments.any((a) {
      if (a.isDeleted || a.status == 'cancelled') return false;
      if (a.bayId != bayId) return false;
      if (excludeId != null && a.id == excludeId) return false;
      return startsAt.isBefore(a.endsAt) && endsAt.isAfter(a.startsAt);
    });
    if (clash) {
      throw const ConflictException(
        'Пост занят в выбранный интервал. Выберите другое время или пост.',
      );
    }
  }
}
