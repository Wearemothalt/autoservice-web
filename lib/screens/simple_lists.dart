import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../models/bay.dart';
import '../models/customer.dart';
import '../models/list_query.dart';
import '../models/mechanic.dart';
import '../models/part.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';
import '../models/work_order.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/work_order_repository.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  List<Vehicle> _items = [];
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
      final page = await context
          .read<CatalogRepository>()
          .vehicles(const ListQuery(size: 100));
      if (mounted) {
        setState(() {
          _items = page.items;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _openForm([Vehicle? v]) async {
    final cat = context.read<CatalogRepository>();
    final customers = (await cat.customers(const ListQuery(size: 100))).items;
    if (!mounted) return;
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала создайте хотя бы одного клиента')),
      );
      return;
    }

    String customerId = v?.customerId ?? customers.first.id;
    final makeCtrl = TextEditingController(text: v?.make ?? '');
    final modelCtrl = TextEditingController(text: v?.model ?? '');
    final yearCtrl =
        TextEditingController(text: v != null ? '${v.year}' : '2020');
    final plateCtrl = TextEditingController(text: v?.plate ?? '');
    final vinCtrl = TextEditingController(text: v?.vin ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(v == null ? 'Новый автомобиль' : 'Редактировать авто'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                        DropdownButtonFormField<String>(
                      initialValue: customers.any((c) => c.id == customerId)
                          ? customerId
                          : customers.first.id,
                      decoration: const InputDecoration(labelText: 'Владелец'),
                      items: customers
                          .map((c) => DropdownMenuItem(
                              value: c.id, child: Text(c.fullName)))
                          .toList(),
                      onChanged: (val) => setDlg(() => customerId = val!),
                    ),
                    TextFormField(
                      controller: makeCtrl,
                      decoration: const InputDecoration(labelText: 'Марка'),
                      validator: V.combine([V.required(), V.length(min: 2)]),
                    ),
                    TextFormField(
                      controller: modelCtrl,
                      decoration: const InputDecoration(labelText: 'Модель'),
                      validator: V.combine([V.required(), V.length(min: 1)]),
                    ),
                    TextFormField(
                      controller: yearCtrl,
                      decoration: const InputDecoration(labelText: 'Год выпуска'),
                      validator: V.combine(
                          [V.required(), V.integer(min: 1950, max: 2027)]),
                    ),
                    TextFormField(
                      controller: plateCtrl,
                      decoration: const InputDecoration(labelText: 'Госномер'),
                      validator: V.combine([V.required(), V.length(min: 4)]),
                    ),
                    TextFormField(
                      controller: vinCtrl,
                      decoration:
                          const InputDecoration(labelText: 'VIN (17 символов)'),
                      validator: V.combine([V.required(), V.vin()]),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Отмена')),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final data = {
                  'customerId': customerId,
                  'make': makeCtrl.text.trim(),
                  'model': modelCtrl.text.trim(),
                  'year': int.parse(yearCtrl.text.trim()),
                  'plate': plateCtrl.text.trim().toUpperCase(),
                  'vin': vinCtrl.text.trim().toUpperCase(),
                };
                if (v == null) {
                  await cat.createRecord('vehicles', data);
                } else {
                  await cat.updateRecord('vehicles', v.id, data);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                await _load();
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
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          IconButton(
            tooltip: 'Добавить авто',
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
                  ? Center(child: Text(_error!))
                  : _items.isEmpty
                      ? const Center(child: Text('Нет автомобилей'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final v = _items[i];
                            return Card(
                              child: ListTile(
                                title: Text(v.title),
                                subtitle: Text('${v.plate} · VIN ${v.vin}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Изменить',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _openForm(v),
                                    ),
                                    IconButton(
                                      tooltip: 'Удалить',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        await context
                                            .read<CatalogRepository>()
                                            .deleteRecord('vehicles', v.id);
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

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _items = [];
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
      final page = await context
          .read<CatalogRepository>()
          .customers(const ListQuery(size: 100));
      if (mounted) {
        setState(() {
          _items = page.items;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _openForm([Customer? c]) async {
    final cat = context.read<CatalogRepository>();
    final nameCtrl = TextEditingController(text: c?.fullName ?? '');
    final phoneCtrl = TextEditingController(text: c?.phone ?? '');
    final emailCtrl = TextEditingController(text: c?.email ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c == null ? 'Новый клиент' : 'Редактировать клиента'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'ФИО'),
                  validator: V.combine([V.required(), V.length(min: 3)]),
                ),
                TextFormField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Телефон'),
                  validator: V.combine([V.required(), V.phone()]),
                ),
                TextFormField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: V.combine([V.required(), V.email()]),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = {
                'fullName': nameCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
              };
              if (c == null) {
                await cat.createRecord('customers', data);
              } else {
                await cat.updateRecord('customers', c.id, data);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              await _load();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          IconButton(
            tooltip: 'Добавить клиента',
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
                  ? Center(child: Text(_error!))
                  : _items.isEmpty
                      ? const Center(child: Text('Нет клиентов'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final c = _items[i];
                            return Card(
                              child: ListTile(
                                title: Text(c.fullName),
                                subtitle: Text('${c.phone} · ${c.email}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Изменить',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _openForm(c),
                                    ),
                                    IconButton(
                                      tooltip: 'Удалить',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        await context
                                            .read<CatalogRepository>()
                                            .deleteRecord('customers', c.id);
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

class MechanicsScreen extends StatefulWidget {
  const MechanicsScreen({super.key});

  @override
  State<MechanicsScreen> createState() => _MechanicsScreenState();
}

class _MechanicsScreenState extends State<MechanicsScreen> {
  List<Mechanic> _items = [];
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
      final list = await context.read<CatalogRepository>().allMechanics();
      if (mounted) {
        setState(() {
          _items = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _openForm([Mechanic? m]) async {
    final cat = context.read<CatalogRepository>();
    final nameCtrl = TextEditingController(text: m?.fullName ?? '');
    final specCtrl = TextEditingController(text: m?.specialty ?? '');
    final rateCtrl =
        TextEditingController(text: m != null ? '${m.hourlyRate}' : '1500');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(m == null ? 'Новый механик' : 'Редактировать механика'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'ФИО'),
                  validator: V.combine([V.required(), V.length(min: 3)]),
                ),
                TextFormField(
                  controller: specCtrl,
                  decoration: const InputDecoration(labelText: 'Специализация'),
                  validator: V.required(),
                ),
                TextFormField(
                  controller: rateCtrl,
                  decoration: const InputDecoration(labelText: 'Ставка (₽/ч)'),
                  validator: V.combine([V.required(), V.number(min: 100)]),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = {
                'fullName': nameCtrl.text.trim(),
                'specialty': specCtrl.text.trim(),
                'hourlyRate':
                    double.parse(rateCtrl.text.trim().replaceAll(',', '.')),
              };
              if (m == null) {
                await cat.createRecord('mechanics', data);
              } else {
                await cat.updateRecord('mechanics', m.id, data);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              await _load();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          IconButton(
            tooltip: 'Добавить механика',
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
                  ? Center(child: Text(_error!))
                  : _items.isEmpty
                      ? const Center(child: Text('Нет механиков'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final m = _items[i];
                            return Card(
                              child: ListTile(
                                title: Text(m.fullName),
                                subtitle: Text(m.specialty),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${m.hourlyRate} ₽/ч'),
                                    IconButton(
                                      tooltip: 'Изменить',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _openForm(m),
                                    ),
                                    IconButton(
                                      tooltip: 'Удалить',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        await context
                                            .read<CatalogRepository>()
                                            .deleteRecord('mechanics', m.id);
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

class BaysScreen extends StatefulWidget {
  const BaysScreen({super.key});

  @override
  State<BaysScreen> createState() => _BaysScreenState();
}

class _BaysScreenState extends State<BaysScreen> {
  List<Bay> _items = [];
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
      final list = await context.read<CatalogRepository>().allBays();
      if (mounted) {
        setState(() {
          _items = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _openForm([Bay? b]) async {
    final cat = context.read<CatalogRepository>();
    final nameCtrl = TextEditingController(text: b?.name ?? '');
    final typeCtrl = TextEditingController(text: b?.type ?? 'Подъёмник');
    bool isActive = b?.isActive ?? true;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(b == null ? 'Новый пост' : 'Редактировать пост'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Название поста'),
                    validator: V.required(),
                  ),
                  TextFormField(
                    controller: typeCtrl,
                    decoration: const InputDecoration(labelText: 'Тип'),
                    validator: V.required(),
                  ),
                  SwitchListTile(
                    title: const Text('Активен'),
                    value: isActive,
                    onChanged: (v) => setDlg(() => isActive = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Отмена')),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final data = {
                  'name': nameCtrl.text.trim(),
                  'type': typeCtrl.text.trim(),
                  'isActive': isActive,
                };
                if (b == null) {
                  await cat.createRecord('bays', data);
                } else {
                  await cat.updateRecord('bays', b.id, data);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                await _load();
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
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          IconButton(
            tooltip: 'Добавить пост',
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
                  ? Center(child: Text(_error!))
                  : _items.isEmpty
                      ? const Center(child: Text('Нет постов'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final b = _items[i];
                            return Card(
                              child: ListTile(
                                title: Text(b.name),
                                subtitle: Text(
                                    '${b.type} · ${b.isActive ? 'Активен' : 'Закрыт'}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Изменить',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _openForm(b),
                                    ),
                                    IconButton(
                                      tooltip: 'Удалить',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        await context
                                            .read<CatalogRepository>()
                                            .deleteRecord('bays', b.id);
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

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<ServiceItem> _services = [];
  List<Part> _parts = [];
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
      final cat = context.read<CatalogRepository>();
      final res = await Future.wait([cat.allServices(), cat.allParts()]);
      if (mounted) {
        setState(() {
          _services = res[0] as List<ServiceItem>;
          _parts = res[1] as List<Part>;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _openServiceForm([ServiceItem? s]) async {
    final cat = context.read<CatalogRepository>();
    final nameCtrl = TextEditingController(text: s?.name ?? '');
    final priceCtrl =
        TextEditingController(text: s != null ? '${s.price}' : '1000');
    final durCtrl =
        TextEditingController(text: s != null ? '${s.durationMin}' : '60');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s == null ? 'Новая услуга' : 'Редактировать услугу'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Название'),
                  validator: V.required(),
                ),
                TextFormField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(labelText: 'Цена (₽)'),
                  validator: V.combine([V.required(), V.number(min: 0)]),
                ),
                TextFormField(
                  controller: durCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Длительность (мин)'),
                  validator: V.combine([V.required(), V.integer(min: 5)]),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = {
                'name': nameCtrl.text.trim(),
                'price':
                    double.parse(priceCtrl.text.trim().replaceAll(',', '.')),
                'durationMin': int.parse(durCtrl.text.trim()),
              };
              if (s == null) {
                await cat.createRecord('services', data);
              } else {
                await cat.updateRecord('services', s.id, data);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              await _load();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<void> _openPartForm([Part? p]) async {
    final cat = context.read<CatalogRepository>();
    final skuCtrl = TextEditingController(text: p?.sku ?? '');
    final nameCtrl = TextEditingController(text: p?.name ?? '');
    final priceCtrl =
        TextEditingController(text: p != null ? '${p.price}' : '500');
    final stockCtrl =
        TextEditingController(text: p != null ? '${p.stock}' : '10');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(p == null ? 'Новая запчасть' : 'Редактировать запчасть'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: skuCtrl,
                  decoration: const InputDecoration(labelText: 'Артикул (SKU)'),
                  validator: V.required(),
                ),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Наименование'),
                  validator: V.required(),
                ),
                TextFormField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(labelText: 'Цена (₽)'),
                  validator: V.combine([V.required(), V.number(min: 0)]),
                ),
                TextFormField(
                  controller: stockCtrl,
                  decoration: const InputDecoration(labelText: 'Остаток (шт)'),
                  validator: V.combine([V.required(), V.integer(min: 0)]),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = {
                'sku': skuCtrl.text.trim(),
                'name': nameCtrl.text.trim(),
                'price':
                    double.parse(priceCtrl.text.trim().replaceAll(',', '.')),
                'stock': int.parse(stockCtrl.text.trim()),
              };
              if (p == null) {
                await cat.createRecord('parts', data);
              } else {
                await cat.updateRecord('parts', p.id, data);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              await _load();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openServiceForm(),
            icon: const Icon(Icons.add),
            label: const Text('Услуга'),
          ),
          TextButton.icon(
            onPressed: () => _openPartForm(),
            icon: const Icon(Icons.add),
            label: const Text('Запчасть'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text(_error!))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const ListTile(
                          title: Text('Услуги',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        for (final s in _services)
                          Card(
                            child: ListTile(
                              title: Text(s.name),
                              subtitle: Text('${s.durationMin} мин'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${s.price} ₽'),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _openServiceForm(s),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () async {
                                      await context
                                          .read<CatalogRepository>()
                                          .deleteRecord('services', s.id);
                                      await _load();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        const ListTile(
                          title: Text('Запчасти',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        for (final p in _parts)
                          Card(
                            child: ListTile(
                              title: Text(p.name),
                              subtitle: Text('${p.sku} · ост. ${p.stock} шт'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${p.price} ₽'),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _openPartForm(p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () async {
                                      await context
                                          .read<CatalogRepository>()
                                          .deleteRecord('parts', p.id);
                                      await _load();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
        ),
      ),
    );
  }
}

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');
    return Scaffold(
      appBar: AppBar(
        title: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
      ),
      body: FutureBuilder(
        future: context
            .read<WorkOrderRepository>()
            .find(const ListQuery(size: 100, includeDeleted: false)),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!.items;
          final total = items.fold<double>(0, (s, o) => s + o.total);
          final byStatus = <WorkOrderStatus, int>{};
          for (final o in items) {
            byStatus[o.status] = (byStatus[o.status] ?? 0) + 1;
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text('Отчёт по заказ-нарядам',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  Text('Всего заказов: ${items.length}'),
                  Text('Сумма итого: ${fmt.format(total)}'),
                  const Divider(height: 32),
                  for (final e in byStatus.entries)
                    ListTile(
                      title: Text(e.key.name),
                      trailing: Text('${e.value}'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}