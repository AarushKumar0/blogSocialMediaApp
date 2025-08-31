import 'package:intl/intl.dart';


String formatDate(DateTime dt) => DateFormat('d MMM yyyy').format(dt);


String shortCount(num n) {
  if (n >= 1000000000) return '${(n / 1e9).toStringAsFixed(1)}B';
  if (n >= 1000000) return '${(n / 1e6).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1e3).toStringAsFixed(1)}K';
  return n.toString();
}
