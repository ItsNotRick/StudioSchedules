import 'package:flutter_test/flutter_test.dart';
import 'package:nyc_dance_calendar/src/domain/class_videos.dart';
import 'package:nyc_dance_calendar/src/domain/models.dart';

ClassSession _session({
  required String id,
  String templateId = 'hiphop_wed',
  required ServiceDate date,
  int startMin = 18 * 60 + 30,
  String instructor = 'Alex Rivera',
  String? instructorKey,
  SessionStatus status = SessionStatus.scheduled,
}) =>
    ClassSession(
      id: id,
      templateId: templateId,
      studioId: StudioId.bdc,
      serviceDate: date,
      startMin: startMin,
      endMin: startMin + 90,
      instructor: instructor,
      instructorKey: instructorKey,
      isSubstitute: false,
      status: status,
      bookingUrl: 'https://example.com',
    );

ClassVideo _video({
  int id = 1,
  String templateId = 'hiphop_wed',
  int weekday = DateTime.wednesday,
  int startMin = 18 * 60 + 30,
  String instructor = 'Alex Rivera',
  String? instructorKey = 'alex rivera',
}) =>
    ClassVideo(
      id: id,
      templateId: templateId,
      studioId: StudioId.bdc,
      weekday: weekday,
      startMin: startMin,
      serviceDate: const ServiceDate(2026, 11, 18),
      classTitle: 'Hip-Hop',
      instructor: instructor,
      instructorKey: instructorKey,
      videoFileName: 'v$id.mp4',
      durationMs: 15000,
      fileSizeBytes: 2500000,
      createdAt: DateTime(2026, 11, 18),
      updatedAt: DateTime(2026, 11, 18),
    );

void main() {
  test('videosForSession matches all videos linked to the same recurring slot', () {
    const wed = ServiceDate(2026, 11, 25); // Wednesday
    const thu = ServiceDate(2026, 11, 26); // Thursday

    final wedSub = _session(
      id: 's_wed_sub',
      date: wed,
      instructor: 'Sub Teacher',
    );
    final wedOtherTime = _session(
      id: 's_wed_late',
      date: wed,
      startMin: 20 * 60,
    );
    final thuSameTpl = _session(
      id: 's_thu',
      date: thu,
    );

    final v1 = _video(id: 1);
    final v2 = _video(id: 2, instructor: 'Earlier Teacher', instructorKey: 'earlier teacher');
    final vOtherSlot = _video(id: 3, startMin: 20 * 60);

    final matched = videosForSession(wedSub, [v1, v2, vOtherSlot]);
    expect(matched.map((v) => v.id), [1, 2]);
    expect(videosForSession(wedOtherTime, [v1, v2, vOtherSlot]).map((v) => v.id), [3]);
    expect(videosForSession(thuSameTpl, [v1, v2]), isEmpty);
  });

  test('resolveLinkedSession prefers upcoming matching teacher, then falls back', () {
    const today = ServiceDate(2026, 11, 25); // Wednesday
    const pastWed = ServiceDate(2026, 11, 18);
    const nextWed = ServiceDate(2026, 12, 2);

    final video = _video();
    final past = _session(id: 'past', date: pastWed);
    final todayOtherTeacher = _session(
      id: 'today_other',
      date: today,
      instructor: 'Jamie Doe',
    );
    final nextAlex = _session(
      id: 'next_alex',
      date: nextWed,
      instructor: 'Alex Rivera',
    );

    expect(
      resolveLinkedSession(video, [past, todayOtherTeacher, nextAlex], today)?.id,
      'next_alex',
    );

    // When Alex isn't teaching this slot in the window, still links to the slot
    expect(
      resolveLinkedSession(video, [past, todayOtherTeacher], today)?.id,
      'today_other',
    );

    // When only a past session is in the window, returns that
    expect(
      resolveLinkedSession(video, [past], today)?.id,
      'past',
    );

    // When slot isn't on the schedule (or only removed tombstones), returns null
    final removed = _session(
      id: 'removed',
      date: today,
      status: SessionStatus.removed,
    );
    expect(resolveLinkedSession(video, [removed], today), isNull);
  });

  test('formats durations and file sizes cleanly', () {
    expect(formatDurationMs(5400), '0:05');
    expect(formatDurationMs(83000), '1:23');
    expect(formatDurationMs(3661000), '1:01:01');
    expect(formatPreciseDurationMs(12340), '0:12.3');
    expect(formatFileSize(512), '512 B');
    expect(formatFileSize(4096), '4 KB');
    expect(formatFileSize(2621440), '2.5 MB');
  });
}
