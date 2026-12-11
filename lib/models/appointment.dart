class Appointment {
  final String id;
  final String vehicleId;
  final String bayId;
  final String customerId;
  final DateTime startsAt;
  final DateTime endsAt;
  final String status; // scheduled | done | cancelled
  final String? note;
  final DateTime? deletedAt;

  const Appointment({
    required this.id,
    required this.vehicleId,
    required this.bayId,
    required this.customerId,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    this.note,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'bayId': bayId,
        'customerId': customerId,
        'startsAt': startsAt.toIso8601String(),
        'endsAt': endsAt.toIso8601String(),
        'status': status,
        'note': note,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: '${j['id'] ?? ''}',
        vehicleId: '${j['vehicleId'] ?? ''}',
        bayId: '${j['bayId'] ?? ''}',
        customerId: '${j['customerId'] ?? ''}',
        startsAt: DateTime.tryParse('${j['startsAt']}') ?? DateTime.now(),
        endsAt: DateTime.tryParse('${j['endsAt']}') ?? DateTime.now(),
        status: j['status'] as String? ?? 'scheduled',
        note: j['note'] as String?,
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse('${j['deletedAt']}'),
      );
}
