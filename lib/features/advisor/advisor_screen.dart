import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../data/providers.dart';
import '../account/account_screen.dart';
import 'advisor.dart';

class AdvisorScreen extends StatelessWidget {
  const AdvisorScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.advisor)),
    body: const SignedInOnly(child: _Chat()),
  );
}

class _Message {
  _Message(this.text, {required this.mine});
  String text;
  final bool mine;
  bool failed = false;
}

class _Chat extends ConsumerStatefulWidget {
  const _Chat();

  @override
  ConsumerState<_Chat> createState() => _ChatState();
}

class _ChatState extends ConsumerState<_Chat> {
  final _input = TextEditingController();
  final _messages = <_Message>[];
  late final AdvisorChat _chat = ref.read(startChatProvider)(
    arabic: ref.read(settingsProvider).arabic,
  );
  var _share = false;
  var _waiting = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _ask(String question) async {
    final text = question.trim();
    if (text.isEmpty || _waiting) return;
    final answer = _Message('', mine: false);
    setState(() {
      _input.clear();
      _waiting = true;
      _messages
        ..add(_Message(text, mine: true))
        ..add(answer);
    });
    final prompt = _share
        ? '${monthSummary(ref.read(ledgerProvider), ref.read(nowProvider), ref.read(settingsProvider).currency)}\n$text'
        : text;
    try {
      await for (final piece in _chat.ask(prompt)) {
        if (!mounted) return;
        setState(() => answer.text += piece);
      }
      answer.failed = answer.text.isEmpty;
    } on Object {
      answer.failed = true;
    }
    if (mounted) setState(() => _waiting = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                reverse: true,
                padding: const EdgeInsets.all(16),
                children: [
                  if (_messages.isEmpty)
                    _Intro(onAsk: _ask)
                  else
                    for (final m in _messages.reversed) _Bubble(m),
                ],
              ),
            ),
            SwitchListTile(
              title: Text(l.advisorShare, style: context.text.bodyMedium),
              subtitle: Text(l.advisorShareHint, style: context.text.bodySmall),
              value: _share,
              onChanged: (v) => setState(() => _share = v),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 500,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _ask,
                  decoration: InputDecoration(
                    hintText: l.advisorAsk,
                    counterText: '',
                    fillColor: context.glaze.surface,
                    suffixIcon: IconButton(
                      tooltip: l.send,
                      onPressed: _waiting ? null : () => _ask(_input.text),
                      icon: const Icon(Icons.send),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onAsk});
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KhatamStar(size: 44, color: context.glaze.turquoise),
        const SizedBox(height: 12),
        Text(l.advisorHint, style: context.text.titleLarge),
        const SizedBox(height: 16),
        for (final q in [l.advisorQ1, l.advisorQ2, l.advisorQ3])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ActionChip(label: Text(q), onPressed: () => onAsk(q)),
          ),
        const SizedBox(height: 8),
        Text(l.advisorNote, style: context.text.bodySmall),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);
  final _Message message;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final mine = message.mine;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .82,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? g.panel : g.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: message.failed && message.text.isEmpty
            ? Text(
                l.advisorError,
                style: context.text.bodyMedium!.copyWith(color: g.bole),
              )
            : message.text.isEmpty
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: g.turquoise,
                ),
              )
            : SelectableText(
                message.text,
                style: context.text.bodyMedium!.copyWith(
                  color: mine ? Glaze.onPanel : g.ink,
                ),
              ),
      ),
    );
  }
}
