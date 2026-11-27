import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';

class ProfileProvider with ChangeNotifier {
  final UserService _service = UserService();

  UserProfile? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _service.getProfile();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<bool> updateProfile({String? name, String? bio, String? avatarUrl}) async {
    if (_profile == null) return false;
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _service.updateProfile(
        UserProfile(
          id: _profile!.id,
          name: name ?? _profile!.name,
          email: _profile!.email,
          avatarUrl: avatarUrl ?? _profile!.avatarUrl,
          bio: bio ?? _profile!.bio,
        ),
      );
      _profile = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}

