import 'dart:math' as math;

/// One marked `[startMs, endMs]` clip range inside a source video.
class VideoClipSegment {
  const VideoClipSegment({
    required this.id,
    required this.startMs,
    required this.endMs,
    this.speed = 1.0,
  }) : assert(startMs >= 0 && endMs > startMs && speed > 0);

  /// Discrete playback/export speed multipliers supported per clip.
  static const List<double> speedSteps = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0,
  ];

  final String id;
  final int startMs;
  final int endMs;
  final double speed;

  /// Source span duration in milliseconds (before speed adjustment).
  int get durationMs => endMs - startMs;

  /// Effective duration in milliseconds after applying [speed].
  int get outputDurationMs => ((endMs - startMs) / speed).round();

  bool get canSlowDown => speed > speedSteps.first;
  bool get canSpeedUp => speed < speedSteps.last;

  VideoClipSegment copyWith({int? startMs, int? endMs, double? speed}) =>
      VideoClipSegment(
        id: id,
        startMs: startMs ?? this.startMs,
        endMs: endMs ?? this.endMs,
        speed: speed ?? this.speed,
      );

  Map<String, num> toChannelMap() => {
        'startMs': startMs,
        'endMs': endMs,
        'speed': speed,
      };

  @override
  bool operator ==(Object other) =>
      other is VideoClipSegment &&
      other.id == id &&
      other.startMs == startMs &&
      other.endMs == endMs &&
      other.speed == speed;

  @override
  int get hashCode => Object.hash(id, startMs, endMs, speed);
}

/// Immutable editor timeline state supporting an arbitrary number of
/// mark-in / mark-out clip segments stitched in order, plus undo/redo.
class VideoTimelineState {
  const VideoTimelineState({
    required this.totalDurationMs,
    this.clips = const [],
    this.pendingInMs,
    this.pendingOutMs,
    this.undoStack = const [],
    this.redoStack = const [],
    this.nextClipNumber = 1,
  });

  /// Minimum allowed duration for any marked clip (200 ms).
  static const int minClipDurationMs = 200;

  final int totalDurationMs;
  final List<VideoClipSegment> clips;
  final int? pendingInMs;
  final int? pendingOutMs;
  final List<List<VideoClipSegment>> undoStack;
  final List<List<VideoClipSegment>> redoStack;
  final int nextClipNumber;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
  bool get hasClips => clips.isNotEmpty;

  /// Segments that will be exported on "Done": all marked clips in order,
  /// or the full video `[0, totalDurationMs]` when no clips were marked.
  List<VideoClipSegment> get exportSegments {
    if (clips.isNotEmpty) return clips;
    if (totalDurationMs <= 0) return const [];
    return [
      VideoClipSegment(
        id: 'full',
        startMs: 0,
        endMs: totalDurationMs,
      ),
    ];
  }

  /// Total duration of the stitched output in milliseconds.
  int get outputDurationMs =>
      exportSegments.fold(0, (sum, seg) => sum + seg.outputDurationMs);

  int _clamp(int ms) => math.max(0, math.min(totalDurationMs, ms));

