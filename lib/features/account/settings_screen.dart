import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import 'auth_notifier.dart';
import 'profile_photo_tile.dart';
import 'settings_notifier.dart';

/// Profile and settings: photo, theme, the start query, About, sign out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Выйти из аккаунта?',
      message: 'Токен будет удалён с устройства.',
      confirmLabel: 'Выйти',
    );
    if (!sure || !context.mounted) return;
    await context.read<AuthNotifier>().signOut();
    if (!context.mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        children: [
          const ProfilePhotoTile(),
          const Divider(),
          ListTile(
            title: const Text('Тема'),
            subtitle: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Авто')),
                ButtonSegment(value: ThemeMode.light, label: Text('Светлая')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Тёмная')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) =>
                  context.read<SettingsNotifier>().setThemeMode(s.first),
            ),
          ),
          ListTile(
            title: const Text('Поиск при запуске'),
            trailing: DropdownButton<String>(
              value: settings.defaultQuery,
              items: [
                for (final q in SettingsNotifier.queries)
                  DropdownMenuItem(value: q, child: Text(q)),
              ],
              onChanged: (q) {
                if (q != null) {
                  context.read<SettingsNotifier>().setDefaultQuery(q);
                }
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('О приложении'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Выйти'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
