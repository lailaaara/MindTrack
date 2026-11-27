class ApiConstants {
  // Default URL (Production Vercel Cloud Backend):
  // Dapat juga diarahkan ke server lokal saat pengembangan:
  // - HP Fisik via USB (adb reverse): 'http://127.0.0.1:5000'
  // - HP Fisik via Wi-Fi Laptop: 'http://192.168.1.15:5000'
  // - Android Studio Emulator: 'http://10.0.2.2:5000'
  static const String defaultBaseUrl = 'https://backend-plum-psi-36.vercel.app';
  static String baseUrl = defaultBaseUrl;

  static const String sessionsEndpoint = '/api/sessions';
  static const String habitsEndpoint = '/api/habits';
  static const String habitLogsEndpoint = '/api/habit-logs';
  static const String statisticsEndpoint = '/api/statistics';
  static const String profileEndpoint = '/api/profile';
  static const String healthEndpoint = '/api/health';

  static void setCustomBaseUrl(String newUrl) {
    var normalized = newUrl.trim();
    if (normalized.isEmpty) return;

    // Otomatis tambahkan skema http:// jika pengguna lupa mengetiknya (mis. 192.168.1.15:5000)
    if (!normalized.toLowerCase().startsWith('http://') &&
        !normalized.toLowerCase().startsWith('https://')) {
      normalized = 'http://$normalized';
    }

    // Normalisasi skema & hapus path /api/... bila pengguna menyalin URL lengkap (/api/health)
    final parsed = Uri.tryParse(normalized);
    if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
      final scheme = parsed.scheme.toLowerCase();
      final portPart = parsed.hasPort ? ':${parsed.port}' : '';
      baseUrl = '$scheme://${parsed.host}$portPart';
      return;
    }

    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    baseUrl = normalized;
  }
}
