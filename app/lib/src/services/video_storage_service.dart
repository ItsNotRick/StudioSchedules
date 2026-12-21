import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/video_timeline.dart';
import 'video_editor_channel.dart';

typedef BaseDirProvider = Future<Directory> Function();

/// Manages app-private video files and thumbnails inside
/// `<ApplicationSupportDirectory>/videos/`.
class VideoStorageService {
  VideoStorageService({
    required this.bridge,
    BaseDirProvider? baseDirProvider,
  }) : _baseDirProvider = baseDirProvider ?? getApplicationSupportDirectory;

  final VideoEditorBridge bridge;
  final BaseDirProvider _baseDirProvider;
  final Random _random = Random();
  bool _backupExcluded = false;

  Future<Directory> ensureVideosDir() async {
    final baseDir = await _baseDirProvider();
    final videosDir = Directory(p.join(baseDir.path, 'videos'));
    if (!await videosDir.exists()) {
      await videosDir.create(recursive: true);
    }
    if (!_backupExcluded) {
      _backupExcluded = true;
      await bridge.setExcludedFromBackup(videosDir.path);
    }
    return videosDir;
  }

  Future<Directory> _ensureThumbsDir() async {
    final videosDir = await ensureVideosDir();
    final thumbsDir = Directory(p.join(videosDir.path, 'thumbs'));
    if (!await thumbsDir.exists()) {
      await thumbsDir.create(recursive: true);
    }
    return thumbsDir;
  }

  Future<File> videoFileFor(String fileName) async {
    final videosDir = await ensureVideosDir();
    return File(p.join(videosDir.path, p.basename(fileName)));
  }

  Future<File?> thumbnailFileFor(String? fileName) async {
    if (fileName == null || fileName.isEmpty) return null;
    final thumbsDir = await _ensureThumbsDir();
    return File(p.join(thumbsDir.path, p.basename(fileName)));
  }

  String _uniqueBaseName() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'vid_${ts}_$rand';
  }

  /// Exports [segments] from [sourcePath] into an app-private `.mp4` copy,
  /// generates a cover thumbnail, and returns relative filenames + metrics.
  Future<
      ({
        String videoFileName,
        String? thumbnailFileName,
        int durationMs,
        int fileSizeBytes,
      })> exportAndSaveCopy({
    required String sourcePath,
    required List<VideoClipSegment> segments,
    int maxShortSide = 1080,
    void Function(double progress)? onProgress,
  }) async {
    final videosDir = await ensureVideosDir();
    final thumbsDir = await _ensureThumbsDir();
    final baseName = _uniqueBaseName();
    final tmpFile = File(p.join(videosDir.path, '$baseName.tmp.mp4'));
    final finalFileName = '$baseName.mp4';
    final finalFile = File(p.join(videosDir.path, finalFileName));

    try {
      final exportResult = await bridge.exportSegments(
        sourcePath: sourcePath,
        outputPath: tmpFile.path,
        segments: segments,
        maxShortSide: maxShortSide,
        onProgress: onProgress,
      );

      if (!await tmpFile.exists()) {
        throw StateError('Export completed without creating ${tmpFile.path}');
      }
      await tmpFile.rename(finalFile.path);

      final durationMs = exportResult.durationMs > 0
          ? exportResult.durationMs
          : segments.fold<int>(0, (sum, s) => sum + s.outputDurationMs);
      final fileSizeBytes = exportResult.fileSizeBytes > 0
          ? exportResult.fileSizeBytes
          : await finalFile.length();

      String? thumbFileName;
      try {
        final thumbTimestamp = durationMs > 0 ? min(500, durationMs ~/ 4) : 0;
        final thumbBytes = await bridge.extractSingleThumbnail(
          sourcePath: finalFile.path,
          timestampMs: thumbTimestamp,
          maxWidth: 480,
        );
        if (thumbBytes != null && thumbBytes.isNotEmpty) {
          thumbFileName = '$baseName.jpg';
          final thumbFile = File(p.join(thumbsDir.path, thumbFileName));
          await thumbFile.writeAsBytes(thumbBytes, flush: true);
        }
      } catch (_) {
        // Thumbnail failure shouldn't fail saving the trimmed video itself.
        thumbFileName = null;
      }

      return (
        videoFileName: finalFileName,
        thumbnailFileName: thumbFileName,
        durationMs: durationMs,
        fileSizeBytes: fileSizeBytes,
      );
    } catch (_) {
      if (await tmpFile.exists()) {
        try {
          await tmpFile.delete();
        } catch (_) {}
      }
      if (await finalFile.exists()) {
        try {
          await finalFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Best-effort deletes the stored video and its thumbnail.
  Future<void> deleteVideoFiles({
    required String videoFileName,
    String? thumbnailFileName,
  }) async {
    try {
      final vFile = await videoFileFor(videoFileName);
      if (await vFile.exists()) {
        await vFile.delete();
      }
    } catch (_) {}

    try {
      final tFile = await thumbnailFileFor(thumbnailFileName);
      if (tFile != null && await tFile.exists()) {
        await tFile.delete();
      }
    } catch (_) {}
  }

  /// Safely deletes a temporary picker file only if it is outside `<videosDir>`.
  Future<void> deleteTempFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final videosDir = await ensureVideosDir();
      final canonicalVideos = p.normalize(videosDir.absolute.path);
      final target = File(path);
      final canonicalTarget = p.normalize(target.absolute.path);
      if (p.isWithin(canonicalVideos, canonicalTarget) ||
          canonicalTarget == canonicalVideos) {
        return;
      }
      if (await target.exists()) {
        await target.delete();
      }
    } catch (_) {}
  }

  /// Sweeps orphaned `.tmp.mp4` files left behind by interrupted exports.
  Future<void> cleanupOrphanTempFiles() async {
    try {
      final videosDir = await ensureVideosDir();
      await for (final entity in videosDir.list(followLinks: false)) {
        if (entity is File && entity.path.endsWith('.tmp.mp4')) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }
}
