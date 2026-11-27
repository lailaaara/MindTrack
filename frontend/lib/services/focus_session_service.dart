import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/focus_session.dart';

class FocusSessionService {
  Future<List<FocusSession>> getSessions({int? limit}) async {
    final queryParams = limit != null ? {'limit': limit} : null;
    final res = await ApiClient.asyncGet(ApiConstants.sessionsEndpoint, queryParams);
    final data = res['data'] as List;
    return data.map((item) => FocusSession.fromJson(item)).toList();
  }

  Future<FocusSession> getSessionById(String id) async {
    final res = await ApiClient.asyncGet('${ApiConstants.sessionsEndpoint}/$id');
    return FocusSession.fromJson(res['data']);
  }

  Future<FocusSession> createSession(FocusSession session) async {
    final res = await ApiClient.asyncPost(
      ApiConstants.sessionsEndpoint,
      session.toJson(),
    );
    return FocusSession.fromJson(res['data']);
  }

  Future<FocusSession> updateSession(String id, Map<String, dynamic> updateData) async {
    final res = await ApiClient.asyncPut(
      '${ApiConstants.sessionsEndpoint}/$id',
      updateData,
    );
    return FocusSession.fromJson(res['data']);
  }

  Future<void> deleteSession(String id) async {
    await ApiClient.asyncDelete('${ApiConstants.sessionsEndpoint}/$id');
  }
}

