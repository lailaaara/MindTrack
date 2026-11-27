class DateFormatter {
  static const List<String> _hari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];

  static const List<String> _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];

  static const List<String> _bulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des'
  ];

  static String formatFullDate(DateTime dateTime) {
    final namaHari = _hari[dateTime.weekday - 1];
    final namaBulan = _bulan[dateTime.month - 1];
    return '$namaHari, ${dateTime.day} $namaBulan ${dateTime.year}';
  }

  static String formatShortDate(DateTime dateTime) {
    final namaBulan = _bulanSingkat[dateTime.month - 1];
    return '${dateTime.day} $namaBulan ${dateTime.year}';
  }

  static String formatTime(DateTime dateTime) {
    final jam = dateTime.hour.toString().padLeft(2, '0');
    final menit = dateTime.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  static String formatDateTime(DateTime dateTime) {
    return '${formatShortDate(dateTime)}, ${formatTime(dateTime)}';
  }

  static String formatMinutes(int minutes) {
    if (minutes < 60) {
      return '$minutes menit';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '$hours jam';
    }
    return '$hours jam $remainingMinutes mnt';
  }

  static String formatSecondsToMinutesSeconds(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
