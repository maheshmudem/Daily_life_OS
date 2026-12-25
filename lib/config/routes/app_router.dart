import 'package:go_router/go_router.dart';

import '../../features/navigation/presentation/pages/main_navigation_shell.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';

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
    ],
  );
}
