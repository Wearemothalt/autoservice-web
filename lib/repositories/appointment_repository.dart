import '../core/api_exceptions.dart';
import '../core/pb_client.dart';
import '../models/appointment.dart';
import '../models/list_query.dart';
import '../models/page_result.dart';

abstract interface class AppointmentRepository {
  Future<PageResult<Appointment>> find(ListQuery query);
  Future<Appointment> create(Appointment a);
  Future<Appointment> update(Appointment a);
  Future<void> softDelete(String id);
}

class PbAppointmentRepository implements AppointmentRepository {
  final PbClient _client;
  PbAppointmentRepository(this._client);

  @override
  Future<PageResult<Appointment>> find(ListQuery q) async {
    try {
      final filters = <String>[];
      if (!q.includeDeleted) filters.add('deletedAt = ""');
      if (q.customerId != null && q.customerId!.isNotEmpty) {
        filters.add('customerId = "${q.customerId}"');
      }
      if (q.status != null && q.status!.isNotEmpty) {
        filters.add('status = "${q.status}"');
      }
      final res = await _client.dio.get(
        '/collections/appointments/records',
        queryParameters: {
          'page': q.page,
          'perPage': q.size,
          'sort': q.sortAscending ? 'startsAt' : '-startsAt',
          if (filters.isNotEmpty) 'filter': filters.join(' && '),
        },
      );
      final data = res.data as Map<String, dynamic>;
      final raw = data['items'] as List? ?? [];
      final items = raw
          .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return PageResult(
        items: items,
        page: data['page'] as int? ?? q.page,
        size: data['perPage'] as int? ?? q.size,
        total: data['totalItems'] as int? ?? items.length,
      );
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<Appointment> create(Appointment a) async {
    if (!a.endsAt.isAfter(a.startsAt)) {
      throw const ValidationException(
          'Конец должен быть позже начала', {'endsAt': 'Некорректный интервал'});
    }
    try {
      final payload = a.toJson()..remove('id');
      final res = await _client.dio
          .post('/collections/appointments/records', data: payload);
      return Appointment.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<Appointment> update(Appointment a) async {
    try {
      final payload = a.toJson()..remove('id');
      final res = await _client.dio
          .patch('/collections/appointments/records/${a.id}', data: payload);
      return Appointment.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<void> softDelete(String id) async {
    try {
      await _client.dio.patch('/collections/appointments/records/$id', data: {
        'status': 'cancelled',
        'deletedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      _client.rethrowApi(e);
    }
  }
}