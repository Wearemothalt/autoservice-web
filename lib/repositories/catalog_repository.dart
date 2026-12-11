import '../core/pb_client.dart';
import '../models/bay.dart';
import '../models/customer.dart';
import '../models/list_query.dart';
import '../models/mechanic.dart';
import '../models/page_result.dart';
import '../models/part.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';

class CatalogRepository {
  final PbClient _client;
  CatalogRepository(this._client);

  Future<PageResult<T>> _fetchPage<T>(
    String collection,
    ListQuery q,
    T Function(Map<String, dynamic>) fromJson, {
    String? extraFilter,
    String sort = '-created',
  }) async {
    try {
      final filters = <String>['deletedAt = ""'];
      if (extraFilter != null && extraFilter.isNotEmpty) {
        filters.add(extraFilter);
      }
      final res = await _client.dio.get(
        '/collections/$collection/records',
        queryParameters: {
          'page': q.page,
          'perPage': q.size,
          'sort': sort,
          'filter': filters.join(' && '),
        },
      );
      final data = res.data as Map<String, dynamic>;
      final raw = data['items'] as List? ?? [];
      final items = raw
          .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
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

  Future<void> createRecord(
      String collection, Map<String, dynamic> data) async {
    try {
      await _client.dio
          .post('/collections/$collection/records', data: data..remove('id'));
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  Future<void> updateRecord(
      String collection, String id, Map<String, dynamic> data) async {
    try {
      await _client.dio.patch('/collections/$collection/records/$id',
          data: data..remove('id'));
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  Future<void> deleteRecord(String collection, String id) async {
    try {
      await _client.dio.patch('/collections/$collection/records/$id', data: {
        'deletedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  Future<PageResult<Customer>> customers(ListQuery q) {
    final s = q.search.replaceAll('"', '\\"');
    final f = s.isEmpty
        ? null
        : '(fullName ~ "$s" || phone ~ "$s" || email ~ "$s")';
    return _fetchPage('customers', q, Customer.fromJson, extraFilter: f);
  }

  Future<PageResult<Vehicle>> vehicles(ListQuery q) {
    final parts = <String>[];
    if (q.customerId != null && q.customerId!.isNotEmpty) {
      parts.add('customerId = "${q.customerId}"');
    }
    if (q.search.isNotEmpty) {
      final s = q.search.replaceAll('"', '\\"');
      parts.add('(make ~ "$s" || model ~ "$s" || plate ~ "$s" || vin ~ "$s")');
    }
    return _fetchPage('vehicles', q, Vehicle.fromJson,
        extraFilter: parts.join(' && '));
  }

  Future<List<Mechanic>> allMechanics() async =>
      (await _fetchPage('mechanics', const ListQuery(size: 100), Mechanic.fromJson))
          .items;

  Future<List<ServiceItem>> allServices() async =>
      (await _fetchPage('services', const ListQuery(size: 100), ServiceItem.fromJson))
          .items;

  Future<List<Part>> allParts() async =>
      (await _fetchPage('parts', const ListQuery(size: 100), Part.fromJson))
          .items;

  Future<List<Bay>> allBays() async =>
      (await _fetchPage('bays', const ListQuery(size: 100), Bay.fromJson))
          .items;

  Future<Vehicle?> vehicleById(String id) async {
    try {
      final res = await _client.dio.get('/collections/vehicles/records/$id');
      return Vehicle.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (_) {
      return null;
    }
  }

  Future<Customer?> customerById(String id) async {
    try {
      final res = await _client.dio.get('/collections/customers/records/$id');
      return Customer.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (_) {
      return null;
    }
  }
}