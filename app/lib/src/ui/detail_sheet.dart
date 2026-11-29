import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/feed.dart';
import '../domain/models.dart';
import '../services/calendar_export_service.dart';
import '../state/providers.dart';
import 'class_videos.dart';
import 'common.dart';
import 'route_stack.dart';
import 'teacher_notes.dart';
import 'views/teachers_view.dart';

/// Opens the booking URL in the external browser so the Mindbody login
/// persists between bookings (Q16).
Future<void> openBooking(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $url')));
  }
}

void showSessionDetail(BuildContext context, ClassSession session) {
  final name = sessionRouteName(session.id);
  if (popToExisting(context, name)) return;
  showModalBottomSheet<void>(
    context: context,
    routeSettings: RouteSettings(name: name),
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          _SessionDetail(session: session, controller: controller),
    ),
  );
}

void showSeriesDetail(BuildContext context, WorkshopSeries series) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          _SeriesDetail(series: series, controller: controller),
    ),
  );
}

void showSeriesList(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => Consumer(builder: (context, ref, _) {
        final list = ref.watch(upcomingSeriesProvider);
        return ListView(controller: controller, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Beginner series',
                style: Theme.of(context).textTheme.titleLarge),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
                'Multi-week series must be booked as a block before week 1. '
                'They are hidden from the drop-in calendar after their start date.'),
          ),
          for (final s in list) SeriesCard(s),
          const SizedBox(height: 24),
        ]);
      }),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          child,
        ]),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text, {this.trailing, this.onTap});
  final IconData icon;
  final String text;
  final Widget? trailing;

  /// When set, the text is styled as a link and the row is tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(icon, size: 18, color: theme.hintColor),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            style: onTap == null
                ? null
                : TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
          ),
        ),
        if (onTap != null) Icon(Icons.chevron_right, size: 18, color: theme.colorScheme.primary),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ]),
    );
    if (onTap == null) return row;
    return InkWell(
      key: const ValueKey('info-row-link'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: row,
    );
  }
}

/// Opens [teacherKey]'s page on top of the class sheet, so Back returns to
/// the class. If that teacher's page is already in the stack, pops back to it
/// instead of pushing a duplicate.
void openTeacherPage(
  BuildContext context, {
  required String teacherKey,
  required String displayName,
}) {
  final name = teacherRouteName(teacherKey);
  if (popToExisting(context, name)) return;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: name),
      builder: (_) => TeacherDetailPage(teacherKey: teacherKey, fallbackName: displayName),
    ),
  );
}

class _SessionDetail extends ConsumerWidget {
  const _SessionDetail({required this.session, required this.controller});
  final ClassSession session;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tpl = getTemplate(session.templateId);
    final studio = studios[session.studioId]!;
    final saved = slotsClaiming(
        session, ref.watch(currentFeedProvider).sessions, ref.watch(savedSlotsProvider)).isNotEmpty;
    final theme = Theme.of(context);
    final feed = ref.watch(currentFeedProvider);
    final filter = ref.watch(filterProvider);

    // "Pairs well with":
    // 1. Same-studio classes starting immediately after this one ends (gap == 0) or later (gap <= 90).
    // 2. Cross-studio classes reachable in time via walk/subway within 90 min.
    final allReachable = feed.sessions.where((o) {
      if (o.id == session.id || o.serviceDate != session.serviceDate) return false;
      if (o.status != SessionStatus.scheduled) return false;
      final gap = o.startMin - session.endMin;
      if (gap < 0 || gap > 90) return false;
      if (o.studioId == session.studioId) return true; // Same studio includes immediate start (gap == 0)
      return commuteBetween(session.studioId, o.studioId).minutes + 5 <= gap;
    }).toList()
      ..sort((a, b) => a.startMin.compareTo(b.startMin));

