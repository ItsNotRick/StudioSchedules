import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/class_videos.dart';
import '../domain/models.dart';
import '../domain/video_timeline.dart';
import '../services/video_editor_channel.dart';
import '../state/providers.dart';
import 'common.dart';
import 'video_playback_handle.dart';

/// Opens the mark-in / mark-out clip-stitching editor on the root navigator.
Future<ClassVideo?> openVideoEditor(
  BuildContext context, {
  required String sourcePath,
  required ClassVideoLink link,
}) =>
    Navigator.of(context, rootNavigator: true).push<ClassVideo>(
      MaterialPageRoute<ClassVideo>(
        builder: (_) => VideoEditorPage(
          sourcePath: sourcePath,
          link: link,
        ),
      ),
    );

/// Full-screen video editor supporting an arbitrary number of Mark-In /
/// Mark-Out clip segments stitched together in order when the user taps Done.
class VideoEditorPage extends ConsumerStatefulWidget {
  const VideoEditorPage({
    super.key,
    required this.sourcePath,
    required this.link,
    this.playbackFactory,
  });

  final String sourcePath;
  final ClassVideoLink link;
  final VideoPlaybackFactory? playbackFactory;

  @override
  ConsumerState<VideoEditorPage> createState() => _VideoEditorPageState();
}

class _VideoEditorPageState extends ConsumerState<VideoEditorPage> {
  static const _filmstripCount = 8;

  VideoPlaybackHandle? _player;
  VideoTimelineState? _timeline;
  List<Uint8List?> _thumbnails = const [];
  final TextEditingController _labelController = TextEditingController();

  bool _loading = true;
  String? _loadError;
  bool _previewStitched = false;
  int _stitchedClipIndex = 0;
  double _appliedPreviewSpeed = 1.0;
  bool _isExporting = false;
  double _exportProgress = 0.0;
  bool _savedCompleted = false;

  @override
  void initState() {
    super.initState();
    _initEditor();
  }

