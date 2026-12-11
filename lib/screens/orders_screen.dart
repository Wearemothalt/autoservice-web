import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/breakpoints.dart';
import '../models/app_user.dart';
import '../models/list_query.dart';
import '../models/mechanic.dart';
import '../models/work_order.dart';
import '../repositories/catalog_repository.dart';
import '../state/auth_notifier.dart';
import '../state/work_order_list_notifier.dart';
import '../widgets/load_state_view.dart';
import '../widgets/pagination_bar.dart';

class OrdersScreen extends StatefulWidget {
  final ListQuery initialQuery;
  const OrdersScreen({super.key, required this.initialQuery});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String? _status;
  String? _mechanicId;
  bool _sortAsc = false;
  List<Mechanic> _mechanics = [];

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialQuery.search;
    _status = widget.initialQuery.status;
    _mechanicId = widget.initialQuery.mechanicId;
    _sortAsc = widget.initialQuery.sortAscending;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthNotifier>();
      final cat = context.read<CatalogRepository>();
      try {
        final list = await cat.allMechanics();
        if (mounted) setState(() => _mechanics = list);
      } catch (_) {}
      if (!mounted) return;
      var q = widget.initialQuery;
      if (auth.user?.role == Role.client && auth.user?.customerId != null) {
        q = q.copyWith(customerId: auth.user!.customerId);
      }
      if (auth.user?.role == Role.mechanic && auth.user?.mechanicId != null) {
        q = q.copyWith(mechanicId: auth.user!.mechanicId);
      }
      context.read<WorkOrderListNotifier>().applyQuery(q);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _pushUrl(ListQuery q) {
    final params = q.toQueryParameters();
    final uri =
        Uri(path: '/orders', queryParameters: params.isEmpty ? null : params);
    context.go(uri.toString());
  }

  void _apply({
    String? search,
    String? status,
    String? mechanicId,
    bool? sortAsc,
    int? page,
    int? size,
  }) {
    final n = context.read<WorkOrderListNotifier>();
    final next = n.query.copyWith(
      search: search ?? n.query.search,
      status: status == '' ? null : (status ?? n.query.status),
      mechanicId:
          mechanicId == '' ? null : (mechanicId ?? n.query.mechanicId),
      sortAscending: sortAsc ?? n.query.sortAscending,
      page: page,
      size: size,
    );
    n.applyQuery(next);
    _pushUrl(next);
  }

  @override
  Widget build(BuildContext context) {
    final n = context.watch<WorkOrderListNotifier>();
    final auth = context.watch<AuthNotifier>();
    final compact = isCompact(context);
    final fmt = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');

    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          if (auth.isAnyRole([Role.mechanic, Role.manager]))
            IconButton(
              tooltip: 'Новый заказ',
              icon: const Icon(Icons.add),
              onPressed: () => context.go('/orders/new'),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: compact ? double.infinity : 240,
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          labelText: 'Поиск (ID, номер, марка)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (v) {
                          _debounce?.cancel();
                          _debounce =
                              Timer(const Duration(milliseconds: 350), () {
                            _apply(search: v, page: 1);
                          });
                        },
                      ),
                    ),
                    DropdownButton<String?>(
                      value: _status,
                      hint: const Text('Статус'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Все статусы')),
                        ...WorkOrderStatus.values.map(
                          (s) => DropdownMenuItem(
                            value: s.name,
                            child: Text(s.name),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        setState(() => _status = v);
                        _apply(status: v ?? '', page: 1);
                      },
                    ),
                    if (!auth.isRole(Role.mechanic))
                      DropdownButton<String?>(
                        value: _mechanics.any((m) => m.id == _mechanicId)
                            ? _mechanicId
                            : null,
                        hint: const Text('Механик'),
                        items: [
                          const DropdownMenuItem(
                              value: null, child: Text('Все механики')),
                          ..._mechanics.map(
                            (m) => DropdownMenuItem(
                              value: m.id,
                              child: Text(m.fullName),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          setState(() => _mechanicId = v);
                          _apply(mechanicId: v ?? '', page: 1);
                        },
                      ),
                    DropdownButton<bool>(
                      value: _sortAsc,
                      items: const [
                        DropdownMenuItem(
                            value: false, child: Text('Сначала новые')),
                        DropdownMenuItem(
                            value: true, child: Text('Сначала старые')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _sortAsc = v);
                        _apply(sortAsc: v, page: 1);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: LoadStateView(
                    status: n.status,
                    error: n.error,
                    isEmpty: n.result.items.isEmpty,
                    emptyMessage: 'Заказов не найдено',
                    onRetry: n.load,
                    child: compact
                        ? ListView.builder(
                            itemCount: n.result.items.length,
                            itemBuilder: (_, i) {
                              final o = n.result.items[i];
                              return Card(
                                child: ListTile(
                                  title: Text('Заказ ${o.id}'),
                                  subtitle: Text(
                                    '${o.status.name} · ${fmt.format(o.total)}',
                                  ),
                                  onTap: () => context.go('/orders/${o.id}'),
                                ),
                              );
                            },
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('ID')),
                                DataColumn(label: Text('Статус')),
                                DataColumn(label: Text('Позиций')),
                                DataColumn(label: Text('Сумма')),
                                DataColumn(label: Text('Скидка %')),
                                DataColumn(label: Text('Действия')),
                              ],
                              rows: [
                                for (final o in n.result.items)
                                  DataRow(cells: [
                                    DataCell(Text(o.id)),
                                    DataCell(Text(o.status.name)),
                                    DataCell(Text('${o.lines.length}')),
                                    DataCell(Text(fmt.format(o.total))),
                                    DataCell(Text('${o.discountPercent}%')),
                                    DataCell(IconButton(
                                      tooltip: 'Открыть',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          context.go('/orders/${o.id}'),
                                    )),
                                  ]),
                              ],
                            ),
                          ),
                  ),
                ),
                PaginationBar(
                  result: n.result,
                  onPage: (p) => _apply(page: p),
                  onSize: (s) => _apply(size: s, page: 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}