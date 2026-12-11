import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/models/user.dart';
import 'package:profil_mahasiswa/pages/edit_profile_page.dart';
import 'package:profil_mahasiswa/state/account_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeProfileService profiles;
  late AccountState account;

  setUp(() async {
    profiles = FakeProfileService();
    profiles.store['uid-budi@mail.com'] = const User(
      name: 'Budi',
      nim: '22A0000001',
      email: 'budi@mail.com',
      age: 20,
      role: 'Mahasiswa',
    );
    account = makeAccount(profiles: profiles);
    await account.login('budi@mail.com', 'rahasia1');
  });

  Future<void> openEdit(WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(home: launcher(const EditProfilePage()), account: account),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('form terisi dengan data profil saat ini', (tester) async {
    await openEdit(tester);

    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('menyimpan perubahan ke state dan Firestore', (tester) async {
    await openEdit(tester);

    await tester.enterText(find.byKey(const Key('edit_name')), 'Budi Baru');
    await tester.enterText(find.byKey(const Key('edit_age')), '22');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(account.currentUser?.name, 'Budi Baru');
    expect(account.currentUser?.age, 22);
    expect(profiles.updates.last['age'], 22);
    expect(find.byType(EditProfilePage), findsNothing);
  });

  testWidgets('usia bukan angka ditolak dan state tidak berubah', (tester) async {
    await openEdit(tester);

    await tester.enterText(find.byKey(const Key('edit_age')), 'abc');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(find.text('Usia harus berupa angka'), findsOneWidget);
    expect(account.currentUser?.age, 20);
    expect(find.byType(EditProfilePage), findsOneWidget);
  });

  testWidgets('usia di luar rentang ditolak', (tester) async {
    await openEdit(tester);

    await tester.enterText(find.byKey(const Key('edit_age')), '10');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(find.text('Usia harus antara 17 dan 100'), findsOneWidget);
  });
}
