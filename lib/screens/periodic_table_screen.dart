import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/periodic_element.dart';
import '../repositories/element_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/element_details_dialog.dart';
import '../widgets/periodic_table.dart';
import '../widgets/background.dart';

class PeriodicTableScreen extends StatefulWidget {
  const PeriodicTableScreen({super.key, required this.repository});

  final ElementRepository repository;

  @override
  State<PeriodicTableScreen> createState() => _PeriodicTableScreenState();
}

class _PeriodicTableScreenState extends State<PeriodicTableScreen> {
  final _controller = TransformationController();
  bool _fitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// بار اول جدول رو طوری کوچیک می‌کنیم که کل عرضش تو صفحه جا بشه؛ بعدش با pinch زوم و با کشیدن جابه‌جا می‌شه.
  void _fitToWidth(double viewportWidth) {
    if (_fitted) return;
    _fitted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scale = math.min(1.0, (viewportWidth - 16) / PeriodicTable.width);
      final dx = math.max(8.0, (viewportWidth - PeriodicTable.width * scale) / 2);
      _controller.value = Matrix4.identity()
        ..translate(dx, 8.0)
        ..scale(scale, scale, 1.0);
    });
  }

  void _open(PeriodicElement element) {
    showElementDetails(context, element);
  }

  @override
  Widget build(BuildContext context) {
    return MolecularBackground(child:Scaffold(
      backgroundColor:Colors.transparent,
      body: Container(

        child: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'جدول تناوبی عنصر ها',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _fitToWidth(constraints.maxWidth);
                    return InteractiveViewer(
                      transformationController: _controller,
                      constrained: false,
                      minScale: 0.2,
                      maxScale: 3,
                      boundaryMargin: const EdgeInsets.all(48),
                      child: PeriodicTable(repository: widget.repository, onSelect: _open),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),);
  }
}
