import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/confirm_dialog.dart';
import 'settings_notifier.dart';

/// The profile photo: camera or gallery (R31).
///
/// The camera permission is asked at the tap, not at start, and every
/// status is handled. The gallery needs no permission: Android 13+ and iOS
/// open the system photo picker. On the web the browser asks by itself.
class ProfilePhotoTile extends StatelessWidget {
  const ProfilePhotoTile({super.key});

  Future<ImageSource?> _askSource(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Камера'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Галерея'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  /// true when the picker may open.
  Future<bool> _cameraAllowed(BuildContext context) async {
    if (kIsWeb) return true;
    final status = await Permission.camera.request();
    if (!context.mounted) return false;
    void say(String text) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(text)));
    switch (status) {
      case PermissionStatus.granted ||
          PermissionStatus.limited ||
          PermissionStatus.provisional:
        return true;
      case PermissionStatus.denied:
        say('Без доступа к камере фото не сделать');
        return false;
      case PermissionStatus.restricted:
        say('Камера запрещена на этом устройстве');
        return false;
      case PermissionStatus.permanentlyDenied:
        final open = await ConfirmDialog.show(
          context,
          title: 'Доступ к камере выключен',
          message: 'Включите его в настройках приложения.',
          confirmLabel: 'Открыть настройки',
        );
        if (open) await openAppSettings();
        return false;
    }
  }

  Future<void> _change(BuildContext context) async {
    final source = await _askSource(context);
    if (source == null || !context.mounted) return;
    if (source == ImageSource.camera && !await _cameraAllowed(context)) return;
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      imageQuality: 80,
    );
    if (file == null || !context.mounted) return; // Cancel → nothing changes
    await context.read<SettingsNotifier>().setPhoto(file);
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.select<SettingsNotifier, Uint8List?>((s) => s.photo);
    return ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        radius: 32,
        backgroundImage: photo == null ? null : MemoryImage(photo),
        child: photo == null ? const Icon(Icons.person, size: 32) : null,
      ),
      title: const Text('Фото профиля'),
      subtitle: const Text('Нажмите, чтобы изменить'),
      onTap: () => _change(context),
      trailing: photo == null
          ? null
          : IconButton(
              tooltip: 'Удалить фото',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => context.read<SettingsNotifier>().removePhoto(),
            ),
    );
  }
}
