// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sqflite/sqflite.dart';
import 'package:profil_mahasiswa/models/draft.dart';
import 'package:profil_mahasiswa/models/post.dart';
import 'package:profil_mahasiswa/pages/welcome_page.dart';
import 'package:profil_mahasiswa/state/theme_state.dart';
import 'package:profil_mahasiswa/storage/database_helper.dart';
import 'package:profil_mahasiswa/storage/settings_storage.dart';

class FakeDatabaseHelper implements DatabaseHelper {
  @override
  Future<Database> get database => throw UnimplementedError();

  @override
  Future<void> replaceCachedPosts(List<Post> posts) async {}

  @override
  Future<List<Post>> getCachedPosts() async => [];

  @override
  Future<int> clearCachedPosts() async => 0;

  @override
  Future<int> countCachedPosts() async => 0;

  @override
  Future<int> insertDraft(Draft draft) async => 1;

  @override
  Future<List<Draft>> getPendingDrafts() async => [];

  @override
  Future<int> markDraftSynced(int id) async => 1;

  @override
  Future<int> countPendingDrafts() async => 0;
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Aplikasi Profil Mahasiswa smoke test', (
    WidgetTester tester,
  ) async {
    final theme = ThemeState(SettingsStorage());
    await theme.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: theme,
        child: const MaterialApp(home: WelcomePage()),
      ),
    );

    expect(find.text('Aplikasi Profil Mahasiswa'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });
}
