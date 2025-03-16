import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/language_widget.dart';
import 'package:lifie_mobile/shared/widgets/notifications_widget.dart';
import 'package:lifie_mobile/shared/widgets/user_appbar_widget.dart';

class LoginAppBar extends StatefulWidget implements PreferredSizeWidget {
  const LoginAppBar({super.key});

  @override
  State<LoginAppBar> createState() => _LoginAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _LoginAppBarState extends State<LoginAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      actions: [LanguageWidget(), NotificationsWidget(), UserAppbarWidget()],
    );
  }
}
