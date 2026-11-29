import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/feed.dart';
import '../../domain/class_videos.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import '../class_videos.dart';
import '../common.dart';
import '../detail_sheet.dart';
import '../video_player_page.dart';

/// Videos tab: saved app-private dance videos with search and direct links
/// back to the corresponding class/recurring slot.
class VideosView extends ConsumerStatefulWidget {
  const VideosView({super.key});

  @override
  ConsumerState<VideosView> createState() => _VideosViewState();
}

class _VideosViewState extends ConsumerState<VideosView> {
  String _query = '';

  bool _matches(ClassVideo v) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    final studio = studios[v.studioId];
    return v.classTitle.toLowerCase().contains(q) ||
        v.instructor.toLowerCase().contains(q) ||
        (v.label?.toLowerCase().contains(q) ?? false) ||
        (studio?.name.toLowerCase().contains(q) ?? false) ||
        (studio?.shortName.toLowerCase().contains(q) ?? false);
  }

  Future<void> _addFromVideosTab() async {
    final link = await showClassSlotPickerSheet(context);
    if (link == null || !mounted) return;
    await pickAndEditClassVideo(context, ref, link);
  }

  @override
  Widget build(BuildContext context) {
    final allVideos = ref.watch(allClassVideosProvider).value ?? const [];
    final videos = allVideos.where(_matches).toList();
    final feed = ref.watch(currentFeedProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFromVideosTab,
        icon: const Icon(Icons.video_library_outlined),
        label: const Text('Add video'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search videos by class, teacher, or title',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          if (videos.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              child: Column(
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 48,
                    color: theme.disabledColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    allVideos.isEmpty
                        ? 'No saved class videos yet.\nOpen any class and tap "Add video", or tap "Add video" below.'
                        : 'No videos match your search.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final v in videos)
              _VideoListCard(
                video: v,
                linkedSession: resolveLinkedSession(v, feed.sessions, today),
              ),
        ],
      ),
    );
  }
}

class _VideoListCard extends StatelessWidget {
  const _VideoListCard({
    required this.video,
    required this.linkedSession,
  });

  final ClassVideo video;
  final ClassSession? linkedSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCustomLabel =
        video.label != null && video.label!.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openVideoPlayer(context, video),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 112,
                      height: 76,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          VideoThumbnailBox(
                            thumbnailFileName: video.thumbnailFileName,
                          ),
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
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
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StudioBadge(video.studioId, dense: true),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                video.slotSummary,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.hintColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          video.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (hasCustomLabel)
                          Text(
                            video.classTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        Text(
                          '${video.instructor}${video.serviceDate != null ? ' · ${formatDate(video.serviceDate!)}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (linkedSession != null)
                    TextButton.icon(
                      onPressed: () =>
                          showSessionDetail(context, linkedSession!),
                      icon: const Icon(Icons.event_note_outlined, size: 16),
                      label: Text(
                        'View class (${formatDate(linkedSession!.serviceDate)})',
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'Not on current schedule',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
