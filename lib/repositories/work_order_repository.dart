import '../core/pb_client.dart';
import '../models/list_query.dart';
import '../models/page_result.dart';
import '../models/work_order.dart';

abstract interface class WorkOrderRepository {
  Future<PageResult<WorkOrder>> find(ListQuery query);
  Future<WorkOrder?> findById(String id);
  Future<WorkOrder> create(WorkOrder order);
  Future<WorkOrder> update(WorkOrder order);
  Future<void> softDelete(String id);
  Future<void> hardDelete(String id);
  Future<void> restore(String id);
}

class PbWorkOrderRepository implements WorkOrderRepository {
  final PbClient _client;
  PbWorkOrderRepository(this._client);

  String _mapSort(ListQuery q) {
    final field = q.sortField == 'createdAt' ? 'created' : q.sortField;
    return q.sortAscending ? field : '-$field';
  }

  @override
  Future<PageResult<WorkOrder>> find(ListQuery q) async {
    try {
      final filters = <String>[];
      if (!q.includeDeleted) filters.add('deletedAt = ""');
      if (q.search.isNotEmpty) {
        final s = q.search.replaceAll('"', '\\"');
        filters.add(
            '(id ~ "$s" || vehicleId.plate ~ "$s" || vehicleId.make ~ "$s")');
      }
      if (q.status != null && q.status!.isNotEmpty) {
        filters.add('status = "${q.status}"');
      }
      if (q.customerId != null && q.customerId!.isNotEmpty) {
        filters.add('customerId = "${q.customerId}"');
      }
      if (q.mechanicId != null && q.mechanicId!.isNotEmpty) {
        filters.add('mechanicId = "${q.mechanicId}"');
      }

      final res = await _client.dio.get(
        '/collections/work_orders/records',
        queryParameters: {
          'page': q.page,
          'perPage': q.size,
          'sort': _mapSort(q),
          if (filters.isNotEmpty) 'filter': filters.join(' && '),
        },
      );
      final data = res.data as Map<String, dynamic>;
      final rawItems = data['items'] as List? ?? [];
      final items = rawItems.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        m['createdAt'] ??= m['created'];
        return WorkOrder.fromJson(m);
      }).toList();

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
  Future<WorkOrder?> findById(String id) async {
    try {
      final res =
          await _client.dio.get('/collections/work_orders/records/$id');
      final m = Map<String, dynamic>.from(res.data as Map);
      m['createdAt'] ??= m['created'];
      return WorkOrder.fromJson(m);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WorkOrder> create(WorkOrder order) async {
    try {
      final payload = order.toJson()
        ..remove('id')
        ..remove('createdAt');
      final res = await _client.dio
          .post('/collections/work_orders/records', data: payload);
      final m = Map<String, dynamic>.from(res.data as Map);
      m['createdAt'] ??= m['created'];
      return WorkOrder.fromJson(m);
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<WorkOrder> update(WorkOrder order) async {
    try {
      final payload = order.toJson()
        ..remove('id')
        ..remove('createdAt');
      final res = await _client.dio.patch(
          '/collections/work_orders/records/${order.id}',
          data: payload);
      final m = Map<String, dynamic>.from(res.data as Map);
      m['createdAt'] ??= m['created'];
      return WorkOrder.fromJson(m);
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<void> softDelete(String id) async {
    try {
      await _client.dio.patch('/collections/work_orders/records/$id', data: {
        'deletedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<void> hardDelete(String id) async {
    try {
      await _client.dio.delete('/collections/work_orders/records/$id');
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  @override
  Future<void> restore(String id) async {
    try {
      await _client.dio
          .patch('/collections/work_orders/records/$id', data: {'deletedAt': ''});
    } catch (e) {
      _client.rethrowApi(e);
    }
  }
}