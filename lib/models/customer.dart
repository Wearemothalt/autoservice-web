class Customer {
  final String id;
  final String fullName;
  final String phone;
  final String email;
  final DateTime? deletedAt;

  const Customer({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
        id: '${j['id'] ?? ''}',
        fullName: j['fullName'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        email: j['email'] as String? ?? '',
        deletedAt: j['deletedAt'] == null
            ? null
            : DateTime.tryParse('${j['deletedAt']}'),
      );

  Customer copyWith({DateTime? deletedAt, bool clearDeleted = false}) =>
      Customer(
        id: id,
        fullName: fullName,
        phone: phone,
        email: email,
        deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
      );
}
