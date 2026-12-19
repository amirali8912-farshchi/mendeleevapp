import 'package:flutter/material.dart';

import '../models/periodic_element.dart';
import '../theme/app_colors.dart';

/// کارت یک عنصر (هم داخل جدول، هم بالای پنجره جزئیات).
class ElementTile extends StatelessWidget {
  const ElementTile({
    super.key,
    required this.element,
    this.onTap,
    this.showName = true,
  });

  final PeriodicElement element;
  final VoidCallback? onTap;
  final bool showName;

  static const double width = 64;
  static const double height = 88;

  @override
  Widget build(BuildContext context) {
    final style = AppColors.blockStyle(element.block);
    final radius = BorderRadius.circular(10);

    // خود جدول و نمادها همیشه چپ‌به‌راست‌اند (مثل direction: ltr در CSS)
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Semantics(
        button: onTap != null,
        label: '${element.name}، عدد اتمی ${element.number}',
        child: Material(
          color: Colors.transparent,
          child: Ink(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: style.background,
              border: Border.all(color: style.border, width: 2),
              borderRadius: radius,
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${element.number}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: style.number),
                      ),
                    ),
                    Text(
                      element.symbol,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.text),
                    ),
                    if (showName)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(element.name, style: const TextStyle(fontSize: 10, color: AppColors.text)),
                      ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(element.mass, style: const TextStyle(fontSize: 9, color: AppColors.text)),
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
