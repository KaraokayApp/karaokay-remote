class DurationFormatter {
  static int parseIso8601(String iso) {
    if (iso.isEmpty) return 0;
    final hours = RegExp(r'(\d+)H').firstMatch(iso);
    final minutes = RegExp(r'(\d+)M').firstMatch(iso);
    final seconds = RegExp(r'(\d+)S').firstMatch(iso);
    final h = int.tryParse(hours?.group(1) ?? '0') ?? 0;
    final m = int.tryParse(minutes?.group(1) ?? '0') ?? 0;
    final s = int.tryParse(seconds?.group(1) ?? '0') ?? 0;
    return h * 3600 + m * 60 + s;
  }

  static String formatSeconds(int totalSeconds) {
    if (totalSeconds <= 0) return '';
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    if (h > 0) return '$h:$mm:$ss';
    return '$m:$ss';
  }

  static String formatIso(String iso) {
    return formatSeconds(parseIso8601(iso));
  }
}
