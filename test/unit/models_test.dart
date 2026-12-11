import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/models/draft.dart';
import 'package:profil_mahasiswa/models/post.dart';
import 'package:profil_mahasiswa/models/user.dart';

void main() {
  const user = User(
    name: 'Budi',
    nim: '22A0000001',
    email: 'budi@mail.com',
    age: 20,
    role: 'Mahasiswa',
  );

  group('User', () {
    test('copyWith hanya mengganti field yang diberikan', () {
      final updated = user.copyWith(name: 'Budi S', age: 21);

      expect(updated.name, 'Budi S');
      expect(updated.age, 21);
      expect(updated.nim, user.nim);
      expect(updated.email, user.email);
    });

    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final restored = User.fromMap(user.toMap());

      expect(restored.name, user.name);
      expect(restored.nim, user.nim);
      expect(restored.email, user.email);
      expect(restored.age, user.age);
      expect(restored.role, user.role);
    });

    test('toMap tidak memuat kata sandi', () {
      expect(user.toMap().containsKey('password'), isFalse);
    });

    test('fromMap menerima usia bertipe num dari Firestore', () {
      final map = {...user.toMap(), 'age': 20.0};
      expect(User.fromMap(map).age, 20);
    });
  });

  group('Post', () {
    test('fromJson membaca seluruh field', () {
      final post = Post.fromJson({
        'userId': 1,
        'id': 7,
        'title': 'Judul',
        'body': 'Isi',
      });

      expect(post.id, 7);
      expect(post.userId, 1);
      expect(post.title, 'Judul');
    });

    test('toJson tidak mengirim id karena dibuat server', () {
      const post = Post(userId: 1, id: 7, title: 'Judul', body: 'Isi');
      expect(post.toJson().containsKey('id'), isFalse);
    });

    test('toMap lalu fromMap konsisten untuk cache SQLite', () {
      const post = Post(userId: 2, id: 9, title: 'A', body: 'B');
      final restored = Post.fromMap(post.toMap());

      expect(restored.id, 9);
      expect(restored.userId, 2);
    });
  });

  group('Draft', () {
    test('synced disimpan sebagai 0 atau 1', () {
      const pending = Draft(title: 'A', body: 'B', createdAt: 't');
      const done = Draft(title: 'A', body: 'B', createdAt: 't', synced: true);

      expect(pending.toMap()['synced'], 0);
      expect(done.toMap()['synced'], 1);
    });

    test('fromMap mengembalikan status synced sebagai bool', () {
      final draft = Draft.fromMap({
        'id': 3,
        'title': 'A',
        'body': 'B',
        'created_at': 't',
        'synced': 1,
      });

      expect(draft.synced, isTrue);
      expect(draft.id, 3);
    });
  });
}
