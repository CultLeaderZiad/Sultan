import 'package:cloud_firestore/cloud_firestore.dart';

import 'cloud_store.dart';

enum Topic { tip, question, success }

class Post {
  const Post({
    required this.id,
    required this.uid,
    required this.author,
    required this.body,
    required this.topic,
    required this.likes,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String author;
  final String body;
  final Topic topic;
  final int likes;

  /// Null for the moment between posting and the server's answer.
  final DateTime? createdAt;
}

class Comment {
  const Comment({
    required this.id,
    required this.uid,
    required this.author,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String author;
  final String body;
  final DateTime? createdAt;
}

class Community {
  Community(this._db, this.uid);

  final FirebaseFirestore _db;
  final String uid;

  static const maxPost = 500;
  static const maxComment = 300;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _db.collection('posts');
  CollectionReference<Map<String, dynamic>> _comments(String post) =>
      _posts.doc(post).collection('comments');
  DocumentReference<Map<String, dynamic>> _like(String post) =>
      _posts.doc(post).collection('likes').doc(uid);

  Stream<List<Post>> watchPosts({Topic? topic, int limit = 50}) {
    Query<Map<String, dynamic>> query = _posts;
    if (topic != null) query = query.where('topic', isEqualTo: topic.name);
    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (s) => [
            for (final doc in s.docs)
              Post(
                id: doc.id,
                uid: doc['uid'] as String,
                author: doc['author'] as String,
                body: doc['body'] as String,
                topic: Topic.values.asNameMap()[doc['topic']] ?? Topic.question,
                likes: doc['likes'] as int,
                createdAt: (doc['createdAt'] as Timestamp?)?.toDate(),
              ),
          ],
        );
  }

  Stream<List<Comment>> watchComments(String post) =>
      _comments(post)
          .orderBy('createdAt')
          .limit(200)
          .snapshots()
          .map(
            (s) => [
              for (final doc in s.docs)
                Comment(
                  id: doc.id,
                  uid: doc['uid'] as String,
                  author: doc['author'] as String,
                  body: doc['body'] as String,
                  createdAt: (doc['createdAt'] as Timestamp?)?.toDate(),
                ),
            ],
          );

  Stream<bool> watchLiked(String post) =>
      _like(post).snapshots().map((d) => d.exists);

  Future<void> addPost({
    required String author,
    required String body,
    required Topic topic,
  }) => _posts.add({
    'uid': uid,
    'author': author,
    'body': body,
    'topic': topic.name,
    'likes': 0,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> addComment(
    String post, {
    required String author,
    required String body,
  }) => _comments(post).add({
    'uid': uid,
    'author': author,
    'body': body,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> deleteComment(String post, String comment) =>
      _comments(post).doc(comment).delete();

  /// The like and the counter change together. The rules reject either one
  /// without the other, so the count can't be faked.
  Future<void> setLiked(String post, {required bool liked}) {
    final batch = _db.batch();
    liked ? batch.set(_like(post), {'uid': uid}) : batch.delete(_like(post));
    batch.update(_posts.doc(post), {
      'likes': FieldValue.increment(liked ? 1 : -1),
    });
    return batch.commit();
  }

  /// One report per person per post. Only moderators can read them.
  Future<void> report(String post) =>
      _db.collection('reports').doc('${post}_$uid').set({
        'uid': uid,
        'postId': post,
        'createdAt': FieldValue.serverTimestamp(),
      });

  /// Firestore keeps subcollections when a document is deleted, so comments and
  /// likes go first.
  Future<void> deletePost(String post) async {
    final children = [
      ...(await _comments(post).get()).docs,
      ...(await _posts.doc(post).collection('likes').get()).docs,
    ];
    await commitInChunks(_db, [
      for (final d in children) (b) => b.delete(d.reference),
    ]);
    await _posts.doc(post).delete();
  }

  /// Everything this person wrote or liked, for account deletion.
  Future<void> deleteMine() async {
    final posts = await _posts.where('uid', isEqualTo: uid).get();
    for (final p in posts.docs) {
      await deletePost(p.id);
    }
    final comments = await _db
        .collectionGroup('comments')
        .where('uid', isEqualTo: uid)
        .get();
    await commitInChunks(_db, [
      for (final d in comments.docs) (b) => b.delete(d.reference),
    ]);
    final likes = await _db
        .collectionGroup('likes')
        .where('uid', isEqualTo: uid)
        .get();
    for (final d in likes.docs) {
      await setLiked(d.reference.parent.parent!.id, liked: false);
    }
  }
}
