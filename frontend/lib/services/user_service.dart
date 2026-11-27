import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_profile.dart';

class UserService {
  Future<UserProfile> getProfile() async {
    final res = await ApiClient.asyncGet(ApiConstants.profileEndpoint);
    return UserProfile.fromJson(res['data']);
  }

  Future<UserProfile> updateProfile(UserProfile profile) async {
    final res = await ApiClient.asyncPut(
      ApiConstants.profileEndpoint,
      profile.toJson(),
    );
    return UserProfile.fromJson(res['data']);
  }
}

