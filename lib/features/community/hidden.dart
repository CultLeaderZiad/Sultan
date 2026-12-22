import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cloud/community.dart';
import '../../data/providers.dart';

/// Posts and people this user chose not to see. Kept on the device.
class Hidden {
  const Hidden(this.posts, this.people);
  final Set<String> posts;
  final Set<String> people;

  bool hides(Post post) => posts.contains(post.id) || people.contains(post.uid);
}

final hiddenProvider = NotifierProvider<HiddenNotifier, Hidden>(
  HiddenNotifier.new,
);

class HiddenNotifier extends Notifier<Hidden> {
  @override
  Hidden build() {
    final prefs = ref.watch(prefsProvider);
    return Hidden(
      {...?prefs.getStringList('hiddenPosts')},
      {...?prefs.getStringList('hiddenPeople')},
    );
  }

  void hidePost(String id) => _save({...state.posts, id}, state.people);
  void hidePerson(String uid) => _save(state.posts, {...state.people, uid});

  void _save(Set<String> posts, Set<String> people) {
    state = Hidden(posts, people);
    ref.read(prefsProvider)
      ..setStringList('hiddenPosts', posts.toList())
      ..setStringList('hiddenPeople', people.toList());
  }
}
