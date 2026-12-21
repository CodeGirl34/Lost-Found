import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

import 'models/app_user_profile.dart';
import 'models/category.dart';
import 'models/post.dart';
import 'screens/auth_gate.dart';
import 'screens/register_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LostAndFoundApp());
}

User? currentUser() {
  return FirebaseAuth.instance.currentUser;
}

Stream<User?> authStateChanges() {
  return FirebaseAuth.instance.authStateChanges();
}

Future<User?> register(String email, String password) async {
  await FirebaseAuth.instance
      .createUserWithEmailAndPassword(email: email, password: password)
      .then((value) {
    value.user!.sendEmailVerification();
  });
  return FirebaseAuth.instance.currentUser;
}

Future<void> signIn(String email, String password) async {
  await FirebaseAuth.instance
      .signInWithEmailAndPassword(email: email, password: password);
}

Future<void> signOut() async {
  _clearHiddenCache();
  await FirebaseAuth.instance.signOut();
}

Future<void> resendVerification() async {
  await FirebaseAuth.instance.currentUser!.sendEmailVerification();
}

Future<bool> checkEmailVerified() async {
  await FirebaseAuth.instance.currentUser!.reload();
  return FirebaseAuth.instance.currentUser!.emailVerified;
}

String friendlyError(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address looks off.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Pick a stronger password (8+ characters).';
      case 'too-many-requests':
        return 'Too many tries. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No connection. Check your internet.';
    }
    return e.message ?? 'Something went wrong.';
  }
  return 'Something went wrong: $e';
}

String newPostId(String type) {
  return '${type}_${DateTime.now().millisecondsSinceEpoch}';
}

List<Post> newestFirst(List<Post> posts) {
  posts.sort((a, b) => b.date.compareTo(a.date));
  return posts;
}

Future<void> addPost(Post post) async {
  await FirebaseFirestore.instance.collection("posts").doc(post.id).set({
    "type": post.type,
    "title": post.title,
    "description": post.description,
    "category": post.category,
    "location": post.location,
    "date": post.date,
    "contact": post.contact,
    "resolved": post.resolved,
    "ownerId": post.ownerId,
    "ownerEmail": post.ownerEmail,
    "photo": post.photo,
  });
}

Future<List<Post>> getOpenPosts(String type) async {
  List<Post> posts = [];
  await FirebaseFirestore.instance
      .collection("posts")
      .where("type", isEqualTo: type)
      .where("resolved", isEqualTo: false)
      .get()
      .then((value) {
    value.docs.forEach((element) {
      posts.add(Post.fromJson(element.id, element.data()));
    });
  });
  return withoutHidden(newestFirst(posts));
}

Future<List<Post>> getAllPosts() async {
  List<Post> posts = [];
  await FirebaseFirestore.instance.collection("posts").get().then((value) {
    value.docs.forEach((element) {
      posts.add(Post.fromJson(element.id, element.data()));
    });
  });
  return withoutHidden(newestFirst(posts));
}

Future<List<Post>> getMyPosts(String uid) async {
  List<Post> posts = [];
  await FirebaseFirestore.instance
      .collection("posts")
      .where("ownerId", isEqualTo: uid)
      .get()
      .then((value) {
    value.docs.forEach((element) {
      posts.add(Post.fromJson(element.id, element.data()));
    });
  });
  return newestFirst(posts);
}

Future<List<Post>> latestPosts(String fromDate, {int count = 5}) async {
  List<Post> posts = [];
  await FirebaseFirestore.instance
      .collection("posts")
      .orderBy("date", descending: true)
      .startAt([fromDate])
      .limit(count)
      .get()
      .then((value) {
    value.docs.forEach((element) {
      posts.add(Post.fromJson(element.id, element.data()));
    });
  });
  return withoutHidden(posts);
}

Future<List<Post>> getPostsInCategory(String category) async {
  List<Post> posts = [];
  await FirebaseFirestore.instance
      .collection("posts")
      .where("category", isEqualTo: category)
      .get()
      .then((value) {
    value.docs.forEach((element) {
      Post post = Post.fromJson(element.id, element.data());
      if (!post.resolved) posts.add(post);
    });
  });
  return withoutHidden(newestFirst(posts));
}

Future<void> markResolved(String postId) async {
  await FirebaseFirestore.instance
      .collection("posts")
      .doc(postId)
      .update({"resolved": true});
}

Future<void> updatePost(Post post) async {
  await FirebaseFirestore.instance.collection("posts").doc(post.id).update({
    "title": post.title,
    "description": post.description,
    "category": post.category,
    "location": post.location,
    "date": post.date,
    "contact": post.contact,
    "photo": post.photo,
  });
}

Future<void> deletePost(String postId) async {
  await FirebaseFirestore.instance.collection("posts").doc(postId).delete();
}

