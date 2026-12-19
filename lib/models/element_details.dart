import '../logic/electron_config.dart';
import 'isotope.dart';
import 'periodic_element.dart';

/// یک زیرلایه در آرایش شرودینگر؛ مثلاً 2p⁶
class SubShell {
  const SubShell({required this.layer, required this.type, required this.electrons});

  final int layer;
  final String type; // s, p, d, f
  final int electrons;
}

/// همه اطلاعات پنجره جزئیات؛ کاملاً داخل خود اپ محاسبه می‌شه (بدون سرور).
class ElementDetails {
  const ElementDetails({
    required this.atomicNumber,
    required this.name,
    required this.persianName,
    required this.mass,
    required this.period,
    required this.group,
    required this.valenceElectrons,
    required this.configuration,
    required this.isotopes,
  });

  final int atomicNumber;
  final String name;
  final String persianName;
  final String mass;
  final int period;
  final int group;

  /// تعداد الکترون ظرفیت (۰ تا ۸). null یعنی ساختار لوویس تعریف نشده (بلوک d و f).
  final int? valenceElectrons;
  final List<SubShell> configuration;
  final List<Isotope> isotopes;

  factory ElementDetails.of(PeriodicElement element) {
    final config = electronConfiguration(element.number);
    final (period, group) = periodAndGroup(config, element.number);
    return ElementDetails(
      atomicNumber: element.number,
      name: element.name,
      persianName: element.persianName,
      mass: element.mass,
      period: period,
      group: group,
      valenceElectrons: computeValenceElectrons(config),
      configuration: config,
      isotopes: element.isotopes,
    );
  }
}
