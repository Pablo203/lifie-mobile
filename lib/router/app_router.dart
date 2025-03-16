import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/features/dashboard/dashboard.dart';
import 'package:lifie_mobile/pages/login.dart';
import 'package:lifie_mobile/pages/password_reset_request.dart';
import 'package:lifie_mobile/pages/register.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/password-reset-request',
      builder: (context, state) => const PasswordResetPage(),
    ),
    GoRoute(
        path: '/dashboard', builder: (context, state) => const DashboardPage())
  ],
);
