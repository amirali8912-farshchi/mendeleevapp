import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mendeleev_app/logic/electron_config.dart';
import 'package:mendeleev_app/models/periodic_element.dart';
import 'package:mendeleev_app/repositories/element_repository.dart';

String fmt(int z) => electronConfiguration(z).map((s) => '${s.layer}${s.type}${s.electrons}').join(' ');

void main() {
  final repo = ElementRepository.parse(File('assets/data/elements.json').readAsStringSync());

  test('database export is complete', () {
    expect(repo.elements.length, 118);
    final h = repo.byNumber(1)!;
    expect([h.symbol, h.name, h.persianName, h.mass], ['H', 'Hydrogen', 'هیدروژن', '1.008']);
    expect(h.isotopes.length, 2);
    expect(h.isotopes.first.nameFa, 'هیدروژن-۱');
    expect(repo.byNumber(92)!.isotopes, isNotEmpty);
  });

  test('electron configuration', () {
    expect(fmt(10), '1s2 2s2 2p6');
    expect(fmt(26), '1s2 2s2 2p6 3s2 3p6 4s2 3d6');
  });

  test('period and group', () {
    expect(periodAndGroup(electronConfiguration(2), 2), (1, 18)); // He
    expect(periodAndGroup(electronConfiguration(21), 21), (4, 3)); // Sc
    expect(periodAndGroup(electronConfiguration(57), 57), (6, 3)); // La
    expect(periodAndGroup(electronConfiguration(8), 8), (2, 16)); // O
  });

  test('lewis dots only for s and p blocks', () {
    expect(computeValenceElectrons(electronConfiguration(8)), 6);
    expect(computeValenceElectrons(electronConfiguration(26)), isNull);
    for (final e in repo.elements.where((e) => e.block == Block.s || e.block == Block.p)) {
      expect(computeValenceElectrons(electronConfiguration(e.number))! <= 8, isTrue, reason: e.symbol);
    }
  });
}
