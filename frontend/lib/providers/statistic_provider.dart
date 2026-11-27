import 'package:flutter/foundation.dart';
import '../models/statistic_summary.dart';
import '../services/statistic_service.dart';

class StatisticProvider with ChangeNotifier {
  final StatisticService _service = StatisticService();

  StatisticSummary? _summary;
  bool _isLoading = false;
  String? _errorMessage;

  StatisticSummary? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchStatistics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _summary = await _service.getStatistics();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }
}

