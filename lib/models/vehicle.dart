class Vehicle {
  final String id;
  final String customerId;
  final String vin;
  final String make;
  final String model;
  final int year;
  final String plate;
  final DateTime? deletedAt;

  const Vehicle({
    required this.id,
    required this.customerId,
    required this.vin,
    required this.make,
    required this.model,
    required this.year,
    required this.plate,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;
  String get title => '$make $model ($year)';

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'vin': vin,
        'make': make,
        'model': model,
        'year': year,
        'plate': plate,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Vehicle.fromJson(Map<String, dynamic> j) => Vehicle(
        id: '${j['id'] ?? ''}',
        customerId: '${j['customerId'] ?? j['customer'] ?? ''}',
        vin: j['vin'] as String? ?? '',
        make: j['make'] as String? ?? '',
        model: j['model'] as String? ?? '',
        year: j['year'] as int? ?? 0,
        plate: j['plate'] as String? ?? '',
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse('${j['deletedAt']}'),
      );
}
