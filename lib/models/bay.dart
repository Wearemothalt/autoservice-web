class Bay {
  final String id;
  final String name;
  final String type;
  final bool isActive;

  const Bay({
    required this.id,
    required this.name,
    this.type = 'Подъёмник',
    this.isActive = true,
  });

  factory Bay.fromJson(Map<String, dynamic> j) => Bay(
        id: j['id'] as String,
        name: j['name'] as String,
        type: j['type'] as String? ?? 'Подъёмник',
        isActive: j['isActive'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'isActive': isActive,
      };
}