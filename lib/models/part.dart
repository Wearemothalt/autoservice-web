class Part {
  final String id;
  final String sku;
  final String name;
  final double price;
  final int stock;
  final DateTime? deletedAt;

  const Part({
    required this.id,
    required this.sku,
    required this.name,
    required this.price,
    required this.stock,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'name': name,
        'price': price,
        'stock': stock,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Part.fromJson(Map<String, dynamic> j) => Part(
        id: '${j['id'] ?? ''}',
        sku: j['sku'] as String? ?? '',
        name: j['name'] as String? ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        stock: j['stock'] as int? ?? 0,
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse('${j['deletedAt']}'),
      );
}
