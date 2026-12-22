import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import 'budgets_tab.dart';
import 'gamiya_tab.dart';
import 'goals_tab.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navPlan),
          bottom: TabBar(
            labelStyle: Theme.of(context).textTheme.labelLarge,
            unselectedLabelStyle: Theme.of(context).textTheme.labelLarge,
            tabs: [
              Tab(text: l.budgets),
              Tab(text: l.goals),
              Tab(text: l.gamiyat),
            ],
          ),
        ),
        body: const TabBarView(
          children: [BudgetsTab(), GoalsTab(), GamiyaTab()],
        ),
      ),
    );
  }
}