  Future<void> _initEditor() async {
    final VideoPlaybackFactory factory =
        widget.playbackFactory ?? ref.read(videoPlaybackFactoryProvider);
    final handle = factory(File(widget.sourcePath));
    _player = handle;
    handle.state.addListener(_onPlaybackTick);

    try {
      await handle.initialize();
      var durationMs = handle.state.value.duration.inMilliseconds;
      if (durationMs <= 0) {
        final meta = await ref
            .read(videoEditorBridgeProvider)
            .getMetadata(widget.sourcePath);
        durationMs = meta.durationMs;
      }
      if (!mounted) return;
      setState(() {
        _timeline = VideoTimelineState(totalDurationMs: durationMs);
        _loading = false;
      });
      if (durationMs > 0) {
        _loadFilmstrip(durationMs);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Could not load video: $e';
      });
    }
  }

  Future<void> _loadFilmstrip(int durationMs) async {
    try {
      final step = durationMs / _filmstripCount;
      final timestamps = [
        for (var i = 0; i < _filmstripCount; i++)
          ((i + 0.5) * step).round().clamp(0, durationMs),
      ];
      final thumbs = await ref.read(videoEditorBridgeProvider).extractThumbnails(
            sourcePath: widget.sourcePath,
            timestampsMs: timestamps,
            maxWidth: 160,
          );
      if (!mounted) return;
      setState(() => _thumbnails = thumbs);
    } catch (_) {
      // Non-fatal: timeline still works without filmstrip thumbnails.
    }
  }

  void _syncPreviewSpeed(double target) {
    if ((target - _appliedPreviewSpeed).abs() <= 0.001) return;
    _appliedPreviewSpeed = target;
    _player?.setPlaybackSpeed(target);
  }

  void _onPlaybackTick() {
    final handle = _player;
    final timeline = _timeline;
    if (handle == null || timeline == null) return;
    final snap = handle.state.value;
    if (!_previewStitched || !snap.isPlaying || timeline.clips.isEmpty) return;

    final step = VideoTimelineState.stepStitchedPreview(
      clips: timeline.clips,
      clipIndex: _stitchedClipIndex,
      positionMs: snap.position.inMilliseconds,
    );
    if (step.shouldStop) {
      handle.pause();
      _stitchedClipIndex = 0;
      _syncPreviewSpeed(1.0);
      handle.seekTo(Duration(milliseconds: timeline.clips.first.startMs));
    } else if (step.seekToMs != null) {
      _stitchedClipIndex = step.clipIndex;
      _syncPreviewSpeed(timeline.clips[step.clipIndex].speed);
      handle.seekTo(Duration(milliseconds: step.seekToMs!));
    } else {
      _syncPreviewSpeed(timeline.clips[step.clipIndex].speed);
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    final handle = _player;
    if (handle != null) {
      handle.state.removeListener(_onPlaybackTick);
      handle.dispose();
    }
    if (!_savedCompleted) {
      // Best-effort cleanup of the temporary file created by image_picker.
      unawaited(
        ref.read(videoStorageServiceProvider).deleteTempFile(widget.sourcePath),
      );
    }
    super.dispose();
  }

  int get _currentPositionMs =>
      _player?.state.value.position.inMilliseconds ?? 0;

  Future<void> _seekToMs(int ms) async {
    final timeline = _timeline;
    final handle = _player;
    if (timeline == null || handle == null) return;
    final clamped = ms.clamp(0, timeline.totalDurationMs);
    await handle.seekTo(Duration(milliseconds: clamped));
  }

  Future<void> _togglePlay() async {
    final handle = _player;
    final timeline = _timeline;
    if (handle == null || timeline == null) return;
    if (handle.state.value.isPlaying) {
      await handle.pause();
    } else {
      if (_previewStitched && timeline.clips.isNotEmpty) {
        _stitchedClipIndex = 0;
        final firstClip = timeline.clips.first;
        final pos = handle.state.value.position.inMilliseconds;
        if (pos < firstClip.startMs || pos >= timeline.clips.last.endMs) {
          await handle.seekTo(Duration(milliseconds: firstClip.startMs));
        }
        _syncPreviewSpeed(firstClip.speed);
      } else {
        _syncPreviewSpeed(1.0);
      }
      await handle.play();
    }
  }

  void _markIn() {
    final timeline = _timeline;
    if (timeline == null) return;
    final beforeCount = timeline.clips.length;
    final next = timeline.markIn(_currentPositionMs);
    setState(() => _timeline = next);
    if (next.clips.length == beforeCount && next.pendingInMs == null) {
      _showShortClipSnackBar();
    }
  }

  void _markOut() {
    final timeline = _timeline;
    if (timeline == null) return;
    final beforeCount = timeline.clips.length;
    final next = timeline.markOut(_currentPositionMs);
    setState(() => _timeline = next);
    if (next.clips.length == beforeCount && next.pendingOutMs == null) {
      _showShortClipSnackBar();
    }
  }

  void _showShortClipSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Clip must be at least 0.2s long.')),
    );
  }

  Future<void> _onDone() async {
    final timeline = _timeline;
    if (timeline == null || _isExporting) return;

    final segments = timeline.exportSegments;
    if (segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nothing to export.')),
      );
      return;
    }

    await _player?.pause();
    setState(() {
      _isExporting = true;
      _exportProgress = 0.0;
    });

    try {
      final storage = ref.read(videoStorageServiceProvider);
      final savedFiles = await storage.exportAndSaveCopy(
        sourcePath: widget.sourcePath,
        segments: segments,
        maxShortSide: 1080,
        onProgress: (p) {
          if (mounted) setState(() => _exportProgress = p);
        },
      );

      final dao = ref.read(classVideosDaoProvider);
      final created = await dao.insertVideo(
        link: widget.link,
        label: _labelController.text,
        videoFileName: savedFiles.videoFileName,
        thumbnailFileName: savedFiles.thumbnailFileName,
        durationMs: savedFiles.durationMs,
        fileSizeBytes: savedFiles.fileSizeBytes,
      );

      _savedCompleted = true;
      await storage.deleteTempFile(widget.sourcePath);

      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on VideoExportCancelledException {
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export cancelled')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save video: $e')),
      );
    }
  }

  Future<void> _cancelExport() async {
    await ref.read(videoEditorBridgeProvider).cancelExport();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeline = _timeline;

    return PopScope(
      canPop: !_isExporting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Trim & Stitch Video'),
          actions: [
            IconButton(
              icon: const Icon(Icons.undo),
              tooltip: 'Undo',
              onPressed: (!_isExporting && (timeline?.canUndo ?? false))
                  ? () => setState(() => _timeline = _timeline!.undo())
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.redo),
              tooltip: 'Redo',
              onPressed: (!_isExporting && (timeline?.canRedo ?? false))
                  ? () => setState(() => _timeline = _timeline!.redo())
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed:
                    (_loading || _loadError != null || _isExporting)
                        ? null
                        : _onDone,
                child: const Text('Done'),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_loadError != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_loadError!, textAlign: TextAlign.center),
                ),
              )
            else if (_player != null && timeline != null)
              _buildEditorBody(theme, _player!, timeline),
            if (_isExporting) _buildExportOverlay(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildEditorBody(
    ThemeData theme,
    VideoPlaybackHandle handle,
    VideoTimelineState timeline,
  ) {
    return ValueListenableBuilder<VideoPlaybackSnapshot>(
      valueListenable: handle.state,
      builder: (context, snap, _) {
        final posMs =
            snap.position.inMilliseconds.clamp(0, timeline.totalDurationMs);
        final totalMs = math.max(1, timeline.totalDurationMs);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                StudioBadge(widget.link.studioId, dense: true),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${widget.link.classTitle} · ${weekdayShort[widget.link.weekday - 1]} ${formatTime(widget.link.startMin)}',
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.black,
                constraints: const BoxConstraints(maxHeight: 260),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: snap.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        handle.buildVideoView(),
                        Positioned.fill(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _togglePlay,
                              child: Center(
                                child: AnimatedOpacity(
                                  opacity: snap.isPlaying ? 0.0 : 0.85,
                                  duration: const Duration(milliseconds: 150),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${formatPreciseDurationMs(posMs)} / ${formatPreciseDurationMs(timeline.totalDurationMs)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _FilmstripTimeline(
              durationMs: totalMs,
              positionMs: posMs,
              clips: timeline.clips,
              pendingInMs: timeline.pendingInMs,
              pendingOutMs: timeline.pendingOutMs,
              thumbnails: _thumbnails,
            ),
            Slider(
              value: posMs.toDouble(),
              min: 0,
              max: totalMs.toDouble(),
              onChanged: (v) => _seekToMs(v.round()),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton.outlined(
                  tooltip: 'Back 0.5s',
                  icon: const Icon(Icons.replay_5),
                  onPressed: () => _seekToMs(posMs - 500),
                ),
                FilledButton.tonalIcon(
                  onPressed: _togglePlay,
                  icon: Icon(snap.isPlaying ? Icons.pause : Icons.play_arrow),
                  label: Text(snap.isPlaying ? 'Pause' : 'Play'),
                ),
                IconButton.outlined(
                  tooltip: 'Forward 0.5s',
                  icon: const Icon(Icons.forward_5),
                  onPressed: () => _seekToMs(posMs + 500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _markIn,
                    icon: const Icon(Icons.first_page),
                    label: Text(
                      timeline.pendingInMs != null
                          ? 'In: ${formatPreciseDurationMs(timeline.pendingInMs!)}'
                          : 'Mark In',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _markOut,
                    icon: const Icon(Icons.last_page),
                    label: Text(
                      timeline.pendingOutMs != null
                          ? 'Out: ${formatPreciseDurationMs(timeline.pendingOutMs!)}'
                          : 'Mark Out',
                    ),
                  ),
                ),
                if (timeline.pendingInMs != null ||
                    timeline.pendingOutMs != null) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Clear mark',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(
                      () => _timeline = _timeline!.clearPendingMarks(),
                    ),
                  ),
                ],
              ],
            ),
            if (timeline.hasClips) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('Preview stitched clips'),
                subtitle: const Text(
                  'Plays your marked clips back-to-back in order',
                ),
                value: _previewStitched,
                onChanged: (v) {
                  setState(() {
                    _previewStitched = v;
                    _stitchedClipIndex = 0;
                  });
                  if (!v) {
                    _syncPreviewSpeed(1.0);
                  }
                },
              ),
            ],
            const Divider(height: 24),
            Text(
              timeline.hasClips
                  ? 'Marked clips (${timeline.clips.length}) · ${formatPreciseDurationMs(timeline.outputDurationMs)} total'
                  : 'No clips marked · Done saves full video (${formatPreciseDurationMs(timeline.outputDurationMs)})',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (!timeline.hasClips)
              Text(
                'Scrub to where a section starts, tap Mark In, scrub to where it ends, and tap Mark Out. Repeat to stitch as many clips as you want.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              )
            else
              for (var i = 0; i < timeline.clips.length; i++)
                _ClipTile(
                  index: i,
                  totalCount: timeline.clips.length,
                  clip: timeline.clips[i],
                  onTap: () => _seekToMs(timeline.clips[i].startMs),
                  onSlowDown: timeline.clips[i].canSlowDown
                      ? () => setState(
                            () => _timeline =
                                _timeline!.slowDownClip(timeline.clips[i].id),
                          )
                      : null,
                  onSpeedUp: timeline.clips[i].canSpeedUp
                      ? () => setState(
                            () => _timeline =
                                _timeline!.speedUpClip(timeline.clips[i].id),
                          )
                      : null,
                  onCopy: () => setState(
                    () => _timeline =
                        _timeline!.duplicateClip(timeline.clips[i].id),
                  ),
                  onMoveUp: i > 0
                      ? () => setState(
                            () => _timeline = _timeline!.reorderClip(i, i - 1),
                          )
                      : null,
                  onMoveDown: i < timeline.clips.length - 1
                      ? () => setState(
                            () => _timeline = _timeline!.reorderClip(i, i + 1),
                          )
                      : null,
                  onDelete: () => setState(
                    () => _timeline = _timeline!.removeClip(timeline.clips[i].id),
                  ),
                ),
            const SizedBox(height: 16),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Optional title or note',
                hintText: 'e.g. Combo run 2, chorus section',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              textInputAction: TextInputAction.done,
            ),
          ],
        );
      },
    );
  }

  Widget _buildExportOverlay(ThemeData theme) {
    final pct = (_exportProgress * 100).round();
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Saving app video copy…', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: _exportProgress.clamp(0.0, 1.0),
                ),
                const SizedBox(height: 8),
                Text('$pct%'),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _cancelExport,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilmstripTimeline extends StatelessWidget {
  const _FilmstripTimeline({
    required this.durationMs,
    required this.positionMs,
    required this.clips,
    required this.pendingInMs,
    required this.pendingOutMs,
    required this.thumbnails,
  });

  final int durationMs;
  final int positionMs;
  final List<VideoClipSegment> clips;
  final int? pendingInMs;
  final int? pendingOutMs;
  final List<Uint8List?> thumbnails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 52,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          double xFor(int ms) =>
              ((ms / math.max(1, durationMs)).clamp(0.0, 1.0)) * width;

          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Row(
                  children: [
                    if (thumbnails.isEmpty)
                      Expanded(
                        child: Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      )
                    else
                      for (final bytes in thumbnails)
                        Expanded(
                          child: bytes != null
                              ? Image.memory(bytes, fit: BoxFit.cover, height: 52)
                              : Container(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                ),
                        ),
                  ],
                ),
                for (final clip in clips)
                  Positioned(
                    left: xFor(clip.startMs),
                    width: math.max(3.0, xFor(clip.endMs) - xFor(clip.startMs)),
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.35),
                        border: Border.symmetric(
                          vertical: BorderSide(
                            color: theme.colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (pendingInMs != null)
                  Positioned(
                    left: xFor(pendingInMs!).clamp(0.0, math.max(0.0, width - 3)),
                    top: 0,
                    bottom: 0,
                    width: 3,
                    child: const ColoredBox(color: Colors.green),
                  ),
                if (pendingOutMs != null)
                  Positioned(
                    left: xFor(pendingOutMs!).clamp(0.0, math.max(0.0, width - 3)),
                    top: 0,
                    bottom: 0,
                    width: 3,
                    child: const ColoredBox(color: Colors.orange),
                  ),
                Positioned(
                  left: xFor(positionMs).clamp(0.0, math.max(0.0, width - 2)),
                  top: 0,
                  bottom: 0,
                  width: 2,
                  child: const ColoredBox(color: Colors.white),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ClipTile extends StatelessWidget {
  const _ClipTile({
    required this.index,
    required this.totalCount,
    required this.clip,
    required this.onTap,
    required this.onSlowDown,
    required this.onSpeedUp,
    required this.onCopy,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
  });

  final int index;
  final int totalCount;
  final VideoClipSegment clip;
  final VoidCallback onTap;
  final VoidCallback? onSlowDown;
  final VoidCallback? onSpeedUp;
  final VoidCallback onCopy;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onDelete;

  static const _compactButtonConstraints = BoxConstraints(
    minWidth: 28,
    minHeight: 32,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSpeedModified = (clip.speed - 1.0).abs() > 0.001;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              CircleAvatar(
                radius: 11,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${formatPreciseDurationMs(clip.startMs)}–${formatPreciseDurationMs(clip.endMs)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      formatPreciseDurationMs(clip.outputDurationMs),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.hintColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Slow down clip',
                      icon: const Icon(Icons.remove, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: _compactButtonConstraints,
                      visualDensity: VisualDensity.compact,
                      onPressed: onSlowDown,
                    ),
                    Text(
                      formatClipSpeed(clip.speed),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSpeedModified
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Speed up clip',
                      icon: const Icon(Icons.add, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: _compactButtonConstraints,
                      visualDensity: VisualDensity.compact,
                      onPressed: onSpeedUp,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                tooltip: 'Copy clip',
                icon: const Icon(Icons.content_copy, size: 16),
                padding: EdgeInsets.zero,
                constraints: _compactButtonConstraints,
                visualDensity: VisualDensity.compact,
                onPressed: onCopy,
              ),
              if (totalCount > 1) ...[
                IconButton(
                  tooltip: 'Move up',
                  icon: const Icon(Icons.arrow_upward, size: 16),
                  padding: EdgeInsets.zero,
                  constraints: _compactButtonConstraints,
                  visualDensity: VisualDensity.compact,
                  onPressed: onMoveUp,
                ),
                IconButton(
                  tooltip: 'Move down',
                  icon: const Icon(Icons.arrow_downward, size: 16),
                  padding: EdgeInsets.zero,
                  constraints: _compactButtonConstraints,
                  visualDensity: VisualDensity.compact,
                  onPressed: onMoveDown,
                ),
              ],
              IconButton(
                tooltip: 'Remove clip',
                icon: const Icon(Icons.delete_outline, size: 16),
                padding: EdgeInsets.zero,
                constraints: _compactButtonConstraints,
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
