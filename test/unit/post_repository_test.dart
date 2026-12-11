import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/models/post.dart';
import 'package:profil_mahasiswa/services/post_repository.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeApiService api;
  late FakeDatabase db;
  late PostRepository repo;

  const posts = [
    Post(userId: 1, id: 1, title: 'A', body: 'a'),
    Post(userId: 1, id: 2, title: 'B', body: 'b'),
  ];

  setUp(() {
    api = FakeApiService();
    db = FakeDatabase();
    repo = PostRepository(api: api, db: db);
  });

  group('loadPosts', () {
    test('online: mengembalikan data server dan memperbarui cache', () async {
      api.posts = posts;

      final result = await repo.loadPosts();

      expect(result.fromCache, isFalse);
      expect(result.posts.length, 2);
      expect(db.cache.length, 2);
    });

    test('offline dengan cache: mengembalikan data cache', () async {
      db.cache = [posts.first];
      api.fail = true;

      final result = await repo.loadPosts();

      expect(result.fromCache, isTrue);
      expect(result.posts.single.id, 1);
    });

    test('offline tanpa cache: error diteruskan', () async {
      api.fail = true;

      await expectLater(repo.loadPosts(), throwsException);
    });
  });

  group('submitOrSaveDraft', () {
    test('online: terkirim dan tidak ada draf', () async {
      final created = await repo.submitOrSaveDraft('Judul', 'Isi');

      expect(created?.id, 101);
      expect(db.drafts, isEmpty);
    });

    test('offline: disimpan sebagai draf pending', () async {
      api.fail = true;

      final created = await repo.submitOrSaveDraft('Judul', 'Isi');

      expect(created, isNull);
      expect(await repo.pendingCount(), 1);
    });
  });

  group('syncDrafts', () {
    test('mengirim semua draf dan menandainya synced', () async {
      api.fail = true;
      await repo.submitOrSaveDraft('A', '1');
      await repo.submitOrSaveDraft('B', '2');
      api.fail = false;

      final count = await repo.syncDrafts();

      expect(count, 2);
      expect(await repo.pendingCount(), 0);
      expect(api.created.length, 2);
    });

    test('gagal: draf tetap pending untuk dicoba lagi', () async {
      api.fail = true;
      await repo.submitOrSaveDraft('A', '1');

      await expectLater(repo.syncDrafts(), throwsException);
      expect(await repo.pendingCount(), 1);
    });
  });
}
