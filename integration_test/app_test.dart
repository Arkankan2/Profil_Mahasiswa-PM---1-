import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:profil_mahasiswa/pages/home_page.dart';
import 'package:profil_mahasiswa/pages/welcome_page.dart';
import 'package:profil_mahasiswa/state/account_state.dart';
import 'package:profil_mahasiswa/state/theme_state.dart';
import 'package:provider/provider.dart';
import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur registrasi, Home, dan logout berjalan end-to-end', (
    tester,
  ) async {
    final account = makeAccount();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: account),
          ChangeNotifierProvider.value(
            value: ThemeState(FakeSettingsStorage()),
          ),
        ],
        child: MaterialApp(
          home: Consumer<AccountState>(
            builder: (context, state, child) {
              return state.isLoggedIn ? const HomePage() : const WelcomePage();
            },
          ),
        ),
      ),
    );

    // 1. Welcome -> Register
    await tester.ensureVisible(find.byKey(const Key('welcome_register')));
    await tester.tap(find.byKey(const Key('welcome_register')));
    await tester.pumpAndSettle();

    // 2. Isi form dan daftar
    await tester.enterText(
      find.byKey(const Key('register_name')),
      'Budi Santoso',
    );
    await tester.enterText(
      find.byKey(const Key('register_nim')),
      '220000001',
    );
    await tester.enterText(
      find.byKey(const Key('register_email')),
      'budi@mail.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'Rahasia123',
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'Rahasia123',
    );
    final submitBtn = find.byKey(const Key('register_submit'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // 3. Home menampilkan data hasil registrasi
    expect(find.text('Budi Santoso'), findsOneWidget);

    // 4. Logout melalui Drawer
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pumpAndSettle();

    // 5. Kembali ke Welcome
    expect(find.byKey(const Key('welcome_register')), findsOneWidget);
  });
}
