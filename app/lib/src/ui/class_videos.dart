import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/feed.dart';
import '../domain/class_videos.dart';
import '../domain/models.dart';
import '../state/providers.dart';
import 'common.dart';
import 'video_editor_page.dart';
import 'video_player_page.dart';

/// Launches the photo library picker and, if a video was chosen, opens the
/// mark-in / mark-out stitch editor linked to [link].
Future<ClassVideo?> pickAndEditClassVideo(
  BuildContext context,
  WidgetRef ref,
  ClassVideoLink link,
) async {
  String? sourcePath;
  try {
    sourcePath =
        await ref.read(videoPickerServiceProvider).pickVideoFromLibrary();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open photo library: $e')),
      );
    }
    return null;
  }

  if (sourcePath == null || sourcePath.isEmpty || !context.mounted) {
    return null;
  }
  return openVideoEditor(context, sourcePath: sourcePath, link: link);
}

/// Modal bottom sheet letting the user pick any class/slot on the current
/// schedule to attach a new video to from the Videos tab.
Future<ClassVideoLink?> showClassSlotPickerSheet(BuildContext context) {
  return showModalBottomSheet<ClassVideoLink>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          _ClassSlotPickerSheet(controller: controller),
    ),
  );
}

class _ClassSlotPickerSheet extends ConsumerStatefulWidget {
  const _ClassSlotPickerSheet({required this.controller});
  final ScrollController controller;

  @override
  ConsumerState<_ClassSlotPickerSheet> createState() =>
      _ClassSlotPickerSheetState();
}

class _ClassSlotPickerSheetState extends ConsumerState<_ClassSlotPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(currentFeedProvider);
    final q = _query.trim().toLowerCase();

    // Deduplicate by recurring slot (templateId, weekday, startMin, instructor),
    // keeping the earliest session in the feed for each slot.
    final seen = <String, ClassSession>{};
    final sorted = feed.sessions
        .where((s) => s.status != SessionStatus.removed)
        .toList()
      ..sort((a, b) {
        final d = a.serviceDate.compareTo(b.serviceDate);
        return d != 0 ? d : a.startMin.compareTo(b.startMin);
      });

    for (final s in sorted) {
      final key =
          '${s.templateId}_${s.serviceDate.weekday}_${s.startMin}_${s.matchKey}';
      seen.putIfAbsent(key, () => s);
    }

    final slots = seen.values.where((s) {
      if (q.isEmpty) return true;
      final tpl = getTemplate(s.templateId);
      final title = (s.title ?? tpl.title).toLowerCase();
      final studio = studios[s.studioId]!;
      return title.contains(q) ||
          s.instructor.toLowerCase().contains(q) ||
          studio.name.toLowerCase().contains(q) ||
          studio.shortName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Link video to a class',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search class, teacher, or studio',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: slots.isEmpty
              ? const Center(child: Text('No matching classes found.'))
              : ListView.builder(
                  controller: widget.controller,
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final s = slots[index];
                    final tpl = getTemplate(s.templateId);
                    final title = s.title ?? tpl.title;
                    return ListTile(
                      leading: StudioBadge(s.studioId, dense: true),
                      title: Text(title),
                      subtitle: Text(
                        '${weekdayLong[s.serviceDate.weekday - 1]}s ${formatTime(s.startMin)} · ${s.instructor}',
                      ),
                      onTap: () => Navigator.of(context).pop(
                        ClassVideoLink.fromSession(s, tpl),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// "Your videos" section inside `_SessionDetail`, parallel to
/// `TeacherNotesSection`. Displays all videos linked to [session]'s recurring
/// weekly slot and lets the user pick, trim/stitch, and save a new video.
class ClassVideosSection extends ConsumerWidget {
  const ClassVideosSection({super.key, required this.session});

  final ClassSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(videosForSessionProvider(session));
    final theme = Theme.of(context);
    final tpl = getTemplate(session.templateId);

    Future<void> addVideo() async {
      await pickAndEditClassVideo(
        context,
        ref,
        ClassVideoLink.fromSession(session, tpl),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Your videos (${weekdayShort[session.serviceDate.weekday - 1]} ${formatTime(session.startMin)})',
                  style: theme.textTheme.labelLarge,
                ),
              ),
              if (videos.isNotEmpty)
                TextButton.icon(
                  onPressed: addVideo,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add video'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (videos.isEmpty)
            OutlinedButton.icon(
              onPressed: addVideo,
              icon: const Icon(Icons.video_library_outlined),
              label: const Text('Add video'),
            )
          else
            SizedBox(
              height: 124,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: videos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => _SessionVideoCard(
                  video: videos[index],
                  onTap: () => openVideoPlayer(context, videos[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SessionVideoCard extends StatelessWidget {
  const _SessionVideoCard({required this.video, required this.onTap});

  final ClassVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = video.label ??
        (video.serviceDate != null
            ? formatDate(video.serviceDate!)
            : video.instructor);

    return SizedBox(
      width: 152,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VideoThumbnailBox(thumbnailFileName: video.thumbnailFileName),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          formatDurationMs(video.durationMs),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders a saved thumbnail JPEG from `<ApplicationSupportDirectory>/videos/thumbs/`,
/// falling back to a neutral video icon when absent or unavailable.
class VideoThumbnailBox extends ConsumerWidget {
  const VideoThumbnailBox({
    super.key,
    required this.thumbnailFileName,
    this.width,
    this.height,
  });

  final String? thumbnailFileName;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final placeholder = Container(
      width: width,
      height: height,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.play_circle_outline,
          size: 28,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );

    final fileName = thumbnailFileName;
    if (fileName == null || fileName.isEmpty) {
      return placeholder;
    }

    final storage = ref.watch(videoStorageServiceProvider);
    return FutureBuilder<File?>(
      future: storage.thumbnailFileFor(fileName),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null || !file.existsSync()) {
          return placeholder;
        }
        return Image.file(
          file,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => placeholder,
        );
      },
    );
  }
}
