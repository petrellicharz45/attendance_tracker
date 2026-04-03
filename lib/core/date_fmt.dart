String shortDateFromIso(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${w[d.weekday - 1]}, ${d.day} ${m[d.month - 1]}';
}