    // Prefer classes that match the active filter if any match, otherwise show all reachable classes
    final filtered = allReachable
        .where((o) => filter.acceptsTemplate(getTemplate(o.templateId)))
        .toList();
    final reachable = filtered.isNotEmpty ? filtered : allReachable;

    final sameStudio = reachable.where((o) => o.studioId == session.studioId).toList();
    final crossStudio = reachable.where((o) => o.studioId != session.studioId).toList();

    // Include immediate same-studio classes in addition to cross-studio commute options
    final pairs = <ClassSession>[];
    if (sameStudio.isNotEmpty && crossStudio.isNotEmpty) {
      pairs.addAll(sameStudio.take(2));
      pairs.addAll(crossStudio.take(2));
      pairs.sort((a, b) => a.startMin.compareTo(b.startMin));
    } else {
      pairs.addAll(reachable.take(4));
    }

    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          StudioBadge(session.studioId),
          LevelPill(tpl),
        ]),
        const SizedBox(height: 8),
        Text(session.title ?? tpl.title, style: theme.textTheme.headlineSmall),
        if (session.isCancelled)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              color: Colors.red.withValues(alpha: 0.1),
              child: const Text('This class has been cancelled by the studio.',
                  style: TextStyle(color: Colors.red)),
            ),
          ),
        const SizedBox(height: 12),
        _InfoRow(Icons.event,
            '${formatDate(session.serviceDate)} · ${formatRange(session.startMin, session.endMin)}'),
        _InfoRow(Icons.place_outlined, '${studio.address} · ${studio.neighborhood}'),
        _InfoRow(
          Icons.person_outline,
          session.instructor,
          onTap: ref.watch(teacherResolverProvider).isPlaceholder(session.matchKey)
              ? null
              : () => openTeacherPage(
                    context,
                    teacherKey: session.matchKey,
                    displayName: session.instructor,
                  ),
          trailing: session.isSubstitute
              ? StatusChip(
                  label: () {
                    for (final s in tpl.slots) {
                      if (s.weekday == session.serviceDate.weekday && s.startMin == session.startMin) {
                        return 'Sub for ${s.regularInstructor}';
                      }
                    }
                    return 'Substitute';
                  }(),
                  color: Colors.orange.shade800,
                  icon: Icons.swap_horiz)
              : null,
        ),
        const _InfoRow(Icons.confirmation_number_outlined, 'Drop-in · book per class'),
        TeacherNotesSection(
          teacherKey: session.matchKey,
          listedName: session.instructor,
          displayName: session.instructor,
        ),
        ClassVideosSection(session: session),
        _Section(
          'About this class',
          Text(
            (session.description != null && session.description!.trim().isNotEmpty)
                ? session.description!
                : (tpl.description.trim().isNotEmpty)
                    ? "Studio's style description: ${tpl.description.trim()}"
                    : 'A description has not been provided for this class.',
            style: ((session.description != null && session.description!.trim().isNotEmpty) ||
                    tpl.description.trim().isNotEmpty)
                ? null
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                    fontStyle: FontStyle.italic,
                  ),
          ),
        ),
        _Section(
          'Genres',
          Wrap(spacing: 6, children: [
            for (final g in tpl.allGenres)
              Chip(
                avatar: Icon(g.icon, size: 16),
                label: Text(g.label),
                visualDensity: VisualDensity.compact,
              ),
          ]),
        ),
        if (pairs.isNotEmpty)
          _Section(
            'Pairs well with (back-to-back)',
            Column(children: [
              for (final o in pairs)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: StudioBadge(o.studioId, dense: true),
                  title: Text(o.title ?? getTemplate(o.templateId).title),
                  subtitle: Text(
                    '${formatTime(o.startMin)}'
                    '${o.instructor.isNotEmpty ? ' · with ${o.instructor}' : ''}'
                    ' · ${o.startMin == session.endMin ? 'Starts right after' : '${o.startMin - session.endMin} min gap'}'
                    ' · ${commuteBetween(session.studioId, o.studioId)}',
                  ),
                  trailing: LevelPill(getTemplate(o.templateId)),
                  onTap: () {
                    final rootContext = Navigator.of(context, rootNavigator: true).context;
                    Navigator.of(context).pop();
                    showSessionDetail(rootContext, o);
                  },
                ),
            ]),
          ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: session.isCancelled ? null : () => openBooking(context, session.bookingUrl),
          icon: const Icon(Icons.open_in_new),
          label: Text('Book on ${studio.shortName}'),
        ),
        const SizedBox(height: 8),
        Builder(
          builder: (btnContext) => OutlinedButton.icon(
            onPressed: session.isCancelled
                ? null
                : () async {
                    final box = btnContext.findRenderObject() as RenderBox?;
                    final origin = box != null && box.hasSize
                        ? box.localToGlobal(Offset.zero) & box.size
                        : const Rect.fromLTWH(0, 0, 1, 1);
                    final ok = await CalendarExportService.addSessionToCalendar(
                      session,
                      sharePositionOrigin: origin,
                    );
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Could not open calendar')),
                      );
                    }
                  },
            icon: const Icon(Icons.calendar_today_outlined),
            label: const Text('Add to calendar'),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          // Cancelled sessions often list "Staff" instead of the real teacher,
          // so saving from one would store a slot that never matches again.
          onPressed: (session.isCancelled && !saved)
              ? null
              : () => ref.read(savedSlotsProvider.notifier).toggleFor(session),
          icon: Icon(saved ? Icons.bookmark_remove : Icons.bookmark_add_outlined),
          label: Text(saved
              ? 'Remove from my week'
              : 'Add every ${weekdayLong[session.serviceDate.weekday - 1]} ${formatTime(session.startMin)} to my week'),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _SeriesDetail extends ConsumerWidget {
  const _SeriesDetail({required this.series, required this.controller});
  final WorkshopSeries series;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tpl = getTemplate(series.templateId);
    final studio = studios[series.studioId]!;
    final saved = ref.watch(savedSeriesProvider).contains(series.id);
    final theme = Theme.of(context);

    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          const StatusChip(label: 'SERIES', color: Colors.deepPurple, icon: Icons.repeat),
          StudioBadge(series.studioId),
          LevelPill(tpl),
        ]),
        const SizedBox(height: 8),
        Text(series.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        _InfoRow(Icons.date_range,
            '${formatDate(series.startDate)} → ${formatDate(series.endDate)} · ${series.sessionCount} weeks'),
        _InfoRow(Icons.schedule,
            '${weekdayLong[series.weekday - 1]}s ${formatRange(series.startMin, series.startMin + series.durationMin)}'),
        _InfoRow(Icons.place_outlined, '${studio.address} · ${studio.neighborhood}'),
        _InfoRow(Icons.person_outline, series.instructor),
        _InfoRow(Icons.sell_outlined, series.price),
        _InfoRow(
          series.enrollmentOpen ? Icons.lock_open : Icons.lock_outline,
          series.enrollmentOpen
              ? 'Enrollment open — book the full series before week 1'
              : 'Enrollment closed — this series is in progress',
        ),
        _Section('About this series', Text(tpl.description)),
        if (tpl.prerequisiteNotes != null) _Section('Who it\'s for', Text(tpl.prerequisiteNotes!)),
        if (tpl.attireNotes != null) _Section('What to wear', Text(tpl.attireNotes!)),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: series.enrollmentOpen ? () => openBooking(context, series.bookingUrl) : null,
          icon: const Icon(Icons.open_in_new),
          label: Text('Enroll on ${studio.shortName}'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => ref.read(savedSeriesProvider.notifier).toggle(series.id),
          icon: Icon(saved ? Icons.bookmark_remove : Icons.bookmark_add_outlined),
          label: Text(saved ? 'Remove from my week' : 'I\'m enrolled — show sessions in my week'),
        ),
      ],
    );
  }
}
