import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyc_dance_calendar/main.dart';
import 'package:nyc_dance_calendar/src/data/database/app_database.dart';
import 'package:nyc_dance_calendar/src/data/feed.dart';
import 'package:nyc_dance_calendar/src/domain/class_videos.dart';
import 'package:nyc_dance_calendar/src/domain/models.dart';
import 'package:nyc_dance_calendar/src/domain/video_timeline.dart';
import 'package:nyc_dance_calendar/src/services/video_editor_channel.dart';
import 'package:nyc_dance_calendar/src/services/video_picker_service.dart';
import 'package:nyc_dance_calendar/src/services/video_storage_service.dart';
import 'package:nyc_dance_calendar/src/state/providers.dart';
import 'package:nyc_dance_calendar/src/ui/class_videos.dart';
import 'package:nyc_dance_calendar/src/ui/video_editor_page.dart';
import 'package:nyc_dance_calendar/src/ui/video_playback_handle.dart';
import 'package:nyc_dance_calendar/src/ui/video_player_page.dart';
import 'package:nyc_dance_calendar/src/ui/views/videos_view.dart';
import 'package:path/path.dart' as p;

class _FakePlaybackHandle implements VideoPlaybackHandle {
  _FakePlaybackHandle(this.durationMs);

  final int durationMs;

  @override
  final ValueNotifier<VideoPlaybackSnapshot> state = ValueNotifier(
    const VideoPlaybackSnapshot(),
  );

  @override
  Future<void> initialize() async {
    state.value = VideoPlaybackSnapshot(
      isInitialized: true,
      duration: Duration(milliseconds: durationMs),
      aspectRatio: 9 / 16,
    );
  }

  @override
  Future<void> play() async {
    final s = state.value;
    state.value = VideoPlaybackSnapshot(
      isInitialized: s.isInitialized,
      isPlaying: true,
      isLooping: s.isLooping,
      playbackSpeed: s.playbackSpeed,
      position: s.position,
      duration: s.duration,
      aspectRatio: s.aspectRatio,
    );
  }

  @override
  Future<void> pause() async {
    final s = state.value;
    state.value = VideoPlaybackSnapshot(
      isInitialized: s.isInitialized,
      isPlaying: false,
      isLooping: s.isLooping,
      playbackSpeed: s.playbackSpeed,
      position: s.position,
      duration: s.duration,
      aspectRatio: s.aspectRatio,
    );
  }

  @override
  Future<void> seekTo(Duration position) async {
    final s = state.value;
    state.value = VideoPlaybackSnapshot(
      isInitialized: s.isInitialized,
      isPlaying: s.isPlaying,
      isLooping: s.isLooping,
      playbackSpeed: s.playbackSpeed,
      position: position,
      duration: s.duration,
      aspectRatio: s.aspectRatio,
    );
  }

  @override
  Future<void> setLooping(bool looping) async {
    final s = state.value;
    state.value = VideoPlaybackSnapshot(
      isInitialized: s.isInitialized,
      isPlaying: s.isPlaying,
      isLooping: looping,
      playbackSpeed: s.playbackSpeed,
      position: s.position,
      duration: s.duration,
      aspectRatio: s.aspectRatio,
    );
  }

  @override
  Future<void> setPlaybackSpeed(double speed) async {
    final s = state.value;
    state.value = VideoPlaybackSnapshot(
      isInitialized: s.isInitialized,
      isPlaying: s.isPlaying,
      isLooping: s.isLooping,
      playbackSpeed: speed,
      position: s.position,
      duration: s.duration,
      aspectRatio: s.aspectRatio,
    );
  }

  @override
  Widget buildVideoView() => const ColoredBox(color: Colors.black26);

  @override
  Future<void> dispose() async {
    state.dispose();
  }
}

class _FakeBridge implements VideoEditorBridge {
  List<VideoClipSegment>? lastSegments;
  int? lastMaxShortSide;

  @override
  Future<VideoMetadata> getMetadata(String sourcePath) async =>
      const VideoMetadata(durationMs: 30000, width: 1080, height: 1920);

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
      null;

  @override
  Future<VideoExportResult> exportSegments({
    required String sourcePath,
    required String outputPath,
    required List<VideoClipSegment> segments,
    int maxShortSide = 1080,
    void Function(double progress)? onProgress,
  }) async {
    lastSegments = segments;
    lastMaxShortSide = maxShortSide;
    onProgress?.call(1.0);
    File(outputPath).writeAsBytesSync([1, 2, 3, 4], flush: true);
    final duration = segments.fold<int>(0, (s, seg) => s + seg.durationMs);
    return VideoExportResult(durationMs: duration, fileSizeBytes: 4);
  }

  @override
  Future<void> cancelExport() async {}

  @override
  Future<void> setExcludedFromBackup(String directoryPath) async {}
}

