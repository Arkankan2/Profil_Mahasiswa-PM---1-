import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/models/user.dart';
import 'package:profil_mahasiswa/state/account_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeAuthService auth;
  late FakeProfileService profiles;
  late AccountState state;

  const profile = User(
    name: 'Budi',
    nim: '22A0000001',
    email: 'budi@mail.com',
    age: 20,
    role: 'Mahasiswa',
  );
  const uid = 'uid-budi@mail.com';

  setUp(() {
    auth = FakeAuthService();
    profiles = FakeProfileService();
    state = makeAccount(auth: auth, profiles: profiles);
  });

  group('register', () {
    test('berhasil: profil tersimpan dan pengguna login', () async {
      final error = await state.register(profile, 'rahasia1');

      expect(error, isNull);
      expect(state.currentUser, profile);
      expect(profiles.store[uid], profile);
      expect(state.activities.first, contains('Registrasi'));
    });

    test('gagal: email sudah terdaftar mengembalikan pesan', () async {
      auth.errorCode = 'email-already-in-use';

      final error = await state.register(profile, 'rahasia1');

      expect(error, 'Email sudah terdaftar');
      expect(state.currentUser, isNull);
      expect(profiles.store, isEmpty);
    });
  });

  group('login', () {
    test('berhasil memuat profil dari Firestore', () async {
      profiles.store[uid] = profile;

      final error = await state.login('budi@mail.com', 'rahasia1');

      expect(error, isNull);
      expect(state.currentUser?.name, 'Budi');
      expect(state.activities.first, contains('Login berhasil'));
    });

    test('gagal: kata sandi salah', () async {
      auth.errorCode = 'wrong-password';

      final error = await state.login('budi@mail.com', 'salah');

      expect(error, 'Email atau kata sandi salah');
      expect(state.isLoggedIn, isFalse);
      expect(state.activities, isEmpty);
    });

    test('profil tidak ditemukan memakai profil minimal dari email', () async {
      final error = await state.login('baru@mail.com', 'rahasia1');

      expect(error, isNull);
      expect(state.currentUser?.email, 'baru@mail.com');
      expect(state.currentUser?.nim, '-');
    });

    test('memberi tahu listener tepat satu kali', () async {
      var calls = 0;
      state.addListener(() => calls++);

      await state.login('budi@mail.com', 'rahasia1');

      expect(calls, 1);
    });
  });

  group('logout dan profil', () {
    setUp(() async {
      profiles.store[uid] = profile;
      await state.login('budi@mail.com', 'rahasia1');
    });

    test('logout mengosongkan currentUser dan memanggil auth', () async {
      await state.logout();

      expect(state.isLoggedIn, isFalse);
      expect(auth.logoutCalls, 1);
      expect(state.activities.first, contains('Logout'));
    });

    test('updateProfile mengubah state dan mengirim pembaruan', () {
      state.updateProfile(name: 'Budi Santoso', age: 21);

      expect(state.currentUser?.name, 'Budi Santoso');
      expect(state.currentUser?.nim, profile.nim);
      expect(profiles.updates.last['name'], 'Budi Santoso');
      expect(profiles.updates.last['uid'], uid);
    });

    test('updateProfile dengan nama kosong memicu assert', () {
      expect(
        () => state.updateProfile(name: ' ', age: 21),
        throwsAssertionError,
      );
    });
  });

  test('riwayat aktivitas dibatasi 20 entri terbaru', () {
    for (var i = 0; i < 25; i++) {
      state.recordActivity('aktivitas $i');
    }

    expect(state.activities.length, 20);
    expect(state.activities.first, contains('aktivitas 24'));
  });
}
