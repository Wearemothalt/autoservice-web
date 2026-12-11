class ListQuery {
  final String search;
  final String? status;
  final String? customerId;
  final String? mechanicId;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const ListQuery({
    this.search = '',
    this.status,
    this.customerId,
    this.mechanicId,
    this.sortField = 'createdAt',
    this.sortAscending = false,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  ListQuery copyWith({
    String? search,
    Object? status = _u,
    Object? customerId = _u,
    Object? mechanicId = _u,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) =>
      ListQuery(
        search: search ?? this.search,
        status: status == _u ? this.status : status as String?,
        customerId: customerId == _u ? this.customerId : customerId as String?,
        mechanicId: mechanicId == _u ? this.mechanicId : mechanicId as String?,
        sortField: sortField ?? this.sortField,
        sortAscending: sortAscending ?? this.sortAscending,
        page: page ?? 1,
        size: size ?? this.size,
        includeDeleted: includeDeleted ?? this.includeDeleted,
      );

  static const _u = Object();

  Map<String, String> toQueryParameters() {
    final m = <String, String>{};
    if (search.isNotEmpty) m['search'] = search;
    if (status != null) m['status'] = status!;
    if (customerId != null) m['customerId'] = customerId!;
    if (mechanicId != null) m['mechanicId'] = mechanicId!;
    m['sort'] = sortAscending ? sortField : '$sortField,desc';
    if (page != 1) m['page'] = '$page';
    if (size != 10) m['size'] = '$size';
    if (includeDeleted) m['includeDeleted'] = '1';
    return m;
  }

  factory ListQuery.fromQueryParameters(Map<String, String> q) {
    final sortRaw = q['sort'] ?? 'createdAt,desc';
    final parts = sortRaw.split(',');
    return ListQuery(
      search: q['search'] ?? '',
      status: q['status'],
      customerId: q['customerId'],
      mechanicId: q['mechanicId'],
      sortField: parts.first,
      sortAscending: parts.length < 2 || parts[1] != 'desc',
      page: int.tryParse(q['page'] ?? '') ?? 1,
      size: int.tryParse(q['size'] ?? '') ?? 10,
      includeDeleted: q['includeDeleted'] == '1',
    );
  }
}
