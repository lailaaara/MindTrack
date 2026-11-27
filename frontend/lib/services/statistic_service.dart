import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/statistic_summary.dart';

class StatisticService {
  Future<StatisticSummary> getStatistics() async {
    final res = await ApiClient.asyncGet(ApiConstants.statisticsEndpoint);
    return StatisticSummary.fromJson(res['data']);
  }
}

