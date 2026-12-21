import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nyc_dance_calendar/src/data/database/app_database.dart';
import 'package:nyc_dance_calendar/src/domain/class_videos.dart';
import 'package:nyc_dance_calendar/src/domain/models.dart';

void main() {
  test('upgrading a v3 database adds class_videos and preserves v3 tables', () async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(setup: (raw) {
          raw.execute('''
            CREATE TABLE cached_feeds (
              "key" TEXT NOT NULL, json_payload TEXT NOT NULL, updated_at INTEGER NOT NULL,
              PRIMARY KEY ("key"));
            CREATE TABLE saved_regimen_slots (
              id TEXT NOT NULL, template_id TEXT NOT NULL, target_weekday INTEGER NOT NULL,
              target_start_min INTEGER NOT NULL, label TEXT NOT NULL, instructor_key TEXT NULL,
              created_at INTEGER NOT NULL, PRIMARY KEY (id));
            CREATE TABLE user_settings (
              "key" TEXT NOT NULL, value TEXT NOT NULL, PRIMARY KEY ("key"));
            CREATE TABLE teacher_notes (
              id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
              body TEXT NOT NULL, names_json TEXT NOT NULL,
              revision INTEGER NOT NULL DEFAULT 1,
              created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
            INSERT INTO teacher_notes (body, names_json, revision, created_at, updated_at)
              VALUES ('great warmup', '["Ana Lopez"]', 1, 100, 100);
            PRAGMA user_version = 3;
          ''');
        }),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);

    final notes = await db.teacherNotesDao.getAll();
    expect(notes.single.body, 'great warmup');

    final created = await db.classVideosDao.insertVideo(
      link: const ClassVideoLink(
        templateId: 'fixture_ballet',
        studioId: StudioId.bdc,
        weekday: DateTime.wednesday,
        startMin: 18 * 60,
        classTitle: 'Fixture Ballet',
        instructor: 'Ana Lopez',
      ),
      videoFileName: 'test.mp4',
      durationMs: 5000,
      fileSizeBytes: 1234,
    );
    expect((await db.classVideosDao.getById(created.id))?.videoFileName, 'test.mp4');

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, 4);
  });
}
