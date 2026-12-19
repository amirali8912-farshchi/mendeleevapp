import 'package:flutter/material.dart';

import '../models/element_details.dart';
import '../models/isotope.dart';
import '../models/periodic_element.dart';
import '../theme/app_colors.dart';
import 'element_tile.dart';
import 'lewis_box.dart';

/// پنجره مشخصات عنصر با انیمیشن scale/fade. همه‌چیز داخل خود اپ محاسبه می‌شه.
Future<void> showElementDetails(BuildContext context, PeriodicElement element) {
  final details = ElementDetails.of(element);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'بستن',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => ElementDetailsDialog(element: element, details: details),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}

class ElementDetailsDialog extends StatelessWidget {
  const ElementDetailsDialog({super.key, required this.element, required this.details});

  final PeriodicElement element;
  final ElementDetails details;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final d = details;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 640, maxHeight: height * 0.92),
            child: Material(
              color: AppColors.dialog,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(name: d.persianName),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Summary(element: element, details: d),
                            const SizedBox(height: 12),
                            _Section(
                              title: 'آرایش الکترون نقطه ای (ساختار لوویس)',
                              caption: 'نمایش الکترون های ظرفیت به صورت نقطه در اطراف نماد عنصر',
                              child: LewisBox(symbol: element.symbol, valence: d.valenceElectrons),
                            ),
                            const SizedBox(height: 12),
                            _Section(
                              title: 'آرایش اتمی شرودینگر',
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: AppColors.child, borderRadius: BorderRadius.circular(12)),
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Wrap(
                                    spacing: 14,
                                    runSpacing: 6,
                                    children: [for (final s in d.configuration) _ShellLabel(s)],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _Section(
                              title: 'ایزوتوپ های عنصر',
                              child: d.isotopes.isEmpty
                                  ? const _Empty()
                                  : Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [for (final i in d.isotopes) _IsotopeCard(isotope: i, symbol: element.symbol)],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    // در حالت RTL: عنوان راست، نام وسط، دکمه بستن چپ (مثل نسخه وب)
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('مشخصات عنصر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text)),
        Text(name, style: const TextStyle(fontSize: 16, color: AppColors.text)),
        Material(
          color: AppColors.child,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context).pop(),
            child: const Tooltip(
              message: 'بستن',
              child: SizedBox(width: 36, height: 36, child: Icon(Icons.close, size: 20, color: AppColors.text)),
            ),
          ),
        ),
      ],
    );
  }
}

/// کارت عنصر + دوره/گروه + عدد اتمی و جرم.
class _Summary extends StatelessWidget {
  const _Summary({required this.element, required this.details});

  final PeriodicElement element;
  final ElementDetails details;

  @override
  Widget build(BuildContext context) {
    final number = '${details.atomicNumber}';
    final mass = details.mass;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElementTile(element: element, showName: false),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details.persianName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(details.name, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'دوره', value: '${details.period}'),
                  const SizedBox(height: 6),
                  _InfoRow(label: 'گروه', value: '${details.group}'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.parent, borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              Expanded(child: _Stat(label: 'عدد اتمی', value: number)),
              const SizedBox(width: 8),
              Expanded(child: _Stat(label: 'جرم اتمی میانگین', value: mass)),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 13, color: AppColors.text)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppColors.child, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.caption});
  final String title;
  final Widget child;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.parent, borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.text)),
          const SizedBox(height: 8),
          child,
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(caption!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) =>
      const Text('اطلاعاتی موجود نیست', style: TextStyle(fontSize: 12, color: AppColors.textMuted));
}

/// مثلاً 2p⁶
class _ShellLabel extends StatelessWidget {
  const _ShellLabel(this.shell);
  final SubShell shell;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${shell.layer}${shell.type}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.top,
            child: Text('${shell.electrons}', style: const TextStyle(fontSize: 11, color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}

class _IsotopeCard extends StatelessWidget {
  const _IsotopeCard({required this.isotope, required this.symbol});
  final Isotope isotope;
  final String symbol;

  static const _origins = {'natural': 'طبیعی', 'synthetic': 'مصنوعی', 'both': 'طبیعی و مصنوعی'};

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: AppColors.child, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.top,
                    child: Text(isotope.mass, style: const TextStyle(fontSize: 11, color: AppColors.text)),
                  ),
                  TextSpan(
                    text: symbol,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.text),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(isotope.nameFa, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.text)),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(isotope.nameEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ),
          const SizedBox(height: 4),
          Text(
            isotope.stable ? 'پایدار' : 'ناپایدار (پرتوزا)',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          Text(
            'منشأ: ${_origins[isotope.origin] ?? isotope.origin}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
