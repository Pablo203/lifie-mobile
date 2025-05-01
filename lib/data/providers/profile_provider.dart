import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  String _profileImagePath = '';
  bool _isLoading = true;

  String get profileImagePath => _profileImagePath;
  bool get isLoading => _isLoading;

  ProfileProvider() {
    _loadProfilePic();
  }

  Future<void> _loadProfilePic() async {
    _profileImagePath = await UserProfileRepository.fetchProfilePicPath();
    _isLoading = false;
    notifyListeners();
  }

  void updateProfileImage(String newPath) {
    _profileImagePath = newPath;
    notifyListeners();
  }
}
