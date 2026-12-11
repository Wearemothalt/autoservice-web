import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/customer.dart';
import '../models/list_query.dart';
import '../models/mechanic.dart';
import '../models/part.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';
import '../models/work_order.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/work_order_repository.dart';
import '../state/auth_notifier.dart';
import '../state/work_order_list_notifier.dart';

class OrderDetailScreen extends StatefulWidget {
  final String id;
  const OrderDetailScreen({super.key, required this.id});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _discountCtrl = TextEditingController(text: '0');

  bool _loading = true;
  bool _saving = false;
  String? _error;

  List<Customer> _customers = [];
  List<Vehicle> _vehicles = [];
  List<Mechanic> _mechanics = [];
  List<ServiceItem> _services = [];
  List<Part> _parts = [];

  String? _customerId;
  String? _vehicleId;
  String? _mechanicId;
  WorkOrderStatus _status = WorkOrderStatus.draft;
  List<WorkOrderLine> _lines = [];
  DateTime _createdAt = DateTime.now();

  bool get _isNew => widget.id == 'new';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cat = context.read<CatalogRepository>();
      final repo = context.read<WorkOrderRepository>();

      final results = await Future.wait([
        cat.customers(const ListQuery(size: 100)),
        cat.vehicles(const ListQuery(size: 100)),
        cat.allMechanics(),
        cat.allServices(),
        cat.allParts(),
      ]);

      _customers = (results[0] as dynamic).items as List<Customer>;
      _vehicles = (results[1] as dynamic).items as List<Vehicle>;
      _mechanics = results[2] as List<Mechanic>;
      _services = results[3] as List<ServiceItem>;
      _parts = results[4] as List<Part>;

