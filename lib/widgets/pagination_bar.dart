import 'package:flutter/material.dart';
import '../models/page_result.dart';

class PaginationBar extends StatelessWidget {
  final PageResult result;
  final ValueChanged<int> onPage;
  final ValueChanged<int> onSize;

  const PaginationBar({
    super.key,
    required this.result,
    required this.onPage,
    required this.onSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Всего: ${result.total}'),
          IconButton(
            onPressed: result.hasPrevious ? () => onPage(1) : null,
            icon: const Icon(Icons.first_page),
          ),
          IconButton(
            onPressed:
                result.hasPrevious ? () => onPage(result.page - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Text('${result.page} / ${result.totalPages}'),
          IconButton(
            onPressed: result.hasNext ? () => onPage(result.page + 1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
          IconButton(
            onPressed:
                result.hasNext ? () => onPage(result.totalPages) : null,
            icon: const Icon(Icons.last_page),
          ),
          DropdownButton<int>(
            value: result.size,
            items: const [10, 25, 50]
                .map((s) => DropdownMenuItem(value: s, child: Text('$s')))
                .toList(),
            onChanged: (v) {
              if (v != null) onSize(v);
            },
          ),
        ],
      ),
    );
  }
}
