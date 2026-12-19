import 'isotope.dart';

/// دسته‌بندی بلوکی عنصر (s, p, d, f).
enum Block { s, p, d, f }

/// یک ردیف از جدول Element دیتابیس.
class PeriodicElement {
  const PeriodicElement({
    required this.number,
    required this.symbol,
    required this.name,
    required this.persianName,
    required this.mass,
    required this.block,
    required this.isotopes,
  });

  final int number;
  final String symbol;
  final String name;
  final String persianName;
  final String mass;
  final Block block;
  final List<Isotope> isotopes;
}
