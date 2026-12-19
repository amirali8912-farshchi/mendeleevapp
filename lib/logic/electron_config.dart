import 'dart:math' as math;

import '../models/element_details.dart';

// پورت دارت افبا (afba.py) — قاعده آفبا / مادلونگ: پر شدن زیرلایه‌ها به ترتیب n+l و بعد n.
const _angular = {'s': 0, 'p': 1, 'd': 2, 'f': 3};
const _capacity = {'s': 2, 'p': 6, 'd': 10, 'f': 14};
const _maxLayer = 7;

class _Orbital {
  const _Orbital(this.n, this.type);
  final int n;
  final String type;
  int get rank => n + _angular[type]!;
}

final List<_Orbital> _fillOrder = () {
  final list = <_Orbital>[];
  for (var n = 1; n <= _maxLayer; n++) {
    for (final e in _angular.entries) {
      if (e.value < n) list.add(_Orbital(n, e.key));
    }
  }
  list.sort((a, b) {
    final c = a.rank.compareTo(b.rank);
    return c != 0 ? c : a.n.compareTo(b.n);
  });
  return list;
}();

/// آرایش الکترونی عنصر با عدد اتمی [z]؛ مثلاً ۱۰ ← 1s² 2s² 2p⁶
List<SubShell> electronConfiguration(int z) {
  var left = z;
  final result = <SubShell>[];
  for (final o in _fillOrder) {
    if (left == 0) break;
    final e = math.min(_capacity[o.type]!, left);
    result.add(SubShell(layer: o.n, type: o.type, electrons: e));
    left -= e;
  }
  return result;
}

/// الکترون‌های ظرفیت برای ساختار لوویس؛ فقط برای بلوک s و p (در غیر این صورت null).
int? computeValenceElectrons(List<SubShell> config) {
  final last = config.last;
  if (last.type != 's' && last.type != 'p') return null;
  return config.where((s) => s.layer == last.layer).fold<int>(0, (a, s) => a + s.electrons);
}

/// (دوره، گروه). دوره = بزرگ‌ترین لایه اشغال‌شده (در نسخه قبلی برای d و f اشتباه حساب می‌شد).
(int, int) periodAndGroup(List<SubShell> config, int z) {
  final period = config.map((s) => s.layer).reduce(math.max);
  final last = config.last;
  final group = switch (last.type) {
    's' => z == 2 ? 18 : last.electrons, // هلیم در گروه ۱۸
    'p' => last.electrons + 12,
    'd' => last.electrons + 2,
    _ => 3, // لانتانیدها و اکتینیدها
  };
  return (period, group);
}
