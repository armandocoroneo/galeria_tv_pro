import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../models/media_item.dart';

class StorageService {
  static const String internalRoot = '/storage/emulated/0';
  static const String wifiFolder = '/storage/emulated/0/Download/GaleriaTV';

  static Future<bool> requestPermissions() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  static Future<Directory> ensureWifiDirectory() async {
    final dir = Directory(wifiFolder);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<List<MediaItem>> getRootStorages() async {
    final List<MediaItem> roots = [];

    final internal = Directory(internalRoot);
    if (await internal.exists()) {
      roots.add(MediaItem(
        path: internal.path,
        name: 'Almacenamiento Interno',
        type: MediaType.folder,
        modified: DateTime.now(),
      ));
    }

    final storageDir = Directory('/storage');
    if (await storageDir.exists()) {
      try {
        for (final entity in storageDir.listSync()) {
          final name = entity.path.split('/').last;
          if (entity is Directory &&
              name != 'emulated' &&
              name != 'self' &&
              !name.startsWith('.')) {
            roots.add(MediaItem(
              path: entity.path,
              name: 'USB ($name)',
              type: MediaType.folder,
              modified: DateTime.now(),
            ));
          }
        }
      } catch (_) {}
    }

    return roots;
  }

  static Future<List<MediaItem>> listDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    if (!await dir.exists()) return [];

    final List<MediaItem> items = [];
    try {
      final entities = dir.listSync(followLinks: false);
      for (final entity in entities) {
        final item = MediaItem.fromEntity(entity);
        if (item != null) {
          items.add(item);
        }
      }
    } catch (_) {}

    items.sort((a, b) {
      if (a.isFolder && !b.isFolder) return -1;
      if (!a.isFolder && b.isFolder) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return items;
  }
}
