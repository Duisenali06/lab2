import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';

/// Version, build mode, environment, hosts, licences (R41).
/// PackageInfo is read once in main.dart, never in build.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static String get buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final info = context.read<PackageInfo>();
    final rows = {
      'Версия': '${info.version} (${info.buildNumber})',
      'Сборка': buildMode,
      'Окружение': Env.name,
      'Данные': Env.useFakes ? 'Fake (без сети)' : 'сервер',
      'Каталог': Env.omdbHost,
      'Брони': Env.bookingsHost.isEmpty ? '—' : Env.bookingsHost,
      'Вход': Env.authHost,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: ListView(
        children: [
          for (final row in rows.entries)
            ListTile(title: Text(row.key), subtitle: Text(row.value)),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Лицензии'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Киноафиша',
              applicationVersion: info.version,
            ),
          ),
        ],
      ),
    );
  }
}
