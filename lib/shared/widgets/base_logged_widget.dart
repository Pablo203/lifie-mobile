import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/login_appbar.dart';
import 'package:lifie_mobile/shared/widgets/sidebar_widget.dart';

class BaseLoggedWidget extends StatelessWidget {
  final Widget body;

  const BaseLoggedWidget({super.key, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: LoginAppBar(),
      body: SafeArea(child: body),
      // body: SafeArea(
      //   child:
      // ),
      drawer: const AppDrawer(),
    );
  }
}
