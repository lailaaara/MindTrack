import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/habit.dart';

class HabitService {
  Future<List<Habit>> getHabits() async {
    final res = await ApiClient.asyncGet(ApiConstants.habitsEndpoint);
    final data = res['data'] as List;
    return data.map((item) => Habit.fromJson(item)).toList();
  }

  Future<Habit> getHabitById(String id) async {
    final res = await ApiClient.asyncGet('${ApiConstants.habitsEndpoint}/$id');
    return Habit.fromJson(res['data']);
  }

  Future<Habit> createHabit(Habit habit) async {
    final res = await ApiClient.asyncPost(
      ApiConstants.habitsEndpoint,
      habit.toJson(),
    );
    return Habit.fromJson(res['data']);
  }

  Future<Habit> updateHabit(String id, Map<String, dynamic> updateData) async {
    final res = await ApiClient.asyncPut(
      '${ApiConstants.habitsEndpoint}/$id',
      updateData,
    );
    return Habit.fromJson(res['data']);
  }

  Future<void> deleteHabit(String id) async {
    await ApiClient.asyncDelete('${ApiConstants.habitsEndpoint}/$id');
  }

  Future<void> toggleHabitCompletion(String habitId, {String? notes}) async {
    await ApiClient.asyncPost(
      ApiConstants.habitLogsEndpoint,
      {
        'habit_id': habitId,
        'toggle': true,
        'notes': notes ?? '',
      },
    );
  }
}

