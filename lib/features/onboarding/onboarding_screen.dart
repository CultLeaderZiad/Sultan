import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/money.dart';
import '../../data/demo.dart';
import '../../data/providers.dart';
import '../prayer/prayer.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start({required bool demo}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final settings = ref.read(settingsProvider.notifier);
    if (demo) {
      final now = DateTime.now();
      await seedDemo(
        ref.read(storeProvider),
        now,
        arabic: ref.read(settingsProvider).arabic,
      );
      ref.read(zakatAssetsProvider.notifier).change(demoZakat(now));
    }
    settings.change(
      ref
          .read(settingsProvider)
          .copyWith(name: _name.text.trim(), onboarded: true, demo: demo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return Scaffold(
      backgroundColor: g.surface,
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          // The clock and battery sit on the panel, so they have to be light.
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: ColoredBox(
              color: g.panel,
              child: CustomPaint(
                painter: KhatamLattice(
                  color: Colors.white.withValues(alpha: .13),
                  cell: 72,
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Glaze.onPanel,
                            ),
                            onPressed: () => notifier.change(
                              settings.copyWith(arabic: !settings.arabic),
                            ),
                            child: Text(
                              settings.arabic ? 'English' : 'العربية',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Center(
                          child: CustomPaint(
                            size: Size.square(168),
                            painter: KhatamRosette(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l.welcomeTitle,
                          style: context.text.displayLarge!.copyWith(
                            color: Glaze.onPanel,
                            fontSize: 38,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l.welcomeBody,
                          style: context.text.bodyLarge!.copyWith(
                            color: Glaze.onPanelMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      maxLength: 30,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l.yourName,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Currency>(
                      isExpanded: true,
                      initialValue: settings.currency,
                      decoration: InputDecoration(labelText: l.currency),
                      items: [
                        for (final c in Currency.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text('${c.code}  ${c.arabicSymbol}'),
                          ),
                      ],
                      onChanged: (c) => notifier.change(
                        settings.copyWith(
                          currency: c,
                          city: City.capitalFor(c!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : () => _start(demo: false),
                      child: Text(l.start),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : () => _start(demo: true),
                      child: Text(l.startDemo),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.privacyNote,
                      style: context.text.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