Future<List<Category>> getCategories() async {
  List<Category> custom = [];
  await FirebaseFirestore.instance.collection("categories").get().then((value) {
    value.docs.forEach((element) {
      custom.add(Category.fromJson(element.data()));
    });
  });
  custom.sort((a, b) => a.name.compareTo(b.name));

  return [
    ...Category.builtIn.where((c) => c != Category.other),
    ...custom,
    Category.other,
  ];
}

Future<void> addCategory(Category category) async {
  await FirebaseFirestore.instance
      .collection("categories")
      .doc(category.docId)
      .set({
    "name": category.name,
    "iconIndex": category.iconIndex,
    "colorIndex": category.colorIndex,
    "keywords": category.keywords.join(', '),
    "createdBy": category.createdBy,
  });
}

Future<void> deleteCategory(String docId) async {
  await FirebaseFirestore.instance.collection("categories").doc(docId).delete();
}

Future<UserProfile> getOrCreateProfile(String uid, String email) async {
  var doc = await FirebaseFirestore.instance.collection("users").doc(uid).get();
  if (doc.exists) return UserProfile.fromJson(uid, doc.data()!);

  String name = email.split('@').first;
  await FirebaseFirestore.instance.collection("users").doc(uid).set({
    "name": name,
    "email": email,
    "karma": 0,
  });
  return UserProfile(uid: uid, name: name, email: email);
}

Future<void> renameUser(String uid, String name) async {
  await FirebaseFirestore.instance
      .collection("users")
      .doc(uid)
      .update({"name": name});
}

Future<void> addKarma(String uid, int newKarma) async {
  await FirebaseFirestore.instance
      .collection("users")
      .doc(uid)
      .update({"karma": newKarma});
}

Set<String>? _blockedCache;
Set<String>? _hiddenCache;
String? _cacheUid;

void _clearHiddenCache() {
  _blockedCache = null;
  _hiddenCache = null;
  _cacheUid = null;
}

Future<void> _loadHiddenCache() async {
  final uid = currentUser()?.uid;
  if (uid == null) {
    _blockedCache = {};
    _hiddenCache = {};
    return;
  }
  if (_cacheUid == uid && _blockedCache != null) return;
  final doc =
      await FirebaseFirestore.instance.collection("users").doc(uid).get();
  final data = doc.data() ?? {};
  _blockedCache = Set<String>.from((data["blocked"] ?? []) as List);
  _hiddenCache = Set<String>.from((data["hidden"] ?? []) as List);
  _cacheUid = uid;
}

Future<List<Post>> withoutHidden(List<Post> posts) async {
  try {
    await _loadHiddenCache();
  } catch (_) {
    return posts;
  }
  posts.removeWhere((p) =>
      _blockedCache!.contains(p.ownerId) || _hiddenCache!.contains(p.id));
  return posts;
}

Future<void> reportPost(Post post, String reason) async {
  final me = currentUser()!;
  await FirebaseFirestore.instance.collection("reports").add({
    "postId": post.id,
    "postTitle": post.title,
    "postOwnerId": post.ownerId,
    "reason": reason,
    "reporterId": me.uid,
    "createdAt": FieldValue.serverTimestamp(),
  });
  await getOrCreateProfile(me.uid, me.email ?? '');
  await FirebaseFirestore.instance.collection("users").doc(me.uid).update({
    "hidden": FieldValue.arrayUnion([post.id]),
  });
  await _loadHiddenCache();
  _hiddenCache!.add(post.id);
}

Future<void> blockUser(String uid) async {
  final me = currentUser()!;
  await getOrCreateProfile(me.uid, me.email ?? '');
  await FirebaseFirestore.instance.collection("users").doc(me.uid).update({
    "blocked": FieldValue.arrayUnion([uid]),
  });
  await _loadHiddenCache();
  _blockedCache!.add(uid);
}

Future<void> deleteAccount(String password) async {
  final user = FirebaseAuth.instance.currentUser!;
  final credential = EmailAuthProvider.credential(
      email: user.email ?? '', password: password);
  await user.reauthenticateWithCredential(credential);

  final db = FirebaseFirestore.instance;
  final posts =
      await db.collection("posts").where("ownerId", isEqualTo: user.uid).get();
  for (final doc in posts.docs) {
    await doc.reference.delete();
  }
  final categories = await db
      .collection("categories")
      .where("createdBy", isEqualTo: user.uid)
      .get();
  for (final doc in categories.docs) {
    await doc.reference.delete();
  }
  await db.collection("users").doc(user.uid).delete();

  _clearHiddenCache();
  await user.delete();
}

class LostAndFoundApp extends StatelessWidget {
  const LostAndFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost & Found Campus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),

      builder: (context, child) => LayoutBuilder(
        builder: (context, box) => box.maxWidth <= 520
            ? child!
            : ColoredBox(
                color: AppTheme.cork,
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 430),
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                          vertical: BorderSide(color: AppTheme.ink, width: 2)),
                    ),
                    child: ClipRect(child: child),
                  ),
                ),
              ),
      ),

      routes: {
        '/register': (context) => const RegisterScreen(),
      },
    );
  }
}
