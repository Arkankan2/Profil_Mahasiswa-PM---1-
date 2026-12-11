import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  test('load membaca preferensi mode gelap', () async {
    final storage = FakeSettingsStorage()..dark = true;
    final theme = ThemeState(storage);

    await theme.load();

    expect(theme.isDark, isTrue);
    expect(theme.mode, ThemeMode.dark);
  });

  test('setDark mengubah mode, memberi tahu listener, dan menyimpan', () {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);
    var notified = 0;
    theme.addListener(() => notified++);

    theme.setDark(true);

    expect(theme.isDark, isTrue);
    expect(notified, 1);
    expect(storage.dark, isTrue);
  });

  test('setDark dengan nilai sama tidak memberi tahu listener', () {
    final theme = ThemeState(FakeSettingsStorage());
    var notified = 0;
    theme.addListener(() => notified++);

    theme.setDark(false);

    expect(notified, 0);
  });
}
