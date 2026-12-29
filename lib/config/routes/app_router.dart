import 'package:go_router/go_router.dart';

import '../../features/account/presentation/pages/account_page.dart';
import '../../features/account/presentation/pages/forgot_password_page.dart';
import '../../features/account/presentation/pages/recovery_code_page.dart';
import '../../features/account/presentation/pages/register_page.dart';
import '../../features/account/presentation/pages/server_connect_page.dart';
import '../../features/account/presentation/pages/sign_in_page.dart';
import '../../features/navigation/presentation/pages/main_navigation_shell.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';

GoRouter createRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        name: 'main',
        builder: (context, state) => const MainNavigationShell(),
      ),
      GoRoute(
        path: '/today',
        name: 'today',
        builder: (context, state) =>
            const MainNavigationShell(initialTabIndex: 0),
      ),
      GoRoute(
        path: '/planner',
        name: 'planner',
        builder: (context, state) =>
            const MainNavigationShell(initialTabIndex: 1),
      ),
      GoRoute(
        path: '/money',
        name: 'money',
        builder: (context, state) =>
            const MainNavigationShell(initialTabIndex: 2),
      ),
      GoRoute(
        path: '/notes',
        name: 'notes',
        builder: (context, state) =>
            const MainNavigationShell(initialTabIndex: 3),
      ),
      GoRoute(
        path: '/vault',
        name: 'vault',
        builder: (context, state) =>
            const MainNavigationShell(initialTabIndex: 4),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => OnboardingPage(
          isReplay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/account',
        name: 'account',
        builder: (context, state) => const AccountPage(),
      ),
      GoRoute(
        path: '/account/connect',
        name: 'account_connect',
        builder: (context, state) => const ServerConnectPage(),
      ),
      GoRoute(
        path: '/account/sign-in',
        name: 'account_sign_in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/account/register',
        name: 'account_register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/account/recovery-code',
        name: 'account_recovery_code',
        builder: (context, state) => const RecoveryCodePage(),
      ),
      GoRoute(
        path: '/account/forgot-password',
        name: 'account_forgot_password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
    ],
  );
}
