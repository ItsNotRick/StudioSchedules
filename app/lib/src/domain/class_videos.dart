import 'package:flutter/foundation.dart';

import 'models.dart';

/// A saved, app-private dance video linked to a recurring weekly class slot.
@immutable
class ClassVideo {
  const ClassVideo({
    required this.id,
    required this.templateId,
    required this.studioId,
    required this.weekday,
    required this.startMin,
    this.serviceDate,
    required this.classTitle,
    required this.instructor,
    this.instructorKey,
    this.label,
    required this.videoFileName,
    this.thumbnailFileName,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String templateId;
  final StudioId studioId;

  /// 1 = Monday .. 7 = Sunday.
  final int weekday;

  /// Minutes after midnight in America/New_York wall clock.
  final int startMin;

  /// Specific occurrence date when attached from a dated class, if known.
  final ServiceDate? serviceDate;

  /// Snapshots of the class at save time so the video remains intelligible
  /// even when the 14-day schedule window moves past that class.
  final String classTitle;
  final String instructor;
  final String? instructorKey;

  /// Optional user-provided caption/title.
  final String? label;

  /// Relative filenames inside `<ApplicationSupportDirectory>/videos/`.
  final String videoFileName;
  final String? thumbnailFileName;

  final int durationMs;
  final int fileSizeBytes;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayTitle =>
      (label != null && label!.trim().isNotEmpty) ? label!.trim() : classTitle;

  String get slotSummary => '${weekdayShort[weekday - 1]} ${formatTime(startMin)}';

  String? get teacherKey {
    if (instructorKey != null && instructorKey!.isNotEmpty) {
      return instructorKey;
    }
    if (instructor.trim().isEmpty) return null;
    return normalizeInstructor(instructor);
  }
}

/// Metadata identifying the class / recurring slot a new video is attached to.
@immutable
class ClassVideoLink {
  const ClassVideoLink({
    required this.templateId,
    required this.studioId,
    required this.weekday,
    required this.startMin,
    this.serviceDate,
    required this.classTitle,
    required this.instructor,
    this.instructorKey,
  });

  factory ClassVideoLink.fromSession(
    ClassSession session,
    ClassTemplate template,
  ) =>
      ClassVideoLink(
        templateId: session.templateId,
        studioId: session.studioId,
        weekday: session.serviceDate.weekday,
        startMin: session.startMin,
        serviceDate: session.serviceDate,
        classTitle: session.title ?? template.title,
        instructor: session.instructor,
        instructorKey: session.matchKey,
      );

  final String templateId;
  final StudioId studioId;
  final int weekday;
  final int startMin;
  final ServiceDate? serviceDate;
  final String classTitle;
  final String instructor;
  final String? instructorKey;
}

/// True when [video] belongs to [session]'s recurring weekly slot
/// (`templateId`, `weekday`, `startMin`).
bool matchesRecurringSlot(ClassVideo video, ClassSession session) =>
    video.templateId == session.templateId &&
    video.weekday == session.serviceDate.weekday &&
    video.startMin == session.startMin;

/// All videos linked to [session]'s recurring slot, preserving [allVideos]'s order.
List<ClassVideo> videosForSession(
  ClassSession session,
  List<ClassVideo> allVideos,
) =>
    allVideos.where((v) => matchesRecurringSlot(v, session)).toList();

/// Finds the best matching [ClassSession] in [sessions] for [video]'s
/// recurring slot so the Videos tab can link back to the class detail sheet.
///
/// Prefers:
/// 1. Upcoming non-removed sessions (`serviceDate >= today`) matching
///    `(templateId, weekday, startMin)` — preferring matching instructor and
///    `scheduled` over `cancelled`.
/// 2. Otherwise the most recent past session in the 14-day window (preferring
///    matching instructor).
/// Returns `null` when the slot is not on the current schedule.
ClassSession? resolveLinkedSession(
  ClassVideo video,
  Iterable<ClassSession> sessions,
  ServiceDate today,
) {
  final slotMatches = sessions
      .where((s) =>
          s.status != SessionStatus.removed && matchesRecurringSlot(video, s))
      .toList();
  if (slotMatches.isEmpty) return null;

  final key = video.teacherKey;
  bool matchesTeacher(ClassSession s) =>
      key != null &&
      (s.matchKey == key || normalizeInstructor(s.instructor) == key);

  final upcoming = slotMatches
      .where((s) => s.serviceDate.compareTo(today) >= 0)
      .toList()
    ..sort((a, b) {
      final teacherCmp =
          (matchesTeacher(b) ? 1 : 0).compareTo(matchesTeacher(a) ? 1 : 0);
      if (teacherCmp != 0) return teacherCmp;
      final dateCmp = a.serviceDate.compareTo(b.serviceDate);
      if (dateCmp != 0) return dateCmp;
      return a.status.index.compareTo(b.status.index);
    });
  if (upcoming.isNotEmpty) return upcoming.first;

  final past = slotMatches.toList()
    ..sort((a, b) {
      final teacherCmp =
          (matchesTeacher(b) ? 1 : 0).compareTo(matchesTeacher(a) ? 1 : 0);
      if (teacherCmp != 0) return teacherCmp;
      final dateCmp = b.serviceDate.compareTo(a.serviceDate);
      if (dateCmp != 0) return dateCmp;
      return a.status.index.compareTo(b.status.index);
    });
  return past.first;
}

/// Formats milliseconds as `m:ss` (or `h:mm:ss` for >= 1 hour).
String formatDurationMs(int ms) {
  final clamped = ms < 0 ? 0 : ms;
  final totalSeconds = (clamped / 1000).round();
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final secStr = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$secStr';
  }
  return '$minutes:$secStr';
}

/// Formats milliseconds with tenths of a second (`m:ss.t`) for precise trimming.
String formatPreciseDurationMs(int ms) {
  final clamped = ms < 0 ? 0 : ms;
  final totalTenths = clamped ~/ 100;
  final tenths = totalTenths % 10;
  final totalSeconds = totalTenths ~/ 10;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}.$tenths';
}

/// Formats a byte count into a compact human-readable string (`420 KB`, `12.4 MB`).
String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Formats a clip playback/export speed multiplier cleanly (`1x`, `0.5x`, `1.25x`, `2x`).
String formatClipSpeed(double speed) {
  if ((speed - speed.roundToDouble()).abs() < 0.001) {
    return '${speed.round()}x';
  }
  final s = speed.toStringAsFixed(2);
  if (s.endsWith('0')) {
    return '${s.substring(0, s.length - 1)}x';
  }
  return '${s}x';
}
