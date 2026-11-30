import 'package:drift/drift.dart';

class Students extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get schoolStage => text()();
  TextColumn get teacherEmail => text().nullable()();
  TextColumn get remoteStudentId => text().nullable()();
  TextColumn get remoteAuthUserId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class SyncQueue extends Table {
  TextColumn get eventId => text()();
  IntColumn get localStudentId => integer().references(Students, #id)();
  TextColumn get eventType => text()();
  IntColumn get sourceRecordId => integer()();
  DateTimeColumn get enqueuedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastErrorCode => text().nullable()();

  @override
  Set<Column> get primaryKey => {eventId};

  @override
  List<Set<Column>> get uniqueKeys => [
    {eventType, sourceRecordId},
  ];
}

class Pets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get sadImage => text().nullable()();
  TextColumn get normalImage => text().nullable()();
  TextColumn get happyImage => text().nullable()();
  TextColumn get selectionImage => text().nullable()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
}

class StudentPets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().references(Students, #id)();
  IntColumn get petId => integer().references(Pets, #id)();
  TextColumn get customName => text().nullable()();
  IntColumn get level => integer().withDefault(const Constant(1))();
  IntColumn get experience => integer().withDefault(const Constant(0))();
  TextColumn get mood => text().withDefault(const Constant('normal'))();
  BoolColumn get isSelected => boolean().withDefault(const Constant(false))();
  DateTimeColumn get acquiredAt => dateTime().withDefault(currentDateAndTime)();
  @override
  List<Set<Column>> get uniqueKeys => [
    {studentId, petId},
  ];
}

class Emotions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get imagePath => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get displayOrder => integer()();
}

class EmotionRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().references(Students, #id)();
  IntColumn get emotionId => integer().references(Emotions, #id)();
  DateTimeColumn get recordDate => dateTime().withDefault(currentDateAndTime)();
  TextColumn get notes => text().nullable()();
  TextColumn get stickers => text().withDefault(const Constant('[]'))();
}

class EmotionAnswers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get emotionRecordId =>
      integer().references(EmotionRecords, #id, onDelete: KeyAction.cascade)();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  IntColumn get answerOrder => integer()();
}

class Games extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
}

class GameResults extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().references(Students, #id)();
  IntColumn get gameId => integer().references(Games, #id)();
  IntColumn get score => integer().nullable()();
  TextColumn get resultData => text().nullable()();
  IntColumn get starsEarned => integer().withDefault(const Constant(0))();
  IntColumn get experienceEarned => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class Accessories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get imagePath => text().nullable()();
  TextColumn get category => text()();
  IntColumn get price => integer().withDefault(const Constant(0))();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
}

class StudentAccessories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().references(Students, #id)();
  IntColumn get accessoryId => integer().references(Accessories, #id)();
  BoolColumn get isEquipped => boolean().withDefault(const Constant(false))();
  DateTimeColumn get purchasedAt =>
      dateTime().withDefault(currentDateAndTime)();
  @override
  List<Set<Column>> get uniqueKeys => [
    {studentId, accessoryId},
  ];
}

class Backgrounds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get imagePath => text().nullable()();
  IntColumn get price => integer().withDefault(const Constant(0))();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
}

class StudentBackgrounds extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().references(Students, #id)();
  IntColumn get backgroundId => integer().references(Backgrounds, #id)();
  BoolColumn get isSelected => boolean().withDefault(const Constant(false))();
  DateTimeColumn get purchasedAt =>
      dateTime().withDefault(currentDateAndTime)();
  @override
  List<Set<Column>> get uniqueKeys => [
    {studentId, backgroundId},
  ];
}

class StudentSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().unique().references(Students, #id)();
  BoolColumn get soundEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get musicEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get textSize => integer().withDefault(const Constant(0))();
  BoolColumn get animationsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get highContrast => boolean().withDefault(const Constant(false))();
}

class StudentProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().unique().references(Students, #id)();
  IntColumn get stars => integer().withDefault(const Constant(12))();
  IntColumn get totalExperience => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  // State previously present in the legacy JSON and not represented by the requested schema.
  IntColumn get lifetimeStars => integer().withDefault(const Constant(12))();
  IntColumn get wellbeing => integer().withDefault(const Constant(35))();
  IntColumn get currentEmotionIndex => integer().nullable()();
  TextColumn get mascotMood => text().withDefault(const Constant('normal'))();
  TextColumn get rouletteDate => text().nullable()();
  TextColumn get completedGameIds => text().withDefault(const Constant('[]'))();
  TextColumn get unlockedEmotionIndices =>
      text().withDefault(const Constant('[]'))();
}

class AppPhrases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get phraseText => text().named('text')();
  TextColumn get category => text()();
  IntColumn get emotionId => integer().nullable().references(Emotions, #id)();
  TextColumn get schoolStage => text().nullable()();
  TextColumn get language => text().withDefault(const Constant('es'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get displayOrder => integer().withDefault(const Constant(0))();
}

class GameQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get gameId => text()();
  TextColumn get emotion => text()();
  TextColumn get schoolStage => text()();
  TextColumn get prompt => text()();
  TextColumn get correctAnswer => text()();
  TextColumn get incorrectAnswersJson => text()();
  IntColumn get displayOrder => integer()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get explanation => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Proverbs extends Table {
  TextColumn get id => text()();
  TextColumn get phraseStart => text()();
  TextColumn get optionA => text()();
  TextColumn get optionB => text()();
  TextColumn get optionC => text()();
  TextColumn get optionD => text()();
  TextColumn get correctOption => text()();
  TextColumn get schoolStage => text()();
  TextColumn get explanation => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class ProverbCatalogMetadata extends Table {
  TextColumn get catalogId => text()();
  IntColumn get version => integer()();

  @override
  Set<Column> get primaryKey => {catalogId};
}
