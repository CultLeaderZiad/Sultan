import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../cloud/auth.dart';
import '../../cloud/community.dart';
import '../../cloud/session.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../account/account_screen.dart';
import 'hidden.dart';

extension TopicLabel on Topic {
  String label(AppLocalizations l) => switch (this) {
    Topic.tip => l.topicTip,
    Topic.question => l.topicQuestion,
    Topic.success => l.topicSuccess,
  };
}

final _postsProvider = StreamProvider.autoDispose.family<List<Post>, Topic?>(
  (ref, topic) =>
      ref.watch(communityProvider)?.watchPosts(topic: topic) ??
      const Stream.empty(),
);
final _likedProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, post) =>
      ref.watch(communityProvider)?.watchLiked(post) ?? const Stream.empty(),
);
final _commentsProvider = StreamProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, post) =>
          ref.watch(communityProvider)?.watchComments(post) ??
          const Stream.empty(),
    );

String timeAgo(BuildContext context, Format f, DateTime? time) {
  final l = context.l10n;
  if (time == null) return l.justNow;
  final age = DateTime.now().difference(time);
  if (age.inMinutes < 1) return l.justNow;
  if (age.inHours < 1) return l.minutesAgo(age.inMinutes);
  if (age.inDays < 1) return l.hoursAgo(age.inHours);
  return f.day(time);
}

/// Runs a community action and reports a failure in one place.
Future<bool> _attempt(BuildContext context, Future<void> action) async {
  try {
    await action;
    return true;
  } on Object catch (e) {
    if (context.mounted) notify(context, authMessage(context, e));
    return false;
  }
}

/// Opens [form] if the address is confirmed, otherwise asks to confirm it.
Future<void> _write(
  BuildContext context,
  WidgetRef ref,
  Widget form, {
  required String title,
}) {
  final account = ref.read(accountProvider).value;
  final verified = account?.verified ?? false;
  return showFormSheet(
    context,
    title: verified ? title : context.l10n.verifyFirst,
    child: verified ? form : _VerifyEmail(account?.email ?? ''),
  );
}

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  Topic? _topic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final signedIn = ref.watch(accountProvider).value != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.community)),
      floatingActionButton: signedIn
          ? FloatingActionButton.extended(
              onPressed: () =>
                  _write(context, ref, const _PostForm(), title: l.newPost),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l.newPost),
            )
          : null,
      body: SignedInOnly(child: _feed(context)),
    );
  }

  Widget _feed(BuildContext context) {
    final l = context.l10n;
    final posts = ref.watch(_postsProvider(_topic));
    final hidden = ref.watch(hiddenProvider);
    final visible = posts.value?.where((p) => !hidden.hides(p)).toList();
    return PageBody(
      bottom: 96,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final topic in [null, ...Topic.values])
              ChoiceChip(
                label: Text(topic?.label(l) ?? l.filterAll),
                selected: topic == _topic,
                onSelected: (_) => setState(() => _topic = topic),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (posts.hasError)
          EmptyState(title: l.authOffline)
        else if (visible == null)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          )
        else if (visible.isEmpty)
          EmptyState(title: l.noPosts, hint: l.noPostsHint)
        else
          TileGroup(
            children: [
              for (final p in visible) _PostTile(p, key: ValueKey(p.id)),
            ],
          ),
      ],
    );
  }
}

enum _Action { delete, report, hide }

class _PostTile extends ConsumerWidget {
  const _PostTile(this.post, {super.key});
  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final community = ref.watch(communityProvider);
    final mine = community?.uid == post.uid;
    final liked = ref.watch(_likedProvider(post.id)).value;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: post.author,
                        style: context.text.titleSmall,
                      ),
                      TextSpan(
                        text: '  ${timeAgo(context, f, post.createdAt)}',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<_Action>(
                tooltip: l.moreActions,
                icon: Icon(Icons.more_horiz, color: g.muted),
                onSelected: (a) => _act(context, ref, a),
                itemBuilder: (_) => [
                  if (mine)
                    PopupMenuItem(value: _Action.delete, child: Text(l.delete))
                  else ...[
                    PopupMenuItem(value: _Action.report, child: Text(l.report)),
                    PopupMenuItem(
                      value: _Action.hide,
                      child: Text(l.hidePerson(post.author)),
                    ),
                  ],
                ],
              ),
            ],
          ),
          Text(
            post.topic.label(l),
            style: context.text.labelMedium!.copyWith(color: g.turquoiseInk),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Text(post.body, style: context.text.bodyLarge),
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: liked == null
                    ? null
                    : () => _attempt(
                        context,
                        community!.setLiked(post.id, liked: !liked),
                      ),
                icon: Icon(
                  liked ?? false ? Icons.favorite : Icons.favorite_outline,
                  size: 20,
                  semanticLabel: l.likeAction,
                ),
                label: Text('${post.likes}'),
              ),
              TextButton.icon(
                onPressed: () => showFormSheet(
                  context,
                  title: l.comments,
                  child: _Comments(post),
                ),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(l.comments),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _act(BuildContext context, WidgetRef ref, _Action action) async {
    final l = context.l10n;
    final community = ref.read(communityProvider)!;
    final hidden = ref.read(hiddenProvider.notifier);
    switch (action) {
      case _Action.delete:
        final ok = await confirm(
          context,
          title: l.deletePostTitle,
          body: l.deletePostBody,
          action: l.delete,
          destructive: true,
        );
        if (ok && context.mounted) {
          await _attempt(context, community.deletePost(post.id));
        }
      case _Action.report:
        final sent = await _attempt(context, community.report(post.id));
        if (!sent) return;
        hidden.hidePost(post.id);
        if (context.mounted) notify(context, l.reported);
      case _Action.hide:
        hidden.hidePerson(post.uid);
        notify(context, l.personHidden(post.author));
    }
  }
}