  /// Sets Mark-In at [positionMs]. If Mark-Out is already pending and forms
  /// a valid clip (>= [minClipDurationMs]), immediately commits the clip.
  VideoTimelineState markIn(int positionMs) {
    final pos = _clamp(positionMs);
    if (pendingOutMs != null) {
      return _commitRange(pos, pendingOutMs!);
    }
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: clips,
      pendingInMs: pos,
      pendingOutMs: null,
      undoStack: undoStack,
      redoStack: redoStack,
      nextClipNumber: nextClipNumber,
    );
  }

  /// Sets Mark-Out at [positionMs]. If Mark-In is already pending and forms
  /// a valid clip (>= [minClipDurationMs]), immediately commits the clip.
  /// If Mark-In wasn't set, stores [pendingOutMs] so marking In commits it.
  VideoTimelineState markOut(int positionMs) {
    final pos = _clamp(positionMs);
    if (pendingInMs != null) {
      return _commitRange(pendingInMs!, pos);
    }
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: clips,
      pendingInMs: null,
      pendingOutMs: pos,
      undoStack: undoStack,
      redoStack: redoStack,
      nextClipNumber: nextClipNumber,
    );
  }

  VideoTimelineState _commitRange(int a, int b) {
    final start = math.min(_clamp(a), _clamp(b));
    final end = math.max(_clamp(a), _clamp(b));
    if (end - start < minClipDurationMs) {
      return clearPendingMarks();
    }
    final clip = VideoClipSegment(
      id: 'clip_$nextClipNumber',
      startMs: start,
      endMs: end,
    );
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: [...clips, clip],
      pendingInMs: null,
      pendingOutMs: null,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber + 1,
    );
  }

  /// Explicitly adds a validated clip `[startMs, endMs]`.
  VideoTimelineState addClip(int startMs, int endMs) =>
      _commitRange(startMs, endMs);

  /// Updates the start/end bounds of clip [id]. No-ops if not found or invalid.
  VideoTimelineState updateClip(String id, {int? startMs, int? endMs}) {
    final index = clips.indexWhere((c) => c.id == id);
    if (index == -1) return this;
    final current = clips[index];
    final nextStart = _clamp(startMs ?? current.startMs);
    final nextEnd = _clamp(endMs ?? current.endMs);
    if (nextEnd - nextStart < minClipDurationMs) return this;
    if (nextStart == current.startMs && nextEnd == current.endMs) return this;

    final nextClips = [...clips];
    nextClips[index] = current.copyWith(startMs: nextStart, endMs: nextEnd);
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: nextClips,
      pendingInMs: pendingInMs,
      pendingOutMs: pendingOutMs,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber,
    );
  }

  /// Duplicates clip [id] right after its current position (undoable).
  VideoTimelineState duplicateClip(String id) {
    final index = clips.indexWhere((c) => c.id == id);
    if (index == -1) return this;
    final original = clips[index];
    final copy = VideoClipSegment(
      id: 'clip_$nextClipNumber',
      startMs: original.startMs,
      endMs: original.endMs,
      speed: original.speed,
    );
    final nextClips = [...clips]..insert(index + 1, copy);
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: nextClips,
      pendingInMs: pendingInMs,
      pendingOutMs: pendingOutMs,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber + 1,
    );
  }

  /// Steps clip [id]'s speed down to the next lower value in [VideoClipSegment.speedSteps].
  VideoTimelineState slowDownClip(String id) {
    final index = clips.indexWhere((c) => c.id == id);
    if (index == -1) return this;
    final current = clips[index];
    double? target;
    for (final step in VideoClipSegment.speedSteps.reversed) {
      if (step < current.speed - 0.001) {
        target = step;
        break;
      }
    }
    if (target == null) return this;
    final nextClips = [...clips];
    nextClips[index] = current.copyWith(speed: target);
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: nextClips,
      pendingInMs: pendingInMs,
      pendingOutMs: pendingOutMs,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber,
    );
  }

  /// Steps clip [id]'s speed up to the next higher value in [VideoClipSegment.speedSteps].
  VideoTimelineState speedUpClip(String id) {
    final index = clips.indexWhere((c) => c.id == id);
    if (index == -1) return this;
    final current = clips[index];
    double? target;
    for (final step in VideoClipSegment.speedSteps) {
      if (step > current.speed + 0.001) {
        target = step;
        break;
      }
    }
    if (target == null) return this;
    final nextClips = [...clips];
    nextClips[index] = current.copyWith(speed: target);
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: nextClips,
      pendingInMs: pendingInMs,
      pendingOutMs: pendingOutMs,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber,
    );
  }

  /// Removes clip [id].
  VideoTimelineState removeClip(String id) {
    if (!clips.any((c) => c.id == id)) return this;
    final nextClips = clips.where((c) => c.id != id).toList();
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: nextClips,
      pendingInMs: pendingInMs,
      pendingOutMs: pendingOutMs,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber,
    );
  }

  /// Reorders a clip from [oldIndex] to [newIndex] (Flutter ReorderableList semantics
  /// or direct index swap when [adjustForReorderableList] is false).
  VideoTimelineState reorderClip(
    int oldIndex,
    int newIndex, {
    bool adjustForReorderableList = false,
  }) {
    if (oldIndex < 0 || oldIndex >= clips.length) return this;
    var target = newIndex;
    if (adjustForReorderableList && oldIndex < target) {
      target -= 1;
    }
    if (target < 0 || target >= clips.length || target == oldIndex) {
      return this;
    }
    final nextClips = [...clips];
    final item = nextClips.removeAt(oldIndex);
    nextClips.insert(target, item);
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: nextClips,
      pendingInMs: pendingInMs,
      pendingOutMs: pendingOutMs,
      undoStack: [...undoStack, clips],
      redoStack: const [],
      nextClipNumber: nextClipNumber,
    );
  }

  VideoTimelineState clearPendingMarks() {
    if (pendingInMs == null && pendingOutMs == null) return this;
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: clips,
      pendingInMs: null,
      pendingOutMs: null,
      undoStack: undoStack,
      redoStack: redoStack,
      nextClipNumber: nextClipNumber,
    );
  }

  VideoTimelineState undo() {
    if (!canUndo) return this;
    final prev = undoStack.last;
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: prev,
      pendingInMs: null,
      pendingOutMs: null,
      undoStack: undoStack.sublist(0, undoStack.length - 1),
      redoStack: [...redoStack, clips],
      nextClipNumber: nextClipNumber,
    );
  }

  VideoTimelineState redo() {
    if (!canRedo) return this;
    final next = redoStack.last;
    return VideoTimelineState(
      totalDurationMs: totalDurationMs,
      clips: next,
      pendingInMs: null,
      pendingOutMs: null,
      undoStack: [...undoStack, clips],
      redoStack: redoStack.sublist(0, redoStack.length - 1),
      nextClipNumber: nextClipNumber,
    );
  }

  /// Evaluates stitched playback for [clips] while playing clip [clipIndex]
  /// at [positionMs]. Returns the next clip index + seek target when the
  /// playhead passes the current clip's end, or `stop: true` at the final clip.
  static StitchedStepResult stepStitchedPreview({
    required List<VideoClipSegment> clips,
    required int clipIndex,
    required int positionMs,
    int toleranceMs = 40,
  }) {
    if (clips.isEmpty || clipIndex < 0 || clipIndex >= clips.length) {
      return const StitchedStepResult.stop();
    }
    final current = clips[clipIndex];
    if (positionMs < current.startMs - toleranceMs) {
      return StitchedStepResult.seek(
        clipIndex: clipIndex,
        seekToMs: current.startMs,
      );
    }
    if (positionMs >= current.endMs - toleranceMs) {
      final nextIndex = clipIndex + 1;
      if (nextIndex < clips.length) {
        return StitchedStepResult.seek(
          clipIndex: nextIndex,
          seekToMs: clips[nextIndex].startMs,
        );
      }
      return const StitchedStepResult.stop();
    }
    return StitchedStepResult.stay(clipIndex: clipIndex);
  }
}

class StitchedStepResult {
  const StitchedStepResult._({
    required this.clipIndex,
    this.seekToMs,
    this.shouldStop = false,
  });

  const StitchedStepResult.stay({required int clipIndex})
      : this._(clipIndex: clipIndex);

  const StitchedStepResult.seek({
    required int clipIndex,
    required int seekToMs,
  }) : this._(clipIndex: clipIndex, seekToMs: seekToMs);

  const StitchedStepResult.stop()
      : this._(clipIndex: 0, shouldStop: true);

  final int clipIndex;
  final int? seekToMs;
  final bool shouldStop;
}
