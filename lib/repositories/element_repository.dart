import 'dart:convert';

import 'package:flutter/services.dart';

import '../logic/electron_config.dart';
import '../models/isotope.dart';
import '../models/periodic_element.dart';

/// داده عناصر از assets/data/elements.json (خروجی کامل دیتابیس Django).
class ElementRepository {
  ElementRepository._(this.elements) : _byNumber = {for (final e in elements) e.number: e};

  static const assetPath = 'assets/data/elements.json';

  final List<PeriodicElement> elements;
  final Map<int, PeriodicElement> _byNumber;

  PeriodicElement? byNumber(int n) => _byNumber[n];

  static Future<ElementRepository> load([AssetBundle? bundle]) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return ElementRepository.parse(raw);
  }

  factory ElementRepository.parse(String raw) {
    final list = jsonDecode(raw) as List;
    final elements = <PeriodicElement>[];
    for (final item in list.whereType<Map>()) {
      final number = (item['id'] as num).toInt();
      final isotopes = item['isotopes'];
      elements.add(PeriodicElement(
        number: number,
        symbol: '${item['symbol']}',
        name: '${item['name']}',
        persianName: '${item['persian_name']}',
        mass: '${item['atomic_mass']}',
        // بلوک (s/p/d/f) از آخرین زیرلایه آرایش الکترونی به‌دست میاد، مثل Category قبلی
        block: Block.values.byName(electronConfiguration(number).last.type),
        isotopes: isotopes is List ? isotopes.whereType<Map>().map(Isotope.fromJson).toList() : const [],
      ));
    }
    elements.sort((a, b) => a.number.compareTo(b.number));
    return ElementRepository._(elements);
  }
}
