/// یک ایزوتوپ؛ فرمت همون چیزی که داخل فیلد isotops دیتابیس بود:
/// {"mass": 1, "name_en": "Hydrogen-1", "name_fa": "هیدروژن-۱", "stability": "stable", "origin": "natural"}
class Isotope {
  const Isotope({
    required this.mass,
    required this.nameEn,
    required this.nameFa,
    required this.stability,
    required this.origin,
  });

  final String mass;
  final String nameEn;
  final String nameFa;
  final String stability; // stable | radioactive
  final String origin; // natural | synthetic | both

  bool get stable => stability == 'stable';

  factory Isotope.fromJson(Map<dynamic, dynamic> m) => Isotope(
        mass: '${m['mass'] ?? ''}',
        nameEn: '${m['name_en'] ?? ''}',
        nameFa: '${m['name_fa'] ?? ''}',
        stability: '${m['stability'] ?? ''}',
        origin: '${m['origin'] ?? ''}',
      );
}
