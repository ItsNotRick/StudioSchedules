import 'package:drift/drift.dart';

import '../../domain/class_videos.dart';
import '../../domain/models.dart';
import 'app_database.dart';

part 'class_videos_dao.g.dart';

/// Reads and writes app-private [ClassVideo] records.
@DriftAccessor(tables: [ClassVideos])
class ClassVideosDao extends DatabaseAccessor<AppDatabase>
    with _$ClassVideosDaoMixin {
  ClassVideosDao(super.db);

  /// All saved videos, newest first.
  Stream<List<ClassVideo>> watchAll() {
    final q = select(classVideos)
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return q.watch().map((rows) => rows.map(_toModel).toList());
  }

  Future<List<ClassVideo>> getAll() async {
    final q = select(classVideos)
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return (await q.get()).map(_toModel).toList();
  }

  Future<ClassVideo?> getById(int id) async {
    final row = await (select(classVideos)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<ClassVideo> insertVideo({
    required ClassVideoLink link,
    String? label,
    required String videoFileName,
    String? thumbnailFileName,
    required int durationMs,
    required int fileSizeBytes,
  }) async {
    final cleanLabel = _normalizeLabel(label);
    final now = DateTime.now();
    final id = await into(classVideos).insert(
      ClassVideosCompanion.insert(
        templateId: link.templateId,
        studioId: link.studioId.name,
        weekday: link.weekday,
        startMin: link.startMin,
        serviceDate: Value(link.serviceDate?.toString()),
        classTitle: link.classTitle,
        instructor: link.instructor,
        instructorKey: Value(link.instructorKey),
        label: Value(cleanLabel),
        videoFileName: videoFileName,
        thumbnailFileName: Value(thumbnailFileName),
        durationMs: durationMs,
        fileSizeBytes: fileSizeBytes,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return (await getById(id))!;
  }

  Future<void> updateLabel(int id, String? label) async {
    final cleanLabel = _normalizeLabel(label);
    await (update(classVideos)..where((t) => t.id.equals(id))).write(
      ClassVideosCompanion(
        label: Value(cleanLabel),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteVideo(int id) {
    return (delete(classVideos)..where((t) => t.id.equals(id))).go();
  }

  static String? _normalizeLabel(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static StudioId _parseStudioId(String raw) {
    for (final value in StudioId.values) {
      if (value.name == raw) return value;
    }
    return StudioId.bdc;
  }

  static ServiceDate? _parseServiceDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return ServiceDate.parse(raw);
    } catch (_) {
      return null;
    }
  }

  static ClassVideo _toModel(ClassVideoRow row) => ClassVideo(
        id: row.id,
        templateId: row.templateId,
        studioId: _parseStudioId(row.studioId),
        weekday: row.weekday,
        startMin: row.startMin,
        serviceDate: _parseServiceDate(row.serviceDate),
        classTitle: row.classTitle,
        instructor: row.instructor,
        instructorKey: row.instructorKey,
        label: row.label,
        videoFileName: row.videoFileName,
        thumbnailFileName: row.thumbnailFileName,
        durationMs: row.durationMs,
        fileSizeBytes: row.fileSizeBytes,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
}
