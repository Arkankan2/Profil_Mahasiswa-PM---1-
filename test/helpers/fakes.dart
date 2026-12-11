import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/models/draft.dart';
import 'package:profil_mahasiswa/models/post.dart';
import 'package:profil_mahasiswa/models/user.dart';
import 'package:profil_mahasiswa/services/api_service.dart';
import 'package:profil_mahasiswa/services/auth_service.dart';
import 'package:profil_mahasiswa/services/profile_service.dart';
import 'package:profil_mahasiswa/state/account_state.dart';
import 'package:profil_mahasiswa/state/theme_state.dart';
import 'package:profil_mahasiswa/storage/database_helper.dart';
import 'package:profil_mahasiswa/storage/settings_storage.dart';
import 'package:provider/provider.dart';

class FakeAuthService extends Fake implements AuthService {
  AuthUser? signedIn;
  String? errorCode;
  int logoutCalls = 0;

  @override
  AuthUser? get currentUser => signedIn;

  @override
  Future<AuthUser> register(String email, String password) async {
    _throwIfNeeded();
    return signedIn = AuthUser(uid: 'uid-$email', email: email);
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    _throwIfNeeded();
    return signedIn = AuthUser(uid: 'uid-$email', email: email);
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    signedIn = null;
  }

  void _throwIfNeeded() {
    final code = errorCode;
    if (code != null) throw fb.FirebaseAuthException(code: code);
  }
}

class FakeProfileService extends Fake implements ProfileService {
  final Map<String, User> store = {};
  final List<Map<String, Object?>> updates = [];
  bool failGet = false;

  @override
  Future<void> save(String uid, User profile) async {
    store[uid] = profile;
  }

  @override
  Future<User?> get(String uid) async {
    if (failGet) throw Exception('offline');
    return store[uid];
  }

  @override
  Future<void> update(String uid, Map<String, Object?> data) async {
    updates.add({'uid': uid, ...data});
  }

  @override
  Stream<User?> watch(String uid) => const Stream.empty();
}

class FakeApiService extends Fake implements ApiService {
  List<Post> posts = [];
  bool fail = false;
  final List<List<String>> created = [];

  @override
  Future<List<Post>> fetchPosts() async {
    if (fail) throw Exception('offline');
    return posts;
  }

  @override
  Future<Post> createPost(String title, String body) async {
    if (fail) throw Exception('offline');
    created.add([title, body]);
    return Post(userId: 1, id: 101, title: title, body: body);
  }
}

class FakeDatabase extends Fake implements DatabaseHelper {
  List<Post> cache = [];
  final List<Draft> drafts = [];
  int _nextId = 1;

  @override
  Future<void> replaceCachedPosts(List<Post> posts) async {
    cache = List.of(posts);
  }

  @override
  Future<List<Post>> getCachedPosts() async => List.of(cache);

  @override
  Future<int> insertDraft(Draft draft) async {
    final id = _nextId++;
    drafts.add(
      Draft(
        id: id,
        title: draft.title,
        body: draft.body,
        createdAt: draft.createdAt,
      ),
    );
    return id;
  }

  @override
  Future<List<Draft>> getPendingDrafts() async {
    return drafts.where((d) => !d.synced).toList();
  }

  @override
  Future<int> markDraftSynced(int id) async {
    final i = drafts.indexWhere((d) => d.id == id);
    final d = drafts[i];
    drafts[i] = Draft(
      id: id,
      title: d.title,
      body: d.body,
      createdAt: d.createdAt,
      synced: true,
    );
    return 1;
  }

  @override
  Future<int> countPendingDrafts() async {
    return drafts.where((d) => !d.synced).length;
  }
}

class FakeSettingsStorage extends Fake implements SettingsStorage {
  bool dark = false;

  @override
  Future<bool> getDarkMode() async => dark;

  @override
  Future<void> setDarkMode(bool value) async {
    dark = value;
  }
}

AccountState makeAccount({
  FakeAuthService? auth,
  FakeProfileService? profiles,
}) {
  return AccountState(
    auth: auth ?? FakeAuthService(),
    profiles: profiles ?? FakeProfileService(),
    tokenProvider: () async => null,
  );
}

Widget buildTestApp({
  required Widget home,
  required AccountState account,
  ThemeState? theme,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: account),
      ChangeNotifierProvider.value(
        value: theme ?? ThemeState(FakeSettingsStorage()),
      ),
    ],
    child: MaterialApp(home: home),
  );
}

/// Halaman awal berisi satu tombol yang membuka [page]. Dengan cara ini
/// Navigator.pop() pada [page] tidak mengosongkan stack navigasi.
Widget launcher(Widget page) {
  return Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
}
