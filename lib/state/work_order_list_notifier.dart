import 'package:flutter/foundation.dart';

import '../models/list_query.dart';
import '../models/page_result.dart';
import '../models/work_order.dart';
import '../repositories/work_order_repository.dart';

enum LoadStatus { idle, loading, success, error }

class WorkOrderListNotifier extends ChangeNotifier {
  final WorkOrderRepository _repo;
  WorkOrderListNotifier(this._repo);

  ListQuery _query = const ListQuery();
  PageResult<WorkOrder> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;

  ListQuery get query => _query;
  PageResult<WorkOrder> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _result = await _repo.find(_query);
      _status = LoadStatus.success;
    } catch (e) {
      _error = '$e';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> applyQuery(ListQuery q) async {
    _query = q;
    await load();
  }
}
