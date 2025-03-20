import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:lifie_mobile/data/services/auth_service.dart';
import 'package:lifie_mobile/core/utils/validators.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage>
    with SingleTickerProviderStateMixin {
  final _passwordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordControler = TextEditingController();

  final _usernameControler = TextEditingController();

  final _generalFormKey = GlobalKey<FormState>();
  final _passwordChangeFormKey = GlobalKey<FormState>();
  final _accountDeleteFormKey = GlobalKey<FormState>();

  late TabController _tabController;

  bool isLoading = true;
  String? error;

  String? username = '';
  String profileImagePath = '';

  bool checkboxValue = true;
  String userLanguage = '';

  List<Map<String, String>> languages = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    fetchUserPreferences();
  }

  Future<void> fetchUserPreferences() async {
    final userPreferences = await UserProfileRepository().getUserPreferences();
    final storedUsername = await AuthService().getUsername();

    setState(() {
      profileImagePath = userPreferences['profile_image_path'];
      username = storedUsername;
      userLanguage = userPreferences['language'];
      checkboxValue = userPreferences['dark_theme_enabled'];
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    languages = [
      {
        'id': 'pl',
        'name': context.tr('__LANGUAGES__.PL'),
      },
      {
        'id': 'en',
        'name': context.tr('__LANGUAGES__.EN'),
      },
    ];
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
    return Card(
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
    );
  }

  tabSelector() {
    return Container(
      padding: EdgeInsets.all(16.0),
      child: TabBar(
        controller: _tabController,
        tabs: [
          Tab(text: context.tr('__COMPONENTS__.USER_PROFILE.NOTIFICATIONS')),
          Tab(text: context.tr('__COMPONENTS__.USER_PROFILE.GENERAL_MODULE')),
          Tab(text: context.tr('__COMPONENTS__.USER_PROFILE.CHANGE_PASSWORD')),
          Tab(text: context.tr('__COMPONENTS__.USER_PROFILE.DELETE_ACCOUNT')),
          Tab(text: context.tr('__COMPONENTS__.USER_PROFILE.SECURITY')),
        ],
      ),
    );
  }

  tabs() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      child: TabBarView(
        controller: _tabController,
        children: [
          Center(child: Text('Content of Tab 1')),
          generalTab(),
          changePasswordTab(),
          deleteAccountTab(),
          Center(child: Text('Content of Tab 5')),
        ],
      ),
    );
  }

  generalTab() {
    return Container(
        margin: EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(
                  '__COMPONENTS__.USER_PROFILE.GENERAL_MODULE_CONFIGURATION'),
            ),
            Container(
              margin: EdgeInsets.only(top: 12),
              child: Form(
                  key: _generalFormKey,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: context.tr(
                              '__COMPONENTS__.USER_PROFILE.DEFAULT_LANGUAGE'),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color.fromARGB(255, 215, 215, 215)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color.fromARGB(255, 165, 165, 165),
                                width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                          ),
                        ),
                        value: userLanguage,
                        items: languages
                            .map((language) => DropdownMenuItem(
                                  value: language['id'],
                                  child: Text(language['name']!),
                                ))
                            .toList(),
                        onChanged: (String? value) {
                          setState(() {
                            userLanguage = value!;
                          });
                        },
                      ),
                      FormField<bool>(
                        builder: (state) {
                          return Row(
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(context.tr(
                                      '__COMPONENTS__.USER_PROFILE.DARK_MODE_ENABLED')),
                                  Checkbox(
                                      value: checkboxValue,
                                      onChanged: (value) {
                                        setState(() {
                                          checkboxValue = value!;
                                          state.didChange(value);
                                        });
                                      }),
                                ],
                              ),
                              Text(
                                state.errorText ?? '',
                              )
                            ],
                          );
                        },
                      ),
                    ],
                  )),
            ),
            ElevatedButton(
              onPressed: () {
                UserProfileRepository()
                    .saveGeneralForm(context, userLanguage, checkboxValue);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, foregroundColor: Colors.white),
              child: Text(context.tr('__COMPONENTS__.USER_PROFILE.SAVE')),
            ),
          ],
        ));
  }

  changePasswordTab() {
    return Container(
      margin: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 12),
            child: Form(
                key: _passwordChangeFormKey,
                child: Column(
                  children: [
                    TextFormField(
                      obscureText: true,
                      controller: _passwordController,
                      validator: validatePassword,
                      decoration: InputDecoration(
                        labelText: context
                            .tr('__COMPONENTS__.USER_PROFILE.CURRENT_PASSWORD'),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 215, 215, 215)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 165, 165, 165),
                              width: 2),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    TextFormField(
                      obscureText: true,
                      controller: _newPasswordController,
                      validator: validatePassword,
                      decoration: InputDecoration(
                        labelText: context
                            .tr('__COMPONENTS__.USER_PROFILE.NEW_PASSWORD'),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 215, 215, 215)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 165, 165, 165),
                              width: 2),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    TextFormField(
                      obscureText: true,
                      controller: _confirmNewPasswordControler,
                      validator: validatePassword,
                      decoration: InputDecoration(
                        labelText: context.tr(
                            '__COMPONENTS__.USER_PROFILE.RE_ENTER_NEW_PASSWORD'),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 215, 215, 215)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 165, 165, 165),
                              width: 2),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    )
                  ],
                )),
          ),
          ElevatedButton(
            onPressed: () {
              UserProfileRepository().saveChangePassword(
                  context,
                  _passwordController.text,
                  _newPasswordController.text,
                  _confirmNewPasswordControler.text);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue, foregroundColor: Colors.white),
            child: Text(context.tr('__COMPONENTS__.USER_PROFILE.SAVE')),
          ),
        ],
      ),
    );
  }

  deleteAccountTab() {
    return Container(
      margin: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 12),
            child: Form(
                key: _accountDeleteFormKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _usernameControler,
                      decoration: InputDecoration(
                        labelText:
                            context.tr('__COMPONENTS__.USER_PROFILE.USERNAME'),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 215, 215, 215)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 165, 165, 165),
                              width: 2),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    ),
                  ],
                )),
          ),
          ElevatedButton(
            onPressed: () {
              UserProfileRepository()
                  .deleteUser(context, _usernameControler.text);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(context.tr('__COMPONENTS__.USER_PROFILE.DELETE')),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordControler.dispose();
    super.dispose();
  }
}
