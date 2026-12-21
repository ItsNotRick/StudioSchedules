import 'package:flutter_test/flutter_test.dart';
import 'package:nyc_dance_calendar/src/domain/class_videos.dart';
import 'package:nyc_dance_calendar/src/domain/video_timeline.dart';

void main() {
  group('VideoTimelineState mark-in / mark-out', () {
    test('defaults exportSegments to full video when no clips are marked', () {
      const state = VideoTimelineState(totalDurationMs: 12000);
      expect(state.hasClips, isFalse);
      expect(state.exportSegments, hasLength(1));
      expect(state.exportSegments.single.startMs, 0);
      expect(state.exportSegments.single.endMs, 12000);
      expect(state.outputDurationMs, 12000);
    });

    test('sets arbitrary number of mark-in / mark-out clips in order', () {
      var state = const VideoTimelineState(totalDurationMs: 60000);
      state = state.markIn(5000);
      expect(state.pendingInMs, 5000);
      state = state.markOut(12000);
      expect(state.pendingInMs, isNull);
      expect(state.clips, hasLength(1));
      expect(state.clips[0].startMs, 5000);
      expect(state.clips[0].endMs, 12000);

      // Second and third clips (including earlier range stitched later)
      state = state.markIn(30000).markOut(40000);
      state = state.markIn(1000).markOut(3000);
      expect(state.clips, hasLength(3));
      expect(state.clips[1].startMs, 30000);
      expect(state.clips[2].startMs, 1000);
      expect(state.outputDurationMs, 7000 + 10000 + 2000);
    });

    test('swaps reversed mark-out before mark-in cleanly', () {
      var state = const VideoTimelineState(totalDurationMs: 30000);
      state = state.markIn(15000).markOut(8000);
      expect(state.clips, hasLength(1));
      expect(state.clips.single.startMs, 8000);
      expect(state.clips.single.endMs, 15000);

      // Also works when Mark Out is tapped first, then Mark In
      state = state.markOut(25000).markIn(20000);
      expect(state.clips, hasLength(2));
      expect(state.clips[1].startMs, 20000);
      expect(state.clips[1].endMs, 25000);
    });

    test('rejects clips shorter than minClipDurationMs', () {
      var state = const VideoTimelineState(totalDurationMs: 10000);
      state = state.markIn(1000).markOut(1100);
      expect(state.clips, isEmpty);
      expect(state.pendingInMs, isNull);
      expect(state.pendingOutMs, isNull);
    });

    test('supports update, remove, reorder, and undo/redo', () {
      var state = const VideoTimelineState(totalDurationMs: 30000)
          .markIn(1000)
          .markOut(4000)
          .markIn(10000)
          .markOut(15000);
      expect(state.clips, hasLength(2));
      expect(state.canUndo, isTrue);

      final firstId = state.clips.first.id;
      state = state.updateClip(firstId, startMs: 1500, endMs: 4500);
      expect(state.clips.first.startMs, 1500);
      expect(state.clips.first.endMs, 4500);

      state = state.reorderClip(0, 1);
      expect(state.clips.first.startMs, 10000);
      expect(state.clips.last.startMs, 1500);

      state = state.removeClip(firstId);
      expect(state.clips, hasLength(1));

      state = state.undo();
      expect(state.clips, hasLength(2));
      expect(state.canRedo, isTrue);

      state = state.redo();
      expect(state.clips, hasLength(1));
    });

    test('stitched preview advances across clips and stops at end', () {
      const clips = [
        VideoClipSegment(id: '1', startMs: 1000, endMs: 3000),
        VideoClipSegment(id: '2', startMs: 8000, endMs: 12000),
      ];

      final beforeStart = VideoTimelineState.stepStitchedPreview(
        clips: clips,
        clipIndex: 0,
        positionMs: 500,
      );
      expect(beforeStart.seekToMs, 1000);
      expect(beforeStart.clipIndex, 0);

      final insideFirst = VideoTimelineState.stepStitchedPreview(
        clips: clips,
        clipIndex: 0,
        positionMs: 2000,
      );
      expect(insideFirst.seekToMs, isNull);
      expect(insideFirst.shouldStop, isFalse);

      final endOfFirst = VideoTimelineState.stepStitchedPreview(
        clips: clips,
        clipIndex: 0,
        positionMs: 2980,
      );
      expect(endOfFirst.clipIndex, 1);
      expect(endOfFirst.seekToMs, 8000);

      final endOfLast = VideoTimelineState.stepStitchedPreview(
        clips: clips,
        clipIndex: 1,
        positionMs: 12000,
      );
      expect(endOfLast.shouldStop, isTrue);
    });

    test('supports duplicateClip, slowDownClip, speedUpClip, bounds, and undo/redo',
        () {
      var state = const VideoTimelineState(totalDurationMs: 30000)
          .markIn(1000)
          .markOut(5000); // 4000ms source span at 1.0x
      final origId = state.clips.single.id;
      expect(state.outputDurationMs, 4000);
      expect(state.clips.single.toChannelMap()['speed'], 1.0);

      // Slow down to 0.75x then 0.5x
      state = state.slowDownClip(origId);
      expect(state.clips.single.speed, 0.75);
      state = state.slowDownClip(origId);
      expect(state.clips.single.speed, 0.5);
      expect(state.outputDurationMs, 8000);
      expect(state.clips.single.toChannelMap()['speed'], 0.5);

      // Duplicate preserves startMs, endMs, speed, inserts immediately after
      state = state.duplicateClip(origId);
      expect(state.clips, hasLength(2));
      expect(state.clips[1].id, isNot(origId));
      expect(state.clips[1].startMs, 1000);
      expect(state.clips[1].endMs, 5000);
      expect(state.clips[1].speed, 0.5);
      expect(state.outputDurationMs, 16000);

      // Speed up copy to 2.0x and clamp at max
      final copyId = state.clips[1].id;
      for (var i = 0; i < 10; i++) {
        state = state.speedUpClip(copyId);
      }
      expect(state.clips[1].speed, 2.0);
      expect(state.clips[1].canSpeedUp, isFalse);
      expect(state.clips[1].outputDurationMs, 2000);
      expect(state.outputDurationMs, 10000);

      // Slow down original to min clamp
      for (var i = 0; i < 10; i++) {
        state = state.slowDownClip(origId);
      }
      expect(state.clips[0].speed, 0.25);
      expect(state.clips[0].canSlowDown, isFalse);

      // Undo reverts last speed change
      state = state.undo();
      expect(state.clips[0].speed, 0.5);
      state = state.redo();
      expect(state.clips[0].speed, 0.25);

      // Format helper
      expect(formatClipSpeed(0.25), '0.25x');
      expect(formatClipSpeed(0.5), '0.5x');
      expect(formatClipSpeed(0.75), '0.75x');
      expect(formatClipSpeed(1.0), '1x');
      expect(formatClipSpeed(1.25), '1.25x');
      expect(formatClipSpeed(1.5), '1.5x');
      expect(formatClipSpeed(2.0), '2x');
    });
  });
}
