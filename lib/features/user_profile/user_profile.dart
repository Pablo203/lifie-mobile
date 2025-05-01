import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/providers/profile_provider.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';
import 'package:lifie_mobile/features/user_profile/image_carousel/image_carousel.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:lifie_mobile/data/services/auth_service.dart';

import 'package:lifie_mobile/features/user_profile/tabs/notifications_tab.dart';
import 'package:lifie_mobile/features/user_profile/tabs/change_password_tab.dart';
import 'package:lifie_mobile/features/user_profile/tabs/delete_account_tab.dart';
import 'package:lifie_mobile/features/user_profile/tabs/general_tab.dart';
import 'package:lifie_mobile/features/user_profile/tabs/security_tab.dart';
import 'package:provider/provider.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool isLoading = true;
  String? error;

  String? username = '';
  String profileImagePath = '';

  String userLanguage = '';
  bool darkModeCheckboxValue = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    fetchUserPreferences();
  }

  Future<void> fetchUserPreferences() async {
    final userPreferences =
        await UserProfileRepository(context).getUserPreferences();
    final storedUsername = await AuthService().getUsername();

    setState(() {
      userLanguage = userPreferences['language'];
      darkModeCheckboxValue = userPreferences['darkThemeEnabled'] ?? false;
      profileImagePath = userPreferences['profile_image_path'];
      username = storedUsername;
      isLoading = false;
    });
  }

  Future<void> _openImageSelector() async {
    final insideContext = context;
    final selectedImage = await showDialog<String>(
      context: context,
      builder: (_) => ImageCarouselDialog(
        imagePath: profileImagePath,
      ),
    );

    if (selectedImage != null) {
      if (insideContext.mounted) {
        insideContext.read<ProfileProvider>().updateProfileImage(selectedImage);
        await UserProfileRepository(insideContext)
            .updateUserProfilePic(selectedImage);
      }

      setState(() {
        profileImagePath = selectedImage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : userProfile()));
  }

  userProfile() {
    return ListView(
      children: [profileImage(), tabSelector(), tabs()],
    );
  }

  profileImage() {
    return InkWell(
      onTap: _openImageSelector,
      child: Card(
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.all(8),
              child: Image.asset(
                profileImagePath,
                height: 128,
                width: 128,
              ),
            ),
            Container(
                margin: EdgeInsets.only(bottom: 8),
                child: Text(
                  username!,
                  style: TextStyle(fontWeight: FontWeight.bold),
                )),
          ],
        ),
      ),
    );
  }

  tabSelector() {
    return Container(
      padding: EdgeInsets.all(16.0),
      child: TabBar(
        controller: _tabController,
        tabs: [
          Tab(icon: Icon(Icons.notifications_none_outlined)),
          Tab(icon: Icon(Icons.settings)),
          Tab(icon: Icon(Icons.password)),
          Tab(icon: Icon(Icons.delete_forever_outlined)),
          Tab(icon: Icon(Icons.security)),
        ],
      ),
    );
  }

  tabs() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: TabBarView(
        controller: _tabController,
        children: [
          NotificationsTab(),
          GeneralTab(
            userLanguage: userLanguage,
            darkModeCheckboxValue: darkModeCheckboxValue,
          ),
          ChangePasswordTab(),
          DeleteAccountTab(),
          SecurityTab(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
