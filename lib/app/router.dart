import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../data/providers.dart';
import '../features/account/account_screen.dart';
import '../features/advisor/advisor_screen.dart';
import '../features/community/community_screen.dart';
import '../features/home/home_screen.dart';
import '../features/invest/invest_screen.dart';
import '../features/learn/learn_screen.dart';
import '../features/more/more_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/sadaqah/sadaqah_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/zakat/zakat_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ValueNotifier(ref.read(settingsProvider).onboarded);
  ref.listen(
    settingsProvider.select((s) => s.onboarded),
    (_, next) => onboarded.value = next,
  );

  StatefulShellBranch branch(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );

  final router = GoRouter(
    refreshListenable: onboarded,
    redirect: (_, state) {
      final atWelcome = state.matchedLocation == '/welcome';
      if (!onboarded.value) return atWelcome ? null : '/welcome';
      return atWelcome ? '/' : null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/reports', builder: (_, _) => const ReportsScreen()),
      GoRoute(path: '/sadaqah', builder: (_, _) => const SadaqahScreen()),
      GoRoute(path: '/learn', builder: (_, _) => const LearnScreen()),
      GoRoute(path: '/account', builder: (_, _) => const AccountScreen()),
      GoRoute(path: '/advisor', builder: (_, _) => const AdvisorScreen()),
      GoRoute(path: '/community', builder: (_, _) => const CommunityScreen()),
      GoRoute(path: '/invest', builder: (_, _) => const InvestScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Shell(shell),
        branches: [
          branch('/', const HomeScreen()),
          branch('/entries', const TransactionsScreen()),
          branch('/plan', const PlanScreen()),
          branch('/zakat', const ZakatScreen()),
          branch('/more', const MoreScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    onboarded.dispose();
  });
  return router;
});

class _Shell extends StatelessWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final (icon, selected, label) in [
            (Icons.home_outlined, Icons.home, l.navHome),
            (Icons.swap_vert, Icons.swap_vert, l.navEntries),
            (Icons.flag_outlined, Icons.flag, l.navPlan),
            (
              Icons.volunteer_activism_outlined,
              Icons.volunteer_activism,
              l.navZakat,
            ),
            (Icons.menu, Icons.menu, l.navMore),
          ])
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: label,
            ),
        ],
      ),
    );
  }
}