/// Uses synchronous `dart:io` operations so `WidgetTester`'s `FakeAsync` zone
/// never stalls waiting for OS I/O callbacks.
class _SyncVideoStorageService extends VideoStorageService {
  _SyncVideoStorageService({
    required super.bridge,
    required this.baseDir,
  });

  final Directory baseDir;
  int _counter = 0;

  @override
  Future<Directory> ensureVideosDir() async {
    final videosDir = Directory(p.join(baseDir.path, 'videos'));
    if (!videosDir.existsSync()) {
      videosDir.createSync(recursive: true);
    }
    return videosDir;
  }

  @override
  Future<File> videoFileFor(String fileName) async {
    final videosDir = await ensureVideosDir();
    return File(p.join(videosDir.path, p.basename(fileName)));
  }

  @override
  Future<File?> thumbnailFileFor(String? fileName) async {
    if (fileName == null || fileName.isEmpty) return null;
    final videosDir = await ensureVideosDir();
    return File(p.join(videosDir.path, 'thumbs', p.basename(fileName)));
  }

  @override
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
    _counter++;
    final fileName = 'vid_test_$_counter.mp4';
    final outFile = File(p.join(videosDir.path, fileName));
    final res = await bridge.exportSegments(
      sourcePath: sourcePath,
      outputPath: outFile.path,
      segments: segments,
      maxShortSide: maxShortSide,
      onProgress: onProgress,
    );
    return (
      videoFileName: fileName,
      thumbnailFileName: null,
      durationMs: res.durationMs,
      fileSizeBytes: res.fileSizeBytes,
    );
  }

  @override
  Future<void> deleteVideoFiles({
    required String videoFileName,
    String? thumbnailFileName,
  }) async {
    final v = await videoFileFor(videoFileName);
    if (v.existsSync()) v.deleteSync();
    final t = await thumbnailFileFor(thumbnailFileName);
    if (t != null && t.existsSync()) t.deleteSync();
  }

  @override
  Future<void> deleteTempFile(String? path) async {
    if (path == null || path.isEmpty) return;
    final f = File(path);
    if (f.existsSync()) f.deleteSync();
  }

  @override
  Future<void> cleanupOrphanTempFiles() async {}
}

class _FakePicker implements VideoPickerService {
  _FakePicker(this.pathToReturn);
  final String? pathToReturn;

  @override
  Future<String?> pickVideoFromLibrary() async => pathToReturn;
}

class _FakeFeedNotifier extends FeedNotifier {
  _FakeFeedNotifier(this._feed);
  final Feed _feed;

