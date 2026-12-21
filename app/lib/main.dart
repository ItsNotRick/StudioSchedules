import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/domain/models.dart';
import 'src/state/providers.dart';
import 'src/ui/common.dart';
import 'src/ui/detail_sheet.dart';
import 'src/ui/route_stack.dart';
import 'src/ui/views/genre_agenda_view.dart';
import 'src/ui/views/my_week_view.dart';
import 'src/ui/views/studio_columns_view.dart';
import 'src/ui/views/teachers_view.dart';
import 'src/ui/views/videos_view.dart';

void main() {
  runApp(const ProviderScope(child: NYCStudioCalendarApp()));
}

enum CalendarViewType {
  genreAgenda('Genre Agenda', Icons.view_agenda_outlined),
  studioColumns('Studio Columns', Icons.view_column_outlined),
  myWeek('My Regimen', Icons.bookmark_added_outlined),
  teachers('Teachers', Icons.people_outline),
  videos('Videos', Icons.video_library_outlined);

  const CalendarViewType(this.label, this.icon);
  final String label;
  final IconData icon;

  /// False for tabs that aren't a view of the calendar (no date strip,
  /// filters or Today button).
  bool get isCalendar => this != teachers && this != videos;
}

class ActiveViewNotifier extends Notifier<CalendarViewType> {
  @override
  CalendarViewType build() => CalendarViewType.genreAgenda;

  void select(CalendarViewType view) => state = view;
}

final activeViewProvider =
    NotifierProvider<ActiveViewNotifier, CalendarViewType>(ActiveViewNotifier.new);

class NYCStudioCalendarApp extends StatelessWidget {
  const NYCStudioCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NYC Solo Dance Calendar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      navigatorObservers: [routeStack],
      home: const CalendarHomeScreen(),
    );
  }
}

class CalendarHomeScreen extends ConsumerWidget {
  const CalendarHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeView = ref.watch(activeViewProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final isToday = selectedDate == today;
    final feed = ref.watch(feedProvider);

    return Scaffold(
      appBar: AppBar(
        title: !activeView.isCalendar
            ? Text(activeView.label, style: const TextStyle(fontWeight: FontWeight.bold))
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NYC Solo Dance Calendar',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              '${formatDate(selectedDate)} (${isEasternDst() ? "EDT" : "EST"})',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: !activeView.isCalendar ? null : [
          if (!isToday)
            TextButton(
              onPressed: () =>
                  ref.read(selectedDateProvider.notifier).select(today),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: const Text('Today', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          IconButton(
            icon: const Icon(Icons.repeat),
            tooltip: 'Beginner Workshop Series',
            onPressed: () => showSeriesList(context),
          ),
          PopupMenuButton<CalendarViewType>(
            icon: const Icon(Icons.view_carousel_outlined),
            tooltip: 'Switch Prototype View',
            initialValue: activeView,
            onSelected: (view) =>
                ref.read(activeViewProvider.notifier).select(view),
            itemBuilder: (context) => [
              for (final view in CalendarViewType.values.where((v) => v.isCalendar))
                PopupMenuItem(
                  value: view,
                  child: Row(
                    children: [
                      Icon(view.icon, size: 20),
                      const SizedBox(width: 8),
                      Text(view.label),
                    ],
                  ),
                ),
            ],
          ),
        ],
        bottom: !activeView.isCalendar ? null : PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: const [
              WeekStrip(),
              FilterRail(),
            ],
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch ((feed, activeView)) {
          (AsyncValue(hasValue: false, hasError: true), _) => FeedErrorView(
              key: const ValueKey('feed_error'),
              onRetry: () => ref.invalidate(feedProvider),
            ),
          (AsyncValue(hasValue: false), _) => const FeedLoadingView(
              key: ValueKey('feed_loading'),
            ),
          (_, CalendarViewType.genreAgenda) => const GenreAgendaView(
              key: ValueKey('genre_agenda'),
            ),
          (_, CalendarViewType.studioColumns) => const StudioColumnsView(
              key: ValueKey('studio_columns'),
            ),
          (_, CalendarViewType.myWeek) => const MyWeekView(
              key: ValueKey('my_week'),
            ),
          (_, CalendarViewType.teachers) => const TeachersView(
              key: ValueKey('teachers'),
            ),
          (_, CalendarViewType.videos) => const VideosView(
              key: ValueKey('videos'),
            ),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: activeView.index,
        onDestinationSelected: (idx) {
          ref.read(activeViewProvider.notifier).select(
                CalendarViewType.values[idx],
              );
        },
        destinations: [
          for (final view in CalendarViewType.values)
            DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              child: NavigationDestination(
                icon: Icon(view.icon),
                label: view.label,
              ),
            ),
        ],
      ),
    );
  }
}
