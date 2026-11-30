import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Students,
    Pets,
    StudentPets,
    Emotions,
    EmotionRecords,
    EmotionAnswers,
    Games,
    GameResults,
    Accessories,
    StudentAccessories,
    Backgrounds,
    StudentBackgrounds,
    StudentSettings,
    StudentProgress,
    AppPhrases,
    SyncQueue,
    GameQuestions,
    Proverbs,
    ProverbCatalogMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor}) : super(executor ?? _connect());

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _ensureIntegrityConstraints();
      await customStatement(
        'CREATE UNIQUE INDEX unique_students_remote_id ON students(remote_student_id) WHERE remote_student_id IS NOT NULL',
      );
      await customStatement(
        'CREATE UNIQUE INDEX unique_students_auth_user_id ON students(remote_auth_user_id) WHERE remote_auth_user_id IS NOT NULL',
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(pets, pets.selectionImage);
      if (from < 3) {
        await m.addColumn(students, students.remoteStudentId);
        await m.addColumn(students, students.remoteAuthUserId);
        await m.createTable(syncQueue);
        await customStatement(
          'CREATE UNIQUE INDEX unique_students_remote_id ON students(remote_student_id) WHERE remote_student_id IS NOT NULL',
        );
        await customStatement(
          'CREATE UNIQUE INDEX unique_students_auth_user_id ON students(remote_auth_user_id) WHERE remote_auth_user_id IS NOT NULL',
        );
      }
      if (from < 4) await m.addColumn(gameResults, gameResults.resultData);
      if (from < 5) await m.createTable(gameQuestions);
      if (from < 6) {
        await m.createTable(proverbs);
        await m.createTable(proverbCatalogMetadata);
      }
      // Version 8 brings every installation to the same integrity rules,
      // including upgraded databases, and adds the lifetime-star invariant.
      if (from < 8) await _ensureIntegrityConstraints();
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _ensureIntegrityConstraints() async {
    final duplicatePets = await customSelect('''
      SELECT student_id FROM student_pets
      WHERE is_selected = 1
      GROUP BY student_id HAVING COUNT(*) > 1 LIMIT 1
    ''').get();
    final duplicateBackgrounds = await customSelect('''
      SELECT student_id FROM student_backgrounds
      WHERE is_selected = 1
      GROUP BY student_id HAVING COUNT(*) > 1 LIMIT 1
    ''').get();
    final negativeStars = await customSelect('''
      SELECT student_id FROM student_progress WHERE stars < 0 LIMIT 1
    ''').get();
    final negativeLifetimeStars = await customSelect('''
      SELECT student_id FROM student_progress WHERE lifetime_stars < 0 LIMIT 1
    ''').get();

    if (duplicatePets.isNotEmpty ||
        duplicateBackgrounds.isNotEmpty ||
        negativeStars.isNotEmpty ||
        negativeLifetimeStars.isNotEmpty) {
      throw StateError(
        'Cannot apply database integrity constraints: existing data has '
        'multiple selected pets/backgrounds for a student or negative '
        'stars/lifetime_stars. Resolve the conflicting rows explicitly, then '
        'reopen the database. No existing rows were changed.',
      );
    }

    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS one_selected_pet_per_student ON student_pets(student_id) WHERE is_selected = 1',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS one_selected_background_per_student ON student_backgrounds(student_id) WHERE is_selected = 1',
    );
    await customStatement(
      "CREATE TRIGGER IF NOT EXISTS nonnegative_student_stars_insert BEFORE INSERT ON student_progress WHEN NEW.stars < 0 BEGIN SELECT RAISE(ABORT, 'stars cannot be negative'); END",
    );
    await customStatement(
      "CREATE TRIGGER IF NOT EXISTS nonnegative_student_stars_update BEFORE UPDATE OF stars ON student_progress WHEN NEW.stars < 0 BEGIN SELECT RAISE(ABORT, 'stars cannot be negative'); END",
    );
    await customStatement(
      "CREATE TRIGGER IF NOT EXISTS nonnegative_student_lifetime_stars_insert BEFORE INSERT ON student_progress WHEN NEW.lifetime_stars < 0 BEGIN SELECT RAISE(ABORT, 'lifetime_stars cannot be negative'); END",
    );
    await customStatement(
      "CREATE TRIGGER IF NOT EXISTS nonnegative_student_lifetime_stars_update BEFORE UPDATE OF lifetime_stars ON student_progress WHEN NEW.lifetime_stars < 0 BEGIN SELECT RAISE(ABORT, 'lifetime_stars cannot be negative'); END",
    );
  }
}

QueryExecutor _connect() => driftDatabase(
  name: 'tuyu.sqlite',
  web: DriftWebOptions(
    sqlite3Wasm: Uri.parse('sqlite3.wasm'),
    driftWorker: Uri.parse('drift_worker.js'),
    onResult: (result) {
      final implementation = result.chosenImplementation;
      // `developer.log` is emitted as console.debug on Flutter Web and can be
      // hidden by Chrome's default console level filters. `debugPrint` uses
      // Flutter's normal console output instead.
      debugPrint('Drift Web storage: ${implementation.name}');
      if (implementation.storageApi == null) {
        throw StateError(
          'No hay almacenamiento persistente disponible para tu sesión. '
          'SQLite en memoria no conserva los datos al cerrar el navegador.',
        );
      }
    },
  ),
);
