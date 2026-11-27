/// Zona horaria única de la app: centro de México (UTC-6, sin horario de verano).
/// Todas las fechas se guardan como "hora de pared" de México.
DateTime ahoraMx() {
  final u = DateTime.now().toUtc().subtract(const Duration(hours: 6));
  return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second);
}

String fecha(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String horaTxt(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

bool mismoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime soloDia(DateTime d) => DateTime(d.year, d.month, d.day);