      if (_isNew) {
        if (_customers.isNotEmpty) _customerId = _customers.first.id;
        final custVehicles =
            _vehicles.where((v) => v.customerId == _customerId).toList();
        if (custVehicles.isNotEmpty) {
          _vehicleId = custVehicles.first.id;
        } else if (_vehicles.isNotEmpty) {
          _vehicleId = _vehicles.first.id;
        }
        if (_mechanics.isNotEmpty) _mechanicId = _mechanics.first.id;
      } else {
        final o = await repo.findById(widget.id);
        if (o == null) {
          if (mounted) {
            setState(() {
              _loading = false;
              _error = 'Заказ не найден';
            });
          }
          return;
        }
        _customerId = o.customerId;
        _vehicleId = o.vehicleId;
        _mechanicId = o.mechanicId;
        _status = o.status;
        _lines = List.of(o.lines);
        _discountCtrl.text = o.discountPercent.toString();
        _createdAt = o.createdAt;
      }

      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '$e';
        });
      }
    }
  }

  void _toggleItem(String kind, String itemId, String title, double price) {
    setState(() {
      final idx =
          _lines.indexWhere((l) => l.kind == kind && l.itemId == itemId);
      if (idx >= 0) {
        _lines.removeAt(idx);
      } else {
        _lines.add(WorkOrderLine(
          id: '${kind}_$itemId',
          workOrderId: widget.id,
          kind: kind,
          itemId: itemId,
          title: title,
          quantity: 1,
          unitPrice: price,
        ));
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_customerId == null || _vehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите клиента и автомобиль')),
      );
      return;
    }
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Выберите хотя бы одну услугу или запчасть')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = context.read<WorkOrderRepository>();
      final discount =
          double.tryParse(_discountCtrl.text.replaceAll(',', '.')) ?? 0;
      final order = WorkOrder(
        id: _isNew ? '' : widget.id,
        vehicleId: _vehicleId!,
        customerId: _customerId!,
        mechanicId: _mechanicId,
        status: _status,
        lines: _lines,
        discountPercent: discount,
        createdAt: _createdAt,
      );
      if (_isNew) {
        await repo.create(order);
      } else {
        await repo.update(order);
      }
      if (!mounted) return;
      await context.read<WorkOrderListNotifier>().load();
      if (mounted) context.go('/orders');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');
    final auth = context.watch<AuthNotifier>();
    final canEdit = auth.isAnyRole([Role.mechanic, Role.manager]);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error!)),
      );
    }

    final discount =
        double.tryParse(_discountCtrl.text.replaceAll(',', '.')) ?? 0;
    final subtotal = _lines.fold(0.0, (s, l) => s + l.lineTotal);
    final total =
        (subtotal * (1 - discount / 100)).clamp(0, double.infinity);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Новый заказ-наряд' : 'Заказ ${widget.id}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/orders'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _customers.any((c) => c.id == _customerId)
                      ? _customerId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Клиент',
                    border: OutlineInputBorder(),
                  ),
                  items: _customers
                      .map((c) => DropdownMenuItem(
                          value: c.id, child: Text(c.fullName)))
                      .toList(),
                  validator: (v) => v == null ? 'Выберите клиента' : null,
                  onChanged: canEdit
                      ? (v) {
                          setState(() {
                            _customerId = v;
                            final vList = _vehicles
                                .where((x) => x.customerId == v)
                                .toList();
                            _vehicleId =
                                vList.isNotEmpty ? vList.first.id : null;
                          });
                        }
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('veh_$_vehicleId'),
                  initialValue: _vehicles.any((v) => v.id == _vehicleId)
                      ? _vehicleId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Автомобиль',
                    border: OutlineInputBorder(),
                  ),
                  items: _vehicles
                      .map((v) => DropdownMenuItem(
                          value: v.id, child: Text('${v.title} · ${v.plate}')))
                      .toList(),
                  validator: (v) => v == null ? 'Выберите автомобиль' : null,
                  onChanged: canEdit
                      ? (v) => setState(() => _vehicleId = v)
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _mechanics.any((m) => m.id == _mechanicId)
                      ? _mechanicId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Механик',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('Не назначен')),
                    ..._mechanics.map((m) => DropdownMenuItem(
                        value: m.id, child: Text(m.fullName))),
                  ],
                  onChanged: canEdit
                      ? (v) => setState(() => _mechanicId = v)
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<WorkOrderStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Статус',
                    border: OutlineInputBorder(),
                  ),
                  items: WorkOrderStatus.values
                      .map((s) =>
                          DropdownMenuItem(value: s, child: Text(s.name)))
                      .toList(),
                  onChanged: canEdit
                      ? (v) => setState(() => _status = v ?? _status)
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _discountCtrl,
                  enabled: canEdit,
                  decoration: const InputDecoration(
                    labelText: 'Скидка (%)',
                    border: OutlineInputBorder(),
                  ),
                  validator: V.combine([
                    V.required(),
                    V.number(min: 0, max: 100),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                const Divider(height: 32),
                Text('Услуги (множественный выбор)',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _services.map((s) {
                    final selected = _lines
                        .any((l) => l.kind == 'service' && l.itemId == s.id);
                    return FilterChip(
                      label: Text('${s.name} (${fmt.format(s.price)})'),
                      selected: selected,
                      onSelected: canEdit
                          ? (_) => _toggleItem('service', s.id, s.name, s.price)
                          : null,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text('Запчасти (множественный выбор)',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _parts.map((p) {
                    final selected = _lines
                        .any((l) => l.kind == 'part' && l.itemId == p.id);
                    return FilterChip(
                      label: Text('${p.name} (${fmt.format(p.price)})'),
                      selected: selected,
                      onSelected: canEdit
                          ? (_) => _toggleItem('part', p.id, p.name, p.price)
                          : null,
                    );
                  }).toList(),
                ),
                const Divider(height: 32),
                ListTile(
                  title: const Text('Подытог'),
                  trailing: Text(fmt.format(subtotal)),
                ),
                ListTile(
                  title: Text('Итого со скидкой',
                      style: Theme.of(context).textTheme.titleMedium),
                  trailing: Text(
                    fmt.format(total),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (canEdit) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Сохранение...' : 'Сохранить заказ'),
                  ),
                ],
                if (!_isNew && auth.isRole(Role.manager)) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () async {
                      await context
                          .read<WorkOrderRepository>()
                          .softDelete(widget.id);
                      if (!context.mounted) return;
                      await context.read<WorkOrderListNotifier>().load();
                      if (context.mounted) context.go('/orders');
                    },
                    child: const Text('Удалить заказ'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}