import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/video_timeline.dart';

class VideoMetadata {
  const VideoMetadata({
    required this.durationMs,
    required this.width,
    required this.height,
  });

  final int durationMs;
  final int width;
  final int height;
}

class VideoExportResult {
  const VideoExportResult({
    required this.durationMs,
    required this.fileSizeBytes,
  });

  final int durationMs;
  final int fileSizeBytes;
}

class VideoExportCancelledException implements Exception {
  const VideoExportCancelledException();

  @override
  String toString() => 'Video export was cancelled.';
}

/// Platform interface for native video inspection, thumbnail extraction,
/// multi-segment stitching, and backup exclusion.
abstract class VideoEditorBridge {
  Future<VideoMetadata> getMetadata(String sourcePath);

  Future<List<Uint8List?>> extractThumbnails({
    required String sourcePath,
    required List<int> timestampsMs,
    int maxWidth = 160,
  });

  Future<Uint8List?> extractSingleThumbnail({
    required String sourcePath,
    required int timestampMs,
    int maxWidth = 480,
  });

  Future<VideoExportResult> exportSegments({
    required String sourcePath,
    required String outputPath,
    required List<VideoClipSegment> segments,
    int maxShortSide = 1080,
    void Function(double progress)? onProgress,
  });

  Future<void> cancelExport();

  Future<void> setExcludedFromBackup(String directoryPath);
}

class MethodChannelVideoEditorBridge implements VideoEditorBridge {
  MethodChannelVideoEditorBridge({
    MethodChannel? methodChannel,
    EventChannel? progressChannel,
  })  : _methodChannel = methodChannel ??
            const MethodChannel(
              'com.studioschedules.nyc_dance_calendar/video_editor',
            ),
        _progressChannel = progressChannel ??
            const EventChannel(
              'com.studioschedules.nyc_dance_calendar/video_editor_progress',
            );

  final MethodChannel _methodChannel;
  final EventChannel _progressChannel;

  @override
  Future<VideoMetadata> getMetadata(String sourcePath) async {
    final map = await _methodChannel.invokeMapMethod<String, dynamic>(
      'getMetadata',
      {'sourcePath': sourcePath},
    );
    if (map == null) {
      throw StateError('Missing metadata for $sourcePath');
    }
    return VideoMetadata(
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      width: (map['width'] as num?)?.toInt() ?? 0,
      height: (map['height'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<List<Uint8List?>> extractThumbnails({
    required String sourcePath,
    required List<int> timestampsMs,
    int maxWidth = 160,
  }) async {
    final raw = await _methodChannel.invokeListMethod<dynamic>(
      'extractThumbnails',
      {
        'sourcePath': sourcePath,
        'timestampsMs': timestampsMs,
        'maxWidth': maxWidth,
      },
    );
    if (raw == null) {
      return List<Uint8List?>.filled(timestampsMs.length, null);
    }
    return raw.map((e) => e is Uint8List ? e : null).toList();
  }

  @override
  Future<Uint8List?> extractSingleThumbnail({
    required String sourcePath,
    required int timestampMs,
    int maxWidth = 480,
  }) async {
    return _methodChannel.invokeMethod<Uint8List>(
      'extractSingleThumbnail',
      {
        'sourcePath': sourcePath,
        'timestampMs': timestampMs,
        'maxWidth': maxWidth,
      },
    );
  }

  @override
  Future<VideoExportResult> exportSegments({
    required String sourcePath,
    required String outputPath,
    required List<VideoClipSegment> segments,
    int maxShortSide = 1080,
    void Function(double progress)? onProgress,
  }) async {
    StreamSubscription<dynamic>? sub;
    if (onProgress != null) {
      sub = _progressChannel.receiveBroadcastStream().listen((event) {
        if (event is num) {
          onProgress(event.toDouble().clamp(0.0, 1.0));
        }
      }, onError: (_) {});
    }
    try {
      final result = await _methodChannel.invokeMapMethod<String, dynamic>(
        'exportSegments',
        {
          'sourcePath': sourcePath,
          'outputPath': outputPath,
          'segments': segments.map((s) => s.toChannelMap()).toList(),
          'maxShortSide': maxShortSide,
        },
      );
      if (result == null) {
        throw StateError('Export returned null result');
      }
      return VideoExportResult(
        durationMs: (result['durationMs'] as num?)?.toInt() ?? 0,
        fileSizeBytes: (result['fileSizeBytes'] as num?)?.toInt() ?? 0,
      );
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED') {
        throw const VideoExportCancelledException();
      }
      rethrow;
    } finally {
      await sub?.cancel();
    }
  }

  @override
  Future<void> cancelExport() async {
    await _methodChannel.invokeMethod<void>('cancelExport');
  }

  @override
  Future<void> setExcludedFromBackup(String directoryPath) async {
    try {
      await _methodChannel.invokeMethod<void>(
        'setExcludedFromBackup',
        {'directoryPath': directoryPath},
      );
    } on MissingPluginException {
      // Safe no-op in headless/test environments.
    }
  }
}