class _Comments extends ConsumerStatefulWidget {
  const _Comments(this.post);
  final Post post;

  @override
  ConsumerState<_Comments> createState() => _CommentsState();
}

class _CommentsState extends ConsumerState<_Comments> {
  final _input = TextEditingController();
  var _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final name = ref.read(settingsProvider).name;
    final ok = await _attempt(
      context,
      ref
          .read(communityProvider)!
          .addComment(
            widget.post.id,
            author: name.isEmpty ? context.l10n.anonymous : name,
            body: body,
          ),
    );
    if (!mounted) return;
    if (ok) _input.clear();
    setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final community = ref.watch(communityProvider);
    final hidden = ref.watch(hiddenProvider);
    final comments = ref
        .watch(_commentsProvider(widget.post.id))
        .value
        ?.where((c) => !hidden.people.contains(c.uid))
        .toList();
    final account = ref.watch(accountProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (comments != null && comments.isEmpty)
          Text(l.noComments, style: context.text.bodySmall),
        for (final c in comments ?? const <Comment>[])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${c.author}  ${timeAgo(context, f, c.createdAt)}',
                        style: context.text.bodySmall,
                      ),
                      Text(c.body, style: context.text.bodyMedium),
                    ],
                  ),
                ),
                if (c.uid == community?.uid)
                  IconButton(
                    tooltip: l.delete,
                    icon: Icon(Icons.delete_outline, size: 20, color: g.muted),
                    onPressed: () => _attempt(
                      context,
                      community!.deleteComment(widget.post.id, c.id),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        if (account?.verified ?? false)
          TextField(
            controller: _input,
            maxLength: Community.maxComment,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: l.addComment,
              counterText: '',
              suffixIcon: IconButton(
                tooltip: l.send,
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.send),
              ),
            ),
          )
        else ...[
          Text(l.verifyFirst, style: context.text.titleSmall),
          const SizedBox(height: 4),
          _VerifyEmail(account?.email ?? '', closes: false),
        ],
      ],
    );
  }
}

class _PostForm extends ConsumerStatefulWidget {
  const _PostForm();

  @override
  ConsumerState<_PostForm> createState() => _PostFormState();
}

class _PostFormState extends ConsumerState<_PostForm> {
  final _form = GlobalKey<FormState>();
  final _body = TextEditingController();
  var _topic = Topic.tip;
  var _busy = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final name = ref.read(settingsProvider).name;
    final ok = await _attempt(
      context,
      ref
          .read(communityProvider)!
          .addPost(
            author: name.isEmpty ? context.l10n.anonymous : name,
            body: _body.text.trim(),
            topic: _topic,
          ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final t in Topic.values)
                ChoiceChip(
                  label: Text(t.label(l)),
                  selected: t == _topic,
                  onSelected: (_) => setState(() => _topic = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _body,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            maxLength: Community.maxPost,
            decoration: InputDecoration(hintText: l.postHint),
            validator: (v) => v!.trim().isEmpty ? l.postEmpty : null,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _publish,
            child: Text(l.publish),
          ),
        ],
      ),
    );
  }
}

class _VerifyEmail extends ConsumerWidget {
  const _VerifyEmail(this.email, {this.closes = true});
  final String email;

  /// Whether confirming closes the sheet this is shown in.
  final bool closes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.verifyHint('\u2066$email\u2069')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            var verified = false;
            final ok = await _attempt(
              context,
              auth.refreshVerification().then((v) => verified = v),
            );
            if (!ok || !context.mounted) return;
            if (!verified) return notify(context, l.verifyNotYet);
            if (closes) Navigator.pop(context);
          },
          child: Text(l.verifyDone),
        ),
        TextButton(
          onPressed: () async {
            final sent = await _attempt(
              context,
              auth.sendVerification(arabic: ref.read(settingsProvider).arabic),
            );
            if (sent && context.mounted) notify(context, l.verifySent);
          },
          child: Text(l.verifyResend),
        ),
      ],
    );
  }
}
