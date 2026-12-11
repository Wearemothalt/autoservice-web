class Mechanic {
  final String id;
  final String fullName;
  final String specialty;
  final double hourlyRate;
  final DateTime? deletedAt;

  const Mechanic({
    required this.id,
    required this.fullName,
    required this.specialty,
    required this.hourlyRate,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'specialty': specialty,
        'hourlyRate': hourlyRate,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Mechanic.fromJson(Map<String, dynamic> j) => Mechanic(
        id: '${j['id'] ?? ''}',
        fullName: j['fullName'] as String? ?? '',
        specialty: j['specialty'] as String? ?? '',
        hourlyRate: (j['hourlyRate'] as num?)?.toDouble() ?? 0,
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse('${j['deletedAt']}'),
      );
}
