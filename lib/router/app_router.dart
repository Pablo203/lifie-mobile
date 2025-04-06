import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';
import 'package:lifie_mobile/features/dashboard/dashboard.dart';
import 'package:lifie_mobile/features/auth/presentation/login.dart';
import 'package:lifie_mobile/features/auth/presentation/password_reset_request.dart';
import 'package:lifie_mobile/features/auth/presentation/register.dart';

import 'package:lifie_mobile/data/services/auth_service.dart';
import 'package:lifie_mobile/features/finances/finances_routes.dart';
import 'package:lifie_mobile/features/subscriptions/subscriptions.dart';
import 'package:lifie_mobile/features/user_profile/user_profile.dart';

final GoRouter appRouter = GoRouter(
  redirect: (context, state) async {
    final loc = state.matchedLocation;

    final authGuardPaths = ['/dashboard', '/user-profile'];
    final loginGuardPaths = ['/', '/register', '/password-reset-request'];
    // final financesPaths = [];

    final isAccessTokenExpired =
        await AuthRepository(context).isAccessTokenExpired();
    final isLoggedIn = await AuthService().getIsLogged();

    if (loginGuardPaths.contains(loc) && isLoggedIn && !isAccessTokenExpired) {
      if (context.mounted) {
        await AuthRepository(context).refreshToken();
      }

      return '/dashboard';
    }

    if (authGuardPaths.contains(loc) && !isLoggedIn) {
      return '/';
    }

    // SubscriptionGuard (block premium areas if no subscription)
    // if (isLoggedIn() && loc.startsWith('/premium') && !hasSubscription()) {
    //   return '/subscribe';
    // }

    return null;
  },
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
        path: '/dashboard', builder: (context, state) => const DashboardPage()),
    GoRoute(
        path: '/subscriptions',
        builder: (context, state) => const SubscriptionsPage()),
    GoRoute(
        path: '/user-profile',
        builder: (context, state) => const UserProfilePage()),
    ...financesRoutes
  ],
);