  @override
  Future<Feed> build() async => _feed;
}

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late _FakeBridge bridge;
  late VideoStorageService storage;
  _FakePlaybackHandle? lastHandle;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    tempDir = Directory.systemTemp.createTempSync('class_videos_ui_test_');
    bridge = _FakeBridge();
    storage = _SyncVideoStorageService(bridge: bridge, baseDir: tempDir);
    lastHandle = null;
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  ClassSession makeSession() {
    final today = getTodayInNewYork();
    registerTemplates([
      const ClassTemplate(
        id: 'fixture_ballet',
        studioId: StudioId.bdc,
        title: 'Fixture Ballet',
        rawLevelLabel: 'BEGINNER',
        tier: Tier.beginner,
        primaryGenre: Genre.ballet,
        slots: [],
        description: '',
        catalogUrl: '',
      ),
    ]);
    return ClassSession(
      id: 'sess_1',
      templateId: 'fixture_ballet',
      studioId: StudioId.bdc,
      serviceDate: today,
      startMin: 18 * 60,
      endMin: 19 * 60 + 30,
      instructor: 'Ana Lopez',
      isSubstitute: false,
      status: SessionStatus.scheduled,
      bookingUrl: 'https://example.com',
    );
  }

  Widget buildApp(Feed feed, {String? pickedPath}) {
    return ProviderScope(
      overrides: [
        feedProvider.overrideWith(() => _FakeFeedNotifier(feed)),
        appDatabaseProvider.overrideWithValue(db),
        videoEditorBridgeProvider.overrideWithValue(bridge),
        videoStorageServiceProvider.overrideWithValue(storage),
        videoPickerServiceProvider.overrideWithValue(_FakePicker(pickedPath)),
        videoPlaybackFactoryProvider.overrideWithValue((file) {
          final handle = _FakePlaybackHandle(30000);
          lastHandle = handle;
          return handle;
        }),
      ],
      child: const NYCStudioCalendarApp(),
    );
  }

  testWidgets(
      'picks video from class sheet, marks/undoes/removes multiple clips, stitches on Done, and links back from Videos tab',
      (tester) async {
    final session = makeSession();
    final feed = Feed(
      today: session.serviceDate,
      windowStart: session.serviceDate.startOfWeek,
      sessions: [session],
      series: const [],
    );

    final sourceFile = File(p.join(tempDir.path, 'picked_video.mov'))
      ..writeAsBytesSync([7, 7, 7]);

    await tester.pumpWidget(buildApp(feed, pickedPath: sourceFile.path));
    await tester.pumpAndSettle();

    // Tap the class card directly to open detail sheet
    await tester.tap(find.text('Fixture Ballet'));
    await tester.pumpAndSettle();

    expect(find.byType(ClassVideosSection), findsOneWidget);
    await tester.ensureVisible(find.text('Add video').first);
    await tester.tap(find.text('Add video').first);
    await tester.pumpAndSettle();

    expect(find.byType(VideoEditorPage), findsOneWidget);

    // Clip 1: 2.0s -> 6.0s
    await lastHandle!.seekTo(const Duration(seconds: 2));
    await tester.pump();
    await tester.ensureVisible(find.text('Mark In'));
    await tester.tap(find.text('Mark In'));
    await tester.pump();
    await lastHandle!.seekTo(const Duration(seconds: 6));
    await tester.pump();
    await tester.ensureVisible(find.text('Mark Out'));
    await tester.tap(find.text('Mark Out'));
    await tester.pump();

    // Clip 2: 12.0s -> 20.0s
    await lastHandle!.seekTo(const Duration(seconds: 12));
    await tester.pump();
    await tester.tap(find.text('Mark In'));
    await tester.pump();
    await lastHandle!.seekTo(const Duration(seconds: 20));
    await tester.pump();
    await tester.tap(find.text('Mark Out'));
    await tester.pump();

    // Clip 3: 22.0s -> 25.0s, then test Undo & Redo & Remove
    await lastHandle!.seekTo(const Duration(seconds: 22));
    await tester.pump();
    await tester.tap(find.text('Mark In'));
    await tester.pump();
    await lastHandle!.seekTo(const Duration(seconds: 25));
    await tester.pump();
    await tester.tap(find.text('Mark Out'));
    await tester.pump();
    expect(find.textContaining('Marked clips (3)'), findsOneWidget);

    await tester.tap(find.byTooltip('Undo'));
    await tester.pump();
    expect(find.textContaining('Marked clips (2)'), findsOneWidget);

    await tester.tap(find.byTooltip('Redo'));
    await tester.pump();
    expect(find.textContaining('Marked clips (3)'), findsOneWidget);

    // Scroll clip list into view so all 3 clips are built, then delete the 3rd
    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'Optional title or note'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byTooltip('Remove clip'), findsNWidgets(3));
    await tester.ensureVisible(find.byTooltip('Remove clip').last);
    await tester.tap(find.byTooltip('Remove clip').last);
    await tester.pump();
    expect(find.textContaining('Marked clips (2)'), findsOneWidget);

    await tester.ensureVisible(
      find.widgetWithText(TextField, 'Optional title or note'),
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Optional title or note'),
      'Chorus combo',
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Returned to detail sheet with the newly saved video card
    expect(find.byType(VideoEditorPage), findsNothing);
    expect(find.text('Chorus combo'), findsOneWidget);
    expect(bridge.lastMaxShortSide, 1080);
    expect(bridge.lastSegments?.length, 2);
    expect(bridge.lastSegments?[0].startMs, 2000);
    expect(bridge.lastSegments?[0].endMs, 6000);
    expect(bridge.lastSegments?[1].startMs, 12000);
    expect(bridge.lastSegments?[1].endMs, 20000);
    expect(sourceFile.existsSync(), isFalse); // temp picker file cleaned up

    // Close sheet and switch to Videos tab
    Navigator.of(tester.element(find.byType(ClassVideosSection))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.byType(VideosView), findsOneWidget);
    expect(find.text('Chorus combo'), findsOneWidget);
    expect(find.textContaining('View class'), findsOneWidget);

    // Tapping View class links back to the class detail sheet
    await tester.tap(find.textContaining('View class'));
    await tester.pumpAndSettle();
    expect(find.byType(ClassVideosSection), findsOneWidget);
  });

  testWidgets('Videos tab handles off-schedule videos and VideoPlayerPage controls',
      (tester) async {
    final session = makeSession();
    final feed = Feed(
      today: session.serviceDate,
      windowStart: session.serviceDate.startOfWeek,
      sessions: [session],
      series: const [],
    );

    final videosDir = Directory(p.join(tempDir.path, 'videos'))
      ..createSync(recursive: true);
    final savedFile = File(p.join(videosDir.path, 'saved_off_schedule.mp4'))
      ..writeAsBytesSync([1, 2, 3]);

    await db.classVideosDao.insertVideo(
      link: const ClassVideoLink(
        templateId: 'old_template',
        studioId: StudioId.steps,
        weekday: DateTime.monday,
        startMin: 12 * 60,
        classTitle: 'Old Jazz Class',
        instructor: 'Former Teacher',
      ),
      label: 'Archive clip',
      videoFileName: 'saved_off_schedule.mp4',
      durationMs: 30000,
      fileSizeBytes: 3,
    );

    await tester.pumpWidget(buildApp(feed));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.text('Archive clip'), findsOneWidget);
    expect(find.text('Not on current schedule'), findsOneWidget);

    // Open VideoPlayerPage
    await tester.tap(find.text('Archive clip'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoPlayerPage), findsOneWidget);

    // Edit label
    await tester.tap(find.byTooltip('Edit title'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Updated clip title');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Updated clip title'), findsOneWidget);

    // Dance practice controls: speed, loop, mirror
    await tester.tap(find.text('0.5x'));
    await tester.pump();
    expect(lastHandle!.state.value.playbackSpeed, 0.5);

    await tester.tap(find.text('Loop'));
    await tester.pump();
    expect(lastHandle!.state.value.isLooping, isTrue);

    await tester.tap(find.text('Mirror'));
    await tester.pump();

    // Delete with confirmation
    await tester.tap(find.byTooltip('Delete video'));
    await tester.pumpAndSettle();
    expect(find.text('Delete video?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(VideoPlayerPage), findsNothing);
    expect(await db.classVideosDao.getAll(), isEmpty);
    expect(savedFile.existsSync(), isFalse);
  });

  testWidgets(
      'clip tile fits phone width without overflow and supports copy, slowdown, and speedup',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final session = makeSession();
    final feed = Feed(
      today: session.serviceDate,
      windowStart: session.serviceDate.startOfWeek,
      sessions: [session],
      series: const [],
    );

    final sourceFile = File(p.join(tempDir.path, 'picked_phone.mov'))
      ..writeAsBytesSync([7, 7, 7]);

    final link = ClassVideoLink.fromSession(session, getTemplate(session.templateId));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          feedProvider.overrideWith(() => _FakeFeedNotifier(feed)),
          appDatabaseProvider.overrideWithValue(db),
          videoEditorBridgeProvider.overrideWithValue(bridge),
          videoStorageServiceProvider.overrideWithValue(storage),
          videoPlaybackFactoryProvider.overrideWithValue((file) {
            final handle = _FakePlaybackHandle(120000);
            lastHandle = handle;
            return handle;
          }),
        ],
        child: MaterialApp(
          home: VideoEditorPage(
            sourcePath: sourceFile.path,
            link: link,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Mark a clip with longer timestamps (1:05.8 -> 1:45.8) to stress compact layout
    await lastHandle!.seekTo(const Duration(milliseconds: 65800));
    await tester.pump();
    await tester.tap(find.text('Mark In'));
    await tester.pump();
    await lastHandle!.seekTo(const Duration(milliseconds: 105800));
    await tester.pump();
    await tester.tap(find.text('Mark Out'));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'Optional title or note'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    // Compact range format without "Length:" label
    expect(find.text('1:05.8–1:45.8'), findsOneWidget);
    expect(find.textContaining('Length:'), findsNothing);
    expect(find.text('0:40.0'), findsOneWidget);
    expect(find.text('1x'), findsOneWidget);

    // Slow down clip 1 -> 0.75x -> 0.5x
    await tester.tap(find.byTooltip('Slow down clip').first);
    await tester.pump();
    await tester.tap(find.byTooltip('Slow down clip').first);
    await tester.pump();
    expect(find.text('0.5x'), findsOneWidget);
    expect(find.text('1:20.0'), findsOneWidget);

    // Copy clip -> now 2 clips (so Move up/down buttons appear alongside speed/copy/delete)
    await tester.tap(find.byTooltip('Copy clip').first);
    await tester.pump();
    expect(find.textContaining('Marked clips (2)'), findsOneWidget);
    expect(find.byTooltip('Move up'), findsNWidgets(2));
    expect(find.byTooltip('Move down'), findsNWidgets(2));

    // Speed up clip 2 -> 0.75x -> 1x -> 1.25x
    await tester.tap(find.byTooltip('Speed up clip').last);
    await tester.pump();
    await tester.tap(find.byTooltip('Speed up clip').last);
    await tester.pump();
    await tester.tap(find.byTooltip('Speed up clip').last);
    await tester.pump();
    expect(find.text('1.25x'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(bridge.lastSegments, hasLength(2));
    expect(bridge.lastSegments![0].startMs, 65800);
    expect(bridge.lastSegments![0].endMs, 105800);
    expect(bridge.lastSegments![0].speed, 0.5);
    expect(bridge.lastSegments![1].startMs, 65800);
    expect(bridge.lastSegments![1].endMs, 105800);
    expect(bridge.lastSegments![1].speed, 1.25);
    expect(tester.takeException(), isNull);
  });
}
