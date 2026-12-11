enum WorkOrderStatus { draft, inProgress, done, cancelled }

class WorkOrderLine {
  final String id;
  final String workOrderId;
  final String kind; // service | part
  final String itemId;
  final String title;
  final int quantity;
  final double unitPrice;

  const WorkOrderLine({
    required this.id,
    required this.workOrderId,
    required this.kind,
    required this.itemId,
    required this.title,
    required this.quantity,
    required this.unitPrice,
  });

  double get lineTotal => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
        'id': id,
        'workOrderId': workOrderId,
        'kind': kind,
        'itemId': itemId,
        'title': title,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory WorkOrderLine.fromJson(Map<String, dynamic> j) => WorkOrderLine(
        id: '${j['id'] ?? ''}',
        workOrderId: '${j['workOrderId'] ?? ''}',
        kind: j['kind'] as String? ?? 'service',
        itemId: '${j['itemId'] ?? ''}',
        title: j['title'] as String? ?? '',
        quantity: j['quantity'] as int? ?? 1,
        unitPrice: (j['unitPrice'] as num?)?.toDouble() ?? 0,
      );
}

class WorkOrder {
  final String id;
  final String vehicleId;
  final String customerId;
  final String? mechanicId;
  final WorkOrderStatus status;
  final List<WorkOrderLine> lines;
  final double discountPercent;
  final DateTime? deletedAt;
  final DateTime createdAt;

  const WorkOrder({
    required this.id,
    required this.vehicleId,
    required this.customerId,
    this.mechanicId,
    required this.status,
    required this.lines,
    this.discountPercent = 0,
    this.deletedAt,
    required this.createdAt,
  });

  bool get isDeleted => deletedAt != null;

  /// Изюминка: расчёт стоимости с учётом скидки.
  double get subtotal =>
      lines.fold(0.0, (s, l) => s + l.lineTotal);

  double get total =>
      (subtotal * (1 - discountPercent / 100)).clamp(0, double.infinity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'customerId': customerId,
        'mechanicId': mechanicId,
        'status': status.name,
        'lines': lines.map((e) => e.toJson()).toList(),
        'discountPercent': discountPercent,
        'deletedAt': deletedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory WorkOrder.fromJson(Map<String, dynamic> j) {
    final st = j['status'] as String? ?? 'draft';
    final status = WorkOrderStatus.values.firstWhere(
      (e) => e.name == st,
      orElse: () => WorkOrderStatus.draft,
    );
    final rawLines = j['lines'] as List? ?? [];
    return WorkOrder(
      id: '${j['id'] ?? ''}',
      vehicleId: '${j['vehicleId'] ?? ''}',
      customerId: '${j['customerId'] ?? ''}',
      mechanicId: j['mechanicId']?.toString(),
      status: status,
      lines: rawLines
          .whereType<Map>()
          .map((e) => WorkOrderLine.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      discountPercent: (j['discountPercent'] as num?)?.toDouble() ?? 0,
      deletedAt: j['deletedAt'] == null
          ? null
          : DateTime.tryParse('${j['deletedAt']}'),
      createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
    );
  }
}

/// 1:1 к заказ-наряду
class Payment {
  final String id;
  final String workOrderId;
  final double amount;
  final String method; // cash | card
  final DateTime paidAt;

  const Payment({
    required this.id,
    required this.workOrderId,
    required this.amount,
    required this.method,
    required this.paidAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'workOrderId': workOrderId,
        'amount': amount,
        'method': method,
        'paidAt': paidAt.toIso8601String(),
      };

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: '${j['id'] ?? ''}',
        workOrderId: '${j['workOrderId'] ?? ''}',
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
        method: j['method'] as String? ?? 'cash',
        paidAt: DateTime.tryParse('${j['paidAt']}') ?? DateTime.now(),
      );
}
