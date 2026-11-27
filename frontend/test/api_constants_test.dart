import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/core/constants/api_constants.dart';

void main() {
  tearDown(() {
    ApiConstants.baseUrl = ApiConstants.defaultBaseUrl;
  });

  test('defaultBaseUrl points to production Vercel backend', () {
    expect(ApiConstants.baseUrl, 'https://backend-plum-psi-36.vercel.app');
  });

  test('setCustomBaseUrl normalizes missing scheme, trailing slash, and /api paths', () {
    ApiConstants.setCustomBaseUrl('192.168.1.15:5000');
    expect(ApiConstants.baseUrl, 'http://192.168.1.15:5000');

    ApiConstants.setCustomBaseUrl('Http://192.168.1.15:5000/api/health');
    expect(ApiConstants.baseUrl, 'http://192.168.1.15:5000');

    ApiConstants.setCustomBaseUrl('https://backend-plum-psi-36.vercel.app/api/health');
    expect(ApiConstants.baseUrl, 'https://backend-plum-psi-36.vercel.app');
  });
}
