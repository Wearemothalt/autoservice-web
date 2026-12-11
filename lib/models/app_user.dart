enum Role {
  client(1, 'Клиент'),
  mechanic(2, 'Механик'),
  manager(3, 'Менеджер');

  final int level;
  final String label;
  const Role(this.level, this.label);

  static Role fromString(String? v) => switch (v?.toLowerCase()) {
        'manager' || 'admin' || 'менеджер' => Role.manager,
        'mechanic' || 'механик' => Role.mechanic,
        _ => Role.client,
      };
}

class AppUser {
  final String id;
  final String email;
  final String displayName;
  final Role role;
  final String? customerId;
  final String? mechanicId;

  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    this.customerId,
    this.mechanicId,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: '${j['id'] ?? ''}',
        email: j['email'] as String? ?? '',
        displayName: j['name'] as String? ??
            j['displayName'] as String? ??
            j['email'] as String? ??
            '',
        role: Role.fromString(j['role'] as String?),
        customerId: j['customerId']?.toString(),
        mechanicId: j['mechanicId']?.toString(),
      );
}
