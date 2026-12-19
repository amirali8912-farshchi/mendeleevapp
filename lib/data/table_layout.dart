const int kColumns = 18;

typedef _Seg = (int col, int first, int count);

List<int?> _row(List<_Seg> segs) {
  final r = List<int?>.filled(kColumns, null);
  for (final (col, first, count) in segs) {
    for (var i = 0; i < count; i++) {
      r[col + i] = first + i;
    }
  }
  return r;
}

/// چیدمان جدول: هر ردیف ۱۸ ستون؛ null یعنی خانه خالی. ردیف null = فاصله بین جدول اصلی و لانتانیدها.
final List<List<int?>?> kTableLayout = [
  _row([(0, 1, 1), (17, 2, 1)]),
  _row([(0, 3, 2), (12, 5, 6)]),
  _row([(0, 11, 2), (12, 13, 6)]),
  _row([(0, 19, 18)]),
  _row([(0, 37, 18)]),
  _row([(0, 55, 2), (2, 71, 16)]),
  _row([(0, 87, 2), (2, 103, 16)]),
  null,
  _row([(2, 57, 14)]),
  _row([(2, 89, 14)]),
];
