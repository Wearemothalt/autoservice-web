import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/api_exceptions.dart';
import '../core/validators.dart';
import '../models/appointment.dart';
import '../models/bay.dart';
import '../models/customer.dart';
import '../models/list_query.dart';
import '../models/vehicle.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/catalog_repository.dart';
import '../state/auth_notifier.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthNotifier>();
      var q = const ListQuery(
          size: 50, sortField: 'startsAt', sortAscending: true);
      if (auth.user?.customerId != null && auth.user!.customerId!.isNotEmpty) {
        q = q.copyWith(customerId: auth.user!.customerId);
      }
      final page = await context.read<AppointmentRepository>().find(q);
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _openForm([Appointment? existing]) async {
    final auth = context.read<AuthNotifier>();
    final cat = context.read<CatalogRepository>();
    final repo = context.read<AppointmentRepository>();

    final bays = await cat.allBays();
    final vehiclesPage = await cat.vehicles(const ListQuery(size: 100));
    final customersPage = await cat.customers(const ListQuery(size: 100));
    if (!mounted) return;

    final vehicles = vehiclesPage.items;
    final customers = customersPage.items;
    if (bays.isEmpty || vehicles.isEmpty || customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Сначала добавьте боксы, клиентов и автомобили')),
      );
      return;
    }

    String bayId = existing?.bayId ?? bays.first.id;
    String vehicleId = existing?.vehicleId ?? vehicles.first.id;
    String customerId = existing?.customerId ??
        ((auth.user?.customerId != null && auth.user!.customerId!.isNotEmpty)
            ? auth.user!.customerId!
            : customers.first.id);
    String status = existing?.status ?? 'scheduled';
    DateTime start =
        existing?.startsAt ?? DateTime.now().add(const Duration(days: 1));
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(existing == null
              ? 'Новая запись на пост'
              : 'Редактировать запись'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: customers.any((c) => c.id == customerId)
                        ? customerId
                        : customers.first.id,
                    decoration: const InputDecoration(labelText: 'Клиент'),
                    items: customers
                        .map((Customer c) => DropdownMenuItem(
                            value: c.id, child: Text(c.fullName)))
                        .toList(),
                    onChanged: (v) => setDlgState(() => customerId = v!),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: vehicles.any((v) => v.id == vehicleId)
                        ? vehicleId
                        : vehicles.first.id,
                    decoration: const InputDecoration(labelText: 'Автомобиль'),
                    items: vehicles
                        .map((Vehicle v) => DropdownMenuItem(
                            value: v.id,
                            child: Text('${v.title} (${v.plate})')))
                        .toList(),
                    onChanged: (v) => setDlgState(() => vehicleId = v!),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: bays.any((b) => b.id == bayId)
                        ? bayId
                        : bays.first.id,
                    decoration: const InputDecoration(labelText: 'Пост (бокс)'),
                    items: bays
                        .map((Bay b) =>
                            DropdownMenuItem(value: b.id, child: Text(b.name)))
                        .toList(),
                    onChanged: (v) => setDlgState(() => bayId = v!),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Статус'),
                    items: const [
                      DropdownMenuItem(
                          value: 'scheduled', child: Text('Запланировано')),
                      DropdownMenuItem(value: 'done', child: Text('Выполнено')),
                      DropdownMenuItem(
                          value: 'cancelled', child: Text('Отменено')),
                    ],
                    onChanged: (v) => setDlgState(() => status = v!),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                        'Дата: ${DateFormat('dd.MM.yyyy HH:mm').format(start)}'),
                    trailing: TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: start,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (d != null) {
                          setDlgState(() {
                            start = DateTime(d.year, d.month, d.day, start.hour,
                                start.minute);
                          });
                        }
                      },
                      child: const Text('Выбрать'),
                    ),
                  ),
                  TextFormField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(labelText: 'Примечание'),
                    validator: V.length(max: 200),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  final item = Appointment(
                    id: existing?.id ?? '',
                    vehicleId: vehicleId,
                    bayId: bayId,
                    customerId: customerId,
                    startsAt: start,
                    endsAt: start.add(const Duration(hours: 1)),
                    status: status,
                    note: noteCtrl.text.trim(),
                  );
                  if (existing == null) {
                    await repo.create(item);
                  } else {
                    await repo.update(item);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _load();
                } on ApiException catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(e.message)));
                  }
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd.MM.yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          IconButton(
            tooltip: 'Записаться на пост',
            icon: const Icon(Icons.add),
            onPressed: () => _openForm(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!),
                          FilledButton(
                              onPressed: _load, child: const Text('Повторить')),
                        ],
                      ),
                    )
                  : _items.isEmpty
                      ? const Center(child: Text('Нет записей'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final a = _items[i];
                            return Card(
                              child: ListTile(
                                title: Text(
                                    '${df.format(a.startsAt)} → ${df.format(a.endsAt)}'),
                                subtitle: Text(
                                    'Пост ${a.bayId} · ${a.status}${a.note != null && a.note!.isNotEmpty ? ' · ${a.note}' : ''}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Редактировать',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _openForm(a),
                                    ),
                                    IconButton(
                                      tooltip: 'Отменить',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        await context
                                            .read<AppointmentRepository>()
                                            .softDelete(a.id);
                                        await _load();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ),
    );
  }
}