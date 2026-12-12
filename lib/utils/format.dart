import 'package:intl/intl.dart';

/// Temperature helpers. All model values are °C; conversion happens here.
double cToF(double c) => c * 9 / 5 + 32;

/// Format a °C value for display, honouring the Fahrenheit toggle.
/// e.g. 31.4, useF=false -> "31°".
String formatTemp(double celsius, {required bool useFahrenheit, bool degree = true}) {
  final v = useFahrenheit ? cToF(celsius) : celsius;
  final s = v.round().toString();
  return degree ? '$s°' : s;
}

/// Just the numeric part + ° for the big hero number (no unit letter).
String tempUnitLabel(bool useFahrenheit) => useFahrenheit ? '°F' : '°C';

/// Distance from km, honouring the miles toggle, e.g. "5.2 km" / "3.2 mi".
String formatDistance(double km, {required bool miles}) {
  final v = miles ? km * 0.621371 : km;
  return '${v.toStringAsFixed(1)} ${miles ? 'mi' : 'km'}';
}

/// "5 PM" (12h) or "17:00" (24h)
String formatHour(DateTime t, {bool clock24h = false}) =>
    DateFormat(clock24h ? 'HH:00' : 'h a').format(t);

/// "5:30 PM" (12h) or "17:30" (24h)
String formatTime(DateTime t, {bool clock24h = false}) =>
    DateFormat(clock24h ? 'HH:mm' : 'h:mm a').format(t);

/// "Mon", "Tue"...
String formatWeekday(DateTime d) => DateFormat('EEE').format(d);

/// A compact time window, e.g. "5:00–6:00 PM" or "17:00–18:00".
String formatWindow(DateTime start, DateTime end, {bool clock24h = false}) {
  if (clock24h) {
    return '${DateFormat('HH:mm').format(start)}–${DateFormat('HH:mm').format(end)}';
  }
  final s = DateFormat('h:mm').format(start);
  final e = DateFormat('h:mm a').format(end);
  return '$s–$e';
}

/// Thousands separator, e.g. 7240 -> "7,240".
String formatThousands(num n) => NumberFormat.decimalPattern().format(n);
