import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../state/account_state.dart';
import '../state/theme_state.dart';
import '../utils/app_color.dart';
import 'edit_profile_page.dart';
import 'history_page.dart';
import 'notes_page.dart';
import 'posts_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> confirmLogout(BuildContext context) async {
    final account = context.read<AccountState>();
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Keluar'),
          content: const Text('Apakah Anda ingin keluar dari akun ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await account.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Memuat profil...'),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.read<AccountState>().logout(),
                child: const Text('Keluar'),
              ),
            ],
          ),
        ),
      );
    }
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Colors.black : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.text;
    final subtextColor = isDark ? Colors.white70 : AppColors.secondaryText;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          Selector<AccountState, int>(
            selector: (context, s) => s.activities.length,
            builder: (context, count, child) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: const Icon(Icons.history, size: 16),
                label: Text('$count'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              accountName: Text(user.name),
              accountEmail: Text('${user.nim} | ${user.email}'),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfilePage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat Aktivitas'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud),
              title: const Text('Data Cloud'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PostsPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.sticky_note_2),
              title: const Text('Catatan Cloud'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotesPage()),
                );
              },
            ),
            Consumer<ThemeState>(
              builder: (context, theme, child) => SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: const Text('Mode Gelap'),
                value: theme.isDark,
                onChanged: (value) => context.read<ThemeState>().setDark(value),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Pengaturan'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () {
                Navigator.pop(context);
                confirmLogout(context);
              },
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: cardColor,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: isDark
                  ? const BorderSide(color: Color(0xFF333333))
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      initial,
                      style: const TextStyle(fontSize: 28, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(user.nim, style: TextStyle(color: subtextColor)),
                  Divider(
                    height: 24,
                    color: isDark ? const Color(0xFF333333) : null,
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.email,
                      color: isDark ? Colors.white70 : null,
                    ),
                    title: Text(user.email, style: TextStyle(color: textColor)),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.cake,
                      color: isDark ? Colors.white70 : null,
                    ),
                    title: Text(
                      '${user.age} tahun',
                      style: TextStyle(color: textColor),
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.school,
                      color: isDark ? Colors.white70 : null,
                    ),
                    title: Text(user.role, style: TextStyle(color: textColor)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profil'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EditProfilePage()),
            ),
          ),
        ],
      ),
    );
  }
}
