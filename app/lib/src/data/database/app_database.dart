import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'class_videos_dao.dart';
import 'teacher_notes_dao.dart';

part 'app_database.g.dart';

class CachedFeeds extends Table {
  TextColumn get key => text()();
  TextColumn get jsonPayload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

class SavedRegimenSlots extends Table {
  TextColumn get id => text()();
  TextColumn get templateId => text()();
  IntColumn get targetWeekday => integer()();
  IntColumn get targetStartMin => integer()();
  TextColumn get label => text()();
  // Canonical instructor key (v2). Null for rows saved before v2.
  TextColumn get instructorKey => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class UserSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Private notes about a teacher (v3). See docs/teacher-notes-design.md:
/// rows store the scraped names they were written under, never a teacher
/// key, and are only changed by explicit user actions.
@DataClassName('TeacherNoteRow')
class TeacherNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get body => text()();
  // JSON list of scraped names, oldest first.
  TextColumn get namesJson => text()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// App-private dance videos linked to a recurring class slot (v4).
/// Stores only relative filenames (`videoFileName`, `thumbnailFileName`)
/// resolved at runtime against ApplicationSupportDirectory.
@DataClassName('ClassVideoRow')
class ClassVideos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get templateId => text()();
  TextColumn get studioId => text()();
  IntColumn get weekday => integer()();
  IntColumn get startMin => integer()();
  TextColumn get serviceDate => text().nullable()();
  TextColumn get classTitle => text()();
  TextColumn get instructor => text()();
  TextColumn get instructorKey => text().nullable()();
  TextColumn get label => text().nullable()();
  TextColumn get videoFileName => text()();
  TextColumn get thumbnailFileName => text().nullable()();
  IntColumn get durationMs => integer()();
  IntColumn get fileSizeBytes => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DriftDatabase(
  tables: [CachedFeeds, SavedRegimenSlots, UserSettings, TeacherNotes, ClassVideos],
  daos: [TeacherNotesDao, ClassVideosDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(savedRegimenSlots, savedRegimenSlots.instructorKey);
          }
          if (from < 3) {
            await m.createTable(teacherNotes);
          }
          if (from < 4) {
            await m.createTable(classVideos);
          }
        },
      );

  // Cached feed operations
  Future<void> saveFeedJson(String key, String jsonPayload) {
    return into(cachedFeeds).insertOnConflictUpdate(
      CachedFeedsCompanion.insert(
        key: key,
        jsonPayload: jsonPayload,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<String?> getFeedJson(String key) async {
    final query = select(cachedFeeds)..where((tbl) => tbl.key.equals(key));
    final result = await query.getSingleOrNull();
    return result?.jsonPayload;
  }

  // Saved regimen slots
  Future<List<SavedRegimenSlot>> getAllSavedSlots() {
    return select(savedRegimenSlots).get();
  }

  Future<void> insertOrUpdateSlot(SavedRegimenSlotsCompanion slot) {
    return into(savedRegimenSlots).insertOnConflictUpdate(slot);
  }

  Future<int> deleteSlot(String id) {
    return (delete(savedRegimenSlots)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<int> deleteSlotsByIds(Iterable<String> ids) {
    final idList = ids.toList();
    if (idList.isEmpty) return Future.value(0);
    return (delete(savedRegimenSlots)..where((tbl) => tbl.id.isIn(idList)))
        .go();
  }

  // User settings
  Future<void> setSetting(String key, String value) {
    return into(userSettings).insertOnConflictUpdate(
      UserSettingsCompanion.insert(key: key, value: value),
    );
  }

  Future<String?> getSetting(String key) async {
    final query = select(userSettings)..where((tbl) => tbl.key.equals(key));
    final row = await query.getSingleOrNull();
    return row?.value;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'nyc_dance_calendar.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
