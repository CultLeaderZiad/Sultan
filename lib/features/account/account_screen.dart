import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../cloud/auth.dart';
import '../../cloud/session.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';

/// Shows [child] to signed-in users and explains itself to everyone else.
class SignedInOnly extends ConsumerWidget {
  const SignedInOnly({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(accountProvider).value != null) return child;
    final available = ref.watch(firebaseAvailableProvider);
    return PageBody(
      children: [
        const SizedBox(height: 16),
        available
            ? EmptyState(
                title: l.signInFirst,
                hint: l.accountHint,
                action: FilledButton(
                  onPressed: () => context.push('/account'),
                  child: Text(l.signIn),
                ),
              )
            : EmptyState(title: l.cloudOff, hint: l.cloudOffHint),
      ],
    );
  }
}

String authMessage(BuildContext context, Object error) {
  final l = context.l10n;
  return switch (authProblem(error)) {
    AuthProblem.wrong => l.authWrong,
    AuthProblem.inUse => l.authInUse,
    AuthProblem.weak => l.authWeak,
    AuthProblem.offline => l.authOffline,
    AuthProblem.tooMany => l.authMany,
    AuthProblem.cancelled || AuthProblem.other => l.authFailed,
  };
}

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final account = ref.watch(accountProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.account)),
      body: PageBody(
        children: [
          const SizedBox(height: 8),
          if (!ref.watch(firebaseAvailableProvider))
            EmptyState(title: l.cloudOff, hint: l.cloudOffHint)
          else if (account == null)
            const _SignInForm()
          else
            _Profile(account),
        ],
      ),
    );
  }
}

class _SignInForm extends ConsumerStatefulWidget {
  const _SignInForm();

  @override
  ConsumerState<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<_SignInForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _creating = false;
  var _hidden = true;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailOk =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object catch (e) {
      if (mounted && authProblem(e) != AuthProblem.cancelled) {
        setState(() => _error = authMessage(context, e));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final auth = ref.read(authProvider);
    final email = _email.text.trim();
    _run(
      () => _creating
          ? auth.signUp(
              email,
              _password.text,
              arabic: ref.read(settingsProvider).arabic,
            )
          : auth.signIn(email, _password.text),
    );
  }

  void _reset() {
    final l = context.l10n;
    if (!_emailOk) {
      setState(() => _error = l.invalidEmail);
      return;
    }
    final email = _email.text.trim();
    _run(() async {
      await ref
          .read(authProvider)
          .sendReset(email, arabic: ref.read(settingsProvider).arabic);
      if (mounted) notify(context, l.resetSent(email));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final auth = ref.watch(authProvider);
    final demo = ref.watch(settingsProvider.select((s) => s.demo));
    final hasRecords = ref.watch(entriesProvider).value?.isNotEmpty ?? false;
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.accountHint,
              style: context.text.bodyLarge!.copyWith(color: g.muted),
            ),
            const SizedBox(height: 20),
            TileGroup(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(labelText: l.email),
                        validator: (_) => _emailOk ? null : l.invalidEmail,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: _hidden,
                        autofillHints: [
                          _creating
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        textDirection: TextDirection.ltr,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: l.password,
                          helperText: _creating ? l.passwordRule : null,
                          suffixIcon: IconButton(
                            tooltip: l.password,
                            onPressed: () => setState(() => _hidden = !_hidden),
                            icon: Icon(
                              _hidden
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) => v!.length < (_creating ? 8 : 1)
                            ? l.passwordRule
                            : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _error!,
                            style: context.text.bodyMedium!.copyWith(
                              color: g.bole,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_creating ? l.signUp : l.signIn),
                      ),
                      if (auth.offersGoogle) ...[
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _busy
                              ? null
                              : () => _run(auth.signInWithGoogle),
                          child: Text(l.continueGoogle),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _creating = !_creating;
                                    _error = null;
                                  }),
                            child: Text(
                              _creating ? l.haveAccount : l.needAccount,
                            ),
                          ),
                          if (!_creating)
                            TextButton(
                              onPressed: _busy ? null : _reset,
                              child: Text(l.forgot),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasRecords)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Text(
                  demo ? l.demoNotUploaded : l.guestUploaded,
                  style: context.text.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Profile extends ConsumerWidget {
  const _Profile(this.account);
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    return TileGroup(
      children: [
        ListTile(
          leading: Icon(Icons.cloud_done_outlined, color: g.turquoiseInk),
          title: Text(l.syncedAs('\u2066${account.email}\u2069')),
        ),
        ListTile(
          leading: Icon(Icons.logout, color: g.muted),
          title: Text(l.signOut),
          onTap: () => _signOut(context, ref),
        ),
        ListTile(
          leading: Icon(Icons.delete_outline, color: g.bole),
          title: Text(
            l.deleteAccount,
            style: context.text.bodyLarge!.copyWith(color: g.bole),
          ),
          onTap: () => showFormSheet(
            context,
            title: l.deleteAccount,
            child: _DeleteAccount(account),
          ),
        ),
      ],
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final auth = ref.read(authProvider);
    if (await auth.signOut() || !context.mounted) return;
    final force = await confirm(
      context,
      title: l.unsyncedTitle,
      body: l.unsyncedBody,
      action: l.signOutAnyway,
      destructive: true,
    );
    if (force) await auth.signOut(force: true);
  }
}

class _DeleteAccount extends ConsumerStatefulWidget {
  const _DeleteAccount(this.account);
  final Account account;

  @override
  ConsumerState<_DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends ConsumerState<_DeleteAccount> {
  final _password = TextEditingController();
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider)
          .deleteAccount(
            password: widget.account.hasPassword ? _password.text : null,
          );
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.accountDeleted)));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = authMessage(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.deleteAccountBody),
        if (widget.account.hasPassword) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: true,
            textDirection: TextDirection.ltr,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: l.password,
              errorText: _error,
            ),
          ),
        ] else if (_error != null)
          Text(_error!, style: TextStyle(color: g.bole)),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: g.bole,
            foregroundColor: g.surface,
          ),
          onPressed: _busy ? null : _delete,
          child: Text(l.deleteAccount),
        ),
      ],
    );
  }
}
