import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyc_dance_calendar/src/data/database/app_database.dart';
import 'package:nyc_dance_calendar/src/domain/class_videos.dart';
import 'package:nyc_dance_calendar/src/domain/models.dart';
import 'package:nyc_dance_calendar/src/domain/video_timeline.dart';
import 'package:nyc_dance_calendar/src/services/video_editor_channel.dart';
import 'package:nyc_dance_calendar/src/services/video_storage_service.dart';
import 'package:path/path.dart' as p;

class _FakeBridge implements VideoEditorBridge {
  final List<String> excludedDirs = [];
  List<VideoClipSegment>? lastExportSegments;

  @override
  Future<VideoMetadata> getMetadata(String sourcePath) async =>
      const VideoMetadata(durationMs: 10000, width: 1080, height: 1920);

  @override
  Future<List<Uint8List?>> extractThumbnails({
    required String sourcePath,
    required List<int> timestampsMs,
    int maxWidth = 160,
  }) async =>
      List<Uint8List?>.filled(timestampsMs.length, null);

  @override
  Future<Uint8List?> extractSingleThumbnail({
    required String sourcePath,
    required int timestampMs,
    int maxWidth = 480,
  }) async =>
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);

  @override
  Future<VideoExportResult> exportSegments({
    required String sourcePath,
    required String outputPath,
    required List<VideoClipSegment> segments,
    int maxShortSide = 1080,
    void Function(double progress)? onProgress,
  }) async {
    lastExportSegments = segments;
    onProgress?.call(0.5);
    await File(outputPath).writeAsBytes([1, 2, 3, 4, 5], flush: true);
    onProgress?.call(1.0);
    final total = segments.fold<int>(0, (s, seg) => s + seg.durationMs);
    return VideoExportResult(durationMs: total, fileSizeBytes: 5);
  }

  @override
  Future<void> cancelExport() async {}

  @override
  Future<void> setExcludedFromBackup(String directoryPath) async {
    excludedDirs.add(directoryPath);
  }
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  tearDown(() => db.close());

  test('ClassVideosDao inserts, orders newest-first, updates label, and deletes',
      () async {
    const link = ClassVideoLink(
      templateId: 'bdc_hiphop',
      studioId: StudioId.bdc,
      weekday: DateTime.wednesday,
      startMin: 18 * 60 + 30,
      serviceDate: ServiceDate(2026, 11, 25),
      classTitle: 'Beginner Hip-Hop',
      instructor: 'Alex Rivera',
      instructorKey: 'alex rivera',
    );

    final first = await db.classVideosDao.insertVideo(
      link: link,
      label: 'First take',
      videoFileName: 'v1.mp4',
      thumbnailFileName: 'v1.jpg',
      durationMs: 12000,
      fileSizeBytes: 1024,
    );
    final second = await db.classVideosDao.insertVideo(
      link: link,
      label: '   ',
      videoFileName: 'v2.mp4',
      durationMs: 8000,
      fileSizeBytes: 2048,
    );

    final all = await db.classVideosDao.getAll();
    expect(all.map((v) => v.id), [second.id, first.id]);
    expect(all.first.label, isNull);
    expect(all.last.label, 'First take');
    expect(all.last.studioId, StudioId.bdc);
    expect(all.last.serviceDate, const ServiceDate(2026, 11, 25));

    await db.classVideosDao.updateLabel(second.id, '  Chorus combo  ');
    expect((await db.classVideosDao.getById(second.id))!.label, 'Chorus combo');

    await db.classVideosDao.updateLabel(second.id, '   ');
    expect((await db.classVideosDao.getById(second.id))!.label, isNull);

    await db.classVideosDao.deleteVideo(first.id);
    expect(await db.classVideosDao.getById(first.id), isNull);
    expect((await db.classVideosDao.getAll()).map((v) => v.id), [second.id]);
  });

  test('VideoStorageService exports copy, deletes files, and cleans orphan temps',
      () async {
    final tempRoot = await Directory.systemTemp.createTemp('video_storage_test_');
    addTearDown(() => tempRoot.delete(recursive: true));

    final bridge = _FakeBridge();
    final storage = VideoStorageService(
      bridge: bridge,
      baseDirProvider: () async => tempRoot,
    );

    final pickerSource = File(p.join(tempRoot.path, 'picked_temp.mov'));
    await pickerSource.writeAsBytes([9, 9, 9]);

    final saved = await storage.exportAndSaveCopy(
      sourcePath: pickerSource.path,
      segments: const [VideoClipSegment(id: 'c1', startMs: 1000, endMs: 4000)],
    );

    expect(bridge.excludedDirs, hasLength(1));
    expect(saved.videoFileName, endsWith('.mp4'));
    expect(saved.thumbnailFileName, endsWith('.jpg'));
    expect(saved.durationMs, 3000);
    expect(saved.fileSizeBytes, 5);

    final videoFile = await storage.videoFileFor(saved.videoFileName);
    final thumbFile = await storage.thumbnailFileFor(saved.thumbnailFileName);
    expect(await videoFile.exists(), isTrue);
    expect(await thumbFile!.exists(), isTrue);

    // Picker temp file outside videos/ is deleted; app-private copy is protected
    await storage.deleteTempFile(videoFile.path);
    expect(await videoFile.exists(), isTrue);
    await storage.deleteTempFile(pickerSource.path);
    expect(await pickerSource.exists(), isFalse);

    // Orphan .tmp.mp4 files are swept on cleanup
    final videosDir = await storage.ensureVideosDir();
    final orphan = File(p.join(videosDir.path, 'crashed.tmp.mp4'));
    await orphan.writeAsBytes([0]);
    await storage.cleanupOrphanTempFiles();
    expect(await orphan.exists(), isFalse);

    // Explicit delete removes both video and thumbnail
    await storage.deleteVideoFiles(
      videoFileName: saved.videoFileName,
      thumbnailFileName: saved.thumbnailFileName,
    );
    expect(await videoFile.exists(), isFalse);
    expect(await thumbFile.exists(), isFalse);
  });
}
