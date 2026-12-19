import 'package:flutter/material.dart';

import '../data/table_layout.dart';
import '../models/periodic_element.dart';
import '../repositories/element_repository.dart';
import 'element_tile.dart';

/// خود جدول تناوبی (۱۸ ستون + ردیف‌های لانتانید و اکتینید).
class PeriodicTable extends StatelessWidget {
  const PeriodicTable({super.key, required this.repository, required this.onSelect});

  final ElementRepository repository;
  final ValueChanged<PeriodicElement> onSelect;

  static const double cellWidth = 68;
  static const double cellHeight = 92;
  static const double gapHeight = 16;
  static double get width => kColumns * cellWidth;

  Widget? _cell(int? n) {
    final element = n == null ? null : repository.byNumber(n);
    if (element == null) return null;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: ElementTile(element: element, onTap: () => onSelect(element)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in kTableLayout)
            if (row == null)
              const SizedBox(height: gapHeight)
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final n in row)
                    SizedBox(
                      width: cellWidth,
                      height: cellHeight,
                      child: _cell(n),
                    ),
                ],
              ),
        ],
      ),
    );
  }
}
