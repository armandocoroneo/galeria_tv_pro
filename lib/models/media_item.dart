import 'dart:io';

enum MediaType { folder, image, video }

class MediaItem {
  final String path;
  final String name;
  final MediaType type;
  final DateTime modified;

  const MediaItem({
    required this.path,
    required this.name,
    required this.type,
    required this.modified,
  });

  bool get isFolder => type == MediaType.folder;
  bool get isImage => type == MediaType.image;
  bool get isVideo => type == MediaType.video;

  static MediaItem? fromEntity(FileSystemEntity entity) {
    final name = entity.path.split(Platform.pathSeparator).last;
    if (name.startsWith('.')) return null;

    final stat = entity.statSync();
    if (entity is Directory) {
      return MediaItem(
        path: entity.path,
        name: name,
        type: MediaType.folder,
        modified: stat.modified,
      );
    }

    final ext = name.toLowerCase();
    MediaType? type;
    if (ext.endsWith('.jpg') ||
        ext.endsWith('.jpeg') ||
        ext.endsWith('.png') ||
        ext.endsWith('.webp')) {
      type = MediaType.image;
    } else if (ext.endsWith('.mp4') ||
        ext.endsWith('.mkv') ||
        ext.endsWith('.avi')) {
      type = MediaType.video;
    }

    if (type == null) return null;

    return MediaItem(
      path: entity.path,
      name: name,
      type: type,
      modified: stat.modified,
    );
  }
}
