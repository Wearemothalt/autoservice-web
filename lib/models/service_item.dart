class ServiceItem {
  final String id;
  final String name;
  final double price;
  final int durationMin;
  final DateTime? deletedAt;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.price,
    required this.durationMin,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'durationMin': durationMin,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory ServiceItem.fromJson(Map<String, dynamic> j) => ServiceItem(
        id: '${j['id'] ?? ''}',
        name: j['name'] as String? ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        durationMin: j['durationMin'] as int? ?? 60,
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse('${j['deletedAt']}'),
      );
}
