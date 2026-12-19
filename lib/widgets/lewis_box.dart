import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// ساختار لوویس: الکترون‌های ظرفیت به‌صورت نقطه دور نماد عنصر.
///
/// ترتیب پر شدن نقطه‌ها (مثل CE1..CE8 در نسخه وب):
/// چپ، بالا، راست، پایین، و دوباره همین چرخه برای جفت دوم.
class LewisBox extends StatelessWidget {
  const LewisBox({super.key, required this.symbol, required this.valence});

  final String symbol;

  /// ۰ تا ۸، یا null اگه ساختار لوویس برای این عنصر تعریف نشده.
  final int? valence;

  bool get _defined => valence != null && valence! >= 0 && valence! <= 8;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Container(
      height: 128,
      width: double.infinity,
      decoration: BoxDecoration(color: AppColors.child, borderRadius: radius),
      child: Stack(
        children: [
          Center(child: _Diagram(symbol: symbol, count: _defined ? valence! : 0)),
          if (!_defined)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(color: const Color(0xA61D1C1C), borderRadius: radius),
                child: Center(
                  child: Image.asset('assets/images/undefined.png', width: 208, fit: BoxFit.contain),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Diagram extends StatelessWidget {
  const _Diagram({required this.symbol, required this.count});

  final String symbol;
  final int count;

  bool _on(int i) => i <= count;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _vertical(_on(1), _on(5)), // چپ
          const SizedBox(width: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _horizontal(_on(2), _on(6)), // بالا
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  symbol,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
              ),
              _horizontal(_on(4), _on(8)), // پایین
            ],
          ),
          const SizedBox(width: 6),
          _vertical(_on(3), _on(7)), // راست
        ],
      ),
    );
  }

  Widget _vertical(bool a, bool b) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [_Dot(a), const SizedBox(height: 6), _Dot(b)],
      );

  Widget _horizontal(bool a, bool b) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [_Dot(a), const SizedBox(width: 6), _Dot(b)],
      );
}

class _Dot extends StatelessWidget {
  const _Dot(this.on);
  final bool on;

  @override
  Widget build(BuildContext context) {
    // نقطه خاموش هم جا می‌گیره تا چیدمان با تغییر تعداد الکترون نپره
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: on ? AppColors.dot : Colors.transparent),
    );
  }
}
