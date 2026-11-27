class ApiConstants {
  // Default URL:
  // - HP Fisik via USB (adb reverse): 'http://127.0.0.1:5000' (Rekomendasi Utama, stabil & bebas kendala Wi-Fi)
  // - HP Fisik via Wi-Fi: 'http://192.168.18.25:5000'
  // - Android Studio Emulator: 'http://10.0.2.2:5000'
  static String baseUrl = 'http://127.0.0.1:5000';

  static const String sessionsEndpoint = '/api/sessions';
  static const String habitsEndpoint = '/api/habits';
  static const String habitLogsEndpoint = '/api/habit-logs';
  static const String statisticsEndpoint = '/api/statistics';
  static const String profileEndpoint = '/api/profile';
  static const String healthEndpoint = '/api/health';

  static void setCustomBaseUrl(String newUrl) {
    if (newUrl.endsWith('/')) {
      baseUrl = newUrl.substring(0, newUrl.length - 1);
    } else {
      baseUrl = newUrl;
    }
  }
}
