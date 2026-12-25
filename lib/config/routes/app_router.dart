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
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => OnboardingPage(
          isReplay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
    ],
  );
}
