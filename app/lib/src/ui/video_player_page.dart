import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/class_videos.dart';
import '../domain/models.dart';
import '../state/providers.dart';
import 'common.dart';
import 'detail_sheet.dart';
import 'video_playback_handle.dart';

/// Opens the dance-practice video player on the root navigator.
Future<void> openVideoPlayer(BuildContext context, ClassVideo video) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerPage(video: video),
      ),
    );

/// Dedicated video player with dance-practice controls (speed, loop, mirror,
/// +/-5s skip) and class link-back. No re-trimming.
class VideoPlayerPage extends ConsumerStatefulWidget {
  const VideoPlayerPage({
    super.key,
    required this.video,
    this.playbackFactory,
  });

  final ClassVideo video;
  final VideoPlaybackFactory? playbackFactory;

  @override
  ConsumerState<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends ConsumerState<VideoPlayerPage> {
  static const List<double> _speeds = [0.25, 0.5, 0.75, 1.0, 1.25];

  VideoPlaybackHandle? _player;
  bool _loading = true;
  bool _fileMissing = false;
  String? _error;
  bool _mirrored = false;
  bool _looping = false;
  double _speed = 1.0;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      final storage = ref.read(videoStorageServiceProvider);
      final file = await storage.videoFileFor(widget.video.videoFileName);
      if (!file.existsSync()) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _fileMissing = true;
        });
        return;
      }

      final VideoPlaybackFactory factory =
          widget.playbackFactory ?? ref.read(videoPlaybackFactoryProvider);
      final handle = factory(file);
      _player = handle;
      await handle.initialize();
      await handle.setLooping(_looping);
      await handle.setPlaybackSpeed(_speed);
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not play video: $e';
      });
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    final handle = _player;
    if (handle == null) return;
    if (handle.state.value.isPlaying) {
      await handle.pause();
    } else {
      await handle.play();
    }
  }

  Future<void> _seekRelative(int deltaMs) async {
    final handle = _player;
    if (handle == null) return;
    final snap = handle.state.value;
    final total = snap.duration.inMilliseconds;
    final next = (snap.position.inMilliseconds + deltaMs).clamp(0, total);
    await handle.seekTo(Duration(milliseconds: next));
  }

  Future<void> _toggleLoop() async {
    final next = !_looping;
    setState(() => _looping = next);
    await _player?.setLooping(next);
  }

  Future<void> _setSpeed(double speed) async {
    setState(() => _speed = speed);
    await _player?.setPlaybackSpeed(speed);
  }

  Future<void> _editLabel(ClassVideo current) async {
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => _EditLabelDialog(initialLabel: current.label ?? ''),
    );
    if (updated == null) return;
    await ref.read(classVideosDaoProvider).updateLabel(current.id, updated);
  }

  Future<void> _confirmDelete(ClassVideo current) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete video?'),
        content: const Text(
          'This deletes the app copy of this video permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _player?.pause();
    await ref.read(classVideosDaoProvider).deleteVideo(current.id);
    await ref.read(videoStorageServiceProvider).deleteVideoFiles(
          videoFileName: current.videoFileName,
          thumbnailFileName: current.thumbnailFileName,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final videos = ref.watch(allClassVideosProvider).value ?? const <ClassVideo>[];
    final current =
        videos.where((v) => v.id == widget.video.id).firstOrNull ?? widget.video;
    final feed = ref.watch(currentFeedProvider);
    final today = ref.watch(todayProvider);
    final linkedSession = resolveLinkedSession(current, feed.sessions, today);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          current.displayTitle,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Edit title',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editLabel(current),
          ),
          IconButton(
            tooltip: 'Delete video',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(current),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_loading)
            const SizedBox(
              height: 240,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_fileMissing)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.videocam_off_outlined,
                      size: 48,
                      color: theme.hintColor,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This video file is no longer on this device.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'App video copies are excluded from cloud backups.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!),
              ),
            )
          else if (_player != null)
            _buildPlayerControls(theme, _player!),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StudioBadge(current.studioId),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          current.classTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${weekdayLong[current.weekday - 1]}s ${formatTime(current.startMin)} · ${current.instructor}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${current.serviceDate != null ? 'Recorded ${formatDate(current.serviceDate!)} · ' : ''}'
                    '${formatDurationMs(current.durationMs)} · ${formatFileSize(current.fileSizeBytes)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (linkedSession != null)
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          showSessionDetail(context, linkedSession),
                      icon: const Icon(Icons.event_note_outlined),
                      label: Text(
                        'View class (${formatDate(linkedSession.serviceDate)})',
                      ),
                    )
                  else
                    Text(
                      'Not on the current schedule',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerControls(ThemeData theme, VideoPlaybackHandle handle) {
    return ValueListenableBuilder<VideoPlaybackSnapshot>(
      valueListenable: handle.state,
      builder: (context, snap, _) {
        final totalMs = math.max(1, snap.duration.inMilliseconds);
        final posMs = snap.position.inMilliseconds.clamp(0, totalMs);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.black,
                constraints: const BoxConstraints(maxHeight: 320),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: snap.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.flip(
                          flipX: _mirrored,
                          child: handle.buildVideoView(),
                        ),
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
                                      size: 40,
                                    ),
                                  ),
                                ),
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
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  formatDurationMs(posMs),
                  style: theme.textTheme.bodySmall,
                ),
                Expanded(
                  child: Slider(
                    value: posMs.toDouble(),
                    min: 0,
                    max: totalMs.toDouble(),
                    onChanged: (v) =>
                        handle.seekTo(Duration(milliseconds: v.round())),
                  ),
                ),
                Text(
                  formatDurationMs(totalMs),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton.outlined(
                  tooltip: 'Back 5s',
                  icon: const Icon(Icons.replay_5),
                  onPressed: () => _seekRelative(-5000),
                ),
                FilledButton.icon(
                  onPressed: _togglePlay,
                  icon: Icon(snap.isPlaying ? Icons.pause : Icons.play_arrow),
                  label: Text(snap.isPlaying ? 'Pause' : 'Play'),
                ),
                IconButton.outlined(
                  tooltip: 'Forward 5s',
                  icon: const Icon(Icons.forward_5),
                  onPressed: () => _seekRelative(5000),
                ),
                FilterChip(
                  avatar: const Icon(Icons.repeat, size: 16),
                  label: const Text('Loop'),
                  selected: _looping,
                  onSelected: (_) => _toggleLoop(),
                ),
                FilterChip(
                  avatar: const Icon(Icons.flip, size: 16),
                  label: const Text('Mirror'),
                  selected: _mirrored,
                  onSelected: (v) => setState(() => _mirrored = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final speed in _speeds)
                  ChoiceChip(
                    label: Text('${speed}x'),
                    selected: _speed == speed,
                    onSelected: (_) => _setSpeed(speed),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _EditLabelDialog extends StatefulWidget {
  const _EditLabelDialog({required this.initialLabel});
  final String initialLabel;

  @override
  State<_EditLabelDialog> createState() => _EditLabelDialogState();
}

class _EditLabelDialogState extends State<_EditLabelDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialLabel);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Video title / note'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'e.g. Combo run 2',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
