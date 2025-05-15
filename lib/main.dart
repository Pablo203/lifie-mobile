import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/utils/connection.dart';
import 'package:lifie_mobile/data/providers/notifications_provider.dart';
import 'package:lifie_mobile/data/providers/profile_provider.dart';
import 'package:lifie_mobile/router/app_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lifie_mobile/shared/theme/theme_mode_notifier.dart';
import 'package:lifie_mobile/core/utils/logger.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:lifie_mobile/shared/widgets/no_internet_widget.dart';
import 'package:provider/provider.dart';
import 'package:workmanager/workmanager.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await EasyLocalization.ensureInitialized();

  bool hasInternet = false;
  try {
    hasInternet = await checkInternetConnection();
  } catch (e) {
    hasInternet = false;
  }

  runApp(
    hasInternet
        ? EasyLocalization(
            supportedLocales: [Locale('en'), Locale('pl')],
            path: 'assets/translations',
            fallbackLocale: Locale('pl'),
            child: MyApp(),
          )
        : NoInternetWidget(),
  );

  FlutterNativeSplash.remove();

  Workmanager().initialize(callbackDispatcher, isInDebugMode: true);
  Workmanager().registerPeriodicTask(
    "tokenRefreshTask",
    "refreshToken",
    frequency: const Duration(minutes: 1),
  );
}

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    return await AuthRepository.staticRefreshToken();
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;
  final _logger = AppLogger();

  bool redirectToSubscription = false;

  @override
  void initState() {
    super.initState();
    _initDeepLinking();
    initialization();
  }

  void initialization() async {
    await Future.delayed(const Duration(seconds: 3));
    FlutterNativeSplash.remove();
  }

  void _initDeepLinking() async {
    _appLinks = AppLinks();

    _appLinks.uriLinkStream.listen((Uri uri) {
      _logger.info('Received deep link: $uri');

      if (uri.toString().contains('success')) {
        redirectToSubscription = true;
        _logger.info('Payment success!');
      } else if (uri.toString().contains('cancel')) {
        redirectToSubscription = true;
        _logger.info('Payment cancelled.');
      }
    });

    // Optional: handle app launch with initial link
    // final initialUri = await _appLinks.getInitialLink();
    // if (initialUri != null) {
    //   _logger.info('Initial deep link: $initialUri');
    //   if (initialUri.toString().contains('success')) {
    //     _logger.info('Initial link: Payment success!');
    //   } else if (initialUri.toString().contains('cancel')) {
    //     _logger.info('Initial link: Payment cancelled.');
    //   }
    // }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (redirectToSubscription) {
        context.go('/subscriptions');
      }
    });
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider())
      ],
      child: ValueListenableBuilder(
        valueListenable: themeModeNotifier,
        builder: (context, ThemeMode currentMode, _) {
          return MaterialApp.router(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            debugShowCheckedModeBanner: false,
            title: 'Lifie',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color.fromARGB(255, 67, 145, 245),
              ),
              useMaterial3: true,
              textButtonTheme: TextButtonThemeData(
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => Colors.black,
                  ),
                ),
              ),
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color.fromARGB(255, 67, 145, 245),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
              textButtonTheme: TextButtonThemeData(
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => Colors.white,
                  ),
                ),
              ),
            ),
            themeMode: currentMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
