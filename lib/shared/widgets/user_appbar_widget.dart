import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/providers/profile_provider.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';
import 'package:lifie_mobile/shared/theme/theme_mode_notifier.dart';
import 'package:provider/provider.dart';

class UserAppbarWidget extends StatefulWidget {
  const UserAppbarWidget({super.key});

  @override
  State<UserAppbarWidget> createState() => _UserAppbarWidgetState();
}

class _UserAppbarWidgetState extends State<UserAppbarWidget> {
  String profileImagePath = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserPreferences();
  }

  Future<void> fetchUserPreferences() async {
    final userPreferences =
        await UserProfileRepository(context).getUserPreferences();

    setState(() {
      if (userPreferences != null) {
        if (userPreferences['dark_theme_enabled']) {
          themeModeNotifier.setTheme(ThemeMode.dark);
        } else {
          themeModeNotifier.setTheme(ThemeMode.light);
        }
      }
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();

    if (profileProvider.isLoading) {
      return Container();
    }

    return isLoading
        ? Container()
        : PopupMenuButton<String>(
            tooltip: context.tr('__COMPONENTS__.NAVBAR_USER.TOOLTIP'),
            position: PopupMenuPosition.under,
            onSelected: (String action) {
              if (action == 'logout') {
                AuthRepository(context).logout(context);
              }
              if (action == 'my-profile') {
                context.go('/user-profile');
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                    padding: EdgeInsets.only(left: 9),
                    value: 'my-profile',
                    child: Row(
                      children: [
                        Icon(Icons.person_outline),
                        Text(
                            context.tr('__COMPONENTS__.NAVBAR_USER.MY_PROFILE'))
                      ],
                    )),
                PopupMenuItem<String>(
                    padding: EdgeInsets.only(left: 9),
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout),
                        Text(context.tr('__COMPONENTS__.NAVBAR_USER.SIGN_OUT'))
                      ],
                    ))
              ];
            },
            child: Container(
              padding: EdgeInsets.all(5),
              child: Image.asset(
                  context.watch<ProfileProvider>().profileImagePath,
                  width: 45,
                  height: 45),
            ));
  }
}
