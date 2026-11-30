// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StudentsTable extends Students with TableInfo<$StudentsTable, Student> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schoolStageMeta = const VerificationMeta(
    'schoolStage',
  );
  @override
  late final GeneratedColumn<String> schoolStage = GeneratedColumn<String>(
    'school_stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teacherEmailMeta = const VerificationMeta(
    'teacherEmail',
  );
  @override
  late final GeneratedColumn<String> teacherEmail = GeneratedColumn<String>(
    'teacher_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteStudentIdMeta = const VerificationMeta(
    'remoteStudentId',
  );
  @override
  late final GeneratedColumn<String> remoteStudentId = GeneratedColumn<String>(
    'remote_student_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteAuthUserIdMeta = const VerificationMeta(
    'remoteAuthUserId',
  );
  @override
  late final GeneratedColumn<String> remoteAuthUserId = GeneratedColumn<String>(
    'remote_auth_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    schoolStage,
    teacherEmail,
    remoteStudentId,
    remoteAuthUserId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'students';
  @override
  VerificationContext validateIntegrity(
    Insertable<Student> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('school_stage')) {
      context.handle(
        _schoolStageMeta,
        schoolStage.isAcceptableOrUnknown(
          data['school_stage']!,
          _schoolStageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schoolStageMeta);
    }
    if (data.containsKey('teacher_email')) {
      context.handle(
        _teacherEmailMeta,
        teacherEmail.isAcceptableOrUnknown(
          data['teacher_email']!,
          _teacherEmailMeta,
        ),
      );
    }
    if (data.containsKey('remote_student_id')) {
      context.handle(
        _remoteStudentIdMeta,
        remoteStudentId.isAcceptableOrUnknown(
          data['remote_student_id']!,
          _remoteStudentIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_auth_user_id')) {
      context.handle(
        _remoteAuthUserIdMeta,
        remoteAuthUserId.isAcceptableOrUnknown(
          data['remote_auth_user_id']!,
          _remoteAuthUserIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Student map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Student(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      schoolStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_stage'],
      )!,
      teacherEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}teacher_email'],
      ),
      remoteStudentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_student_id'],
      ),
      remoteAuthUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_auth_user_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StudentsTable createAlias(String alias) {
    return $StudentsTable(attachedDatabase, alias);
  }
}

class Student extends DataClass implements Insertable<Student> {
  final int id;
  final String name;
  final String schoolStage;
  final String? teacherEmail;
  final String? remoteStudentId;
  final String? remoteAuthUserId;
  final DateTime createdAt;
  const Student({
    required this.id,
    required this.name,
    required this.schoolStage,
    this.teacherEmail,
    this.remoteStudentId,
    this.remoteAuthUserId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['school_stage'] = Variable<String>(schoolStage);
    if (!nullToAbsent || teacherEmail != null) {
      map['teacher_email'] = Variable<String>(teacherEmail);
    }
    if (!nullToAbsent || remoteStudentId != null) {
      map['remote_student_id'] = Variable<String>(remoteStudentId);
    }
    if (!nullToAbsent || remoteAuthUserId != null) {
      map['remote_auth_user_id'] = Variable<String>(remoteAuthUserId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StudentsCompanion toCompanion(bool nullToAbsent) {
    return StudentsCompanion(
      id: Value(id),
      name: Value(name),
      schoolStage: Value(schoolStage),
      teacherEmail: teacherEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(teacherEmail),
      remoteStudentId: remoteStudentId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteStudentId),
      remoteAuthUserId: remoteAuthUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteAuthUserId),
      createdAt: Value(createdAt),
    );
  }

  factory Student.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Student(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      schoolStage: serializer.fromJson<String>(json['schoolStage']),
      teacherEmail: serializer.fromJson<String?>(json['teacherEmail']),
      remoteStudentId: serializer.fromJson<String?>(json['remoteStudentId']),
      remoteAuthUserId: serializer.fromJson<String?>(json['remoteAuthUserId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'schoolStage': serializer.toJson<String>(schoolStage),
      'teacherEmail': serializer.toJson<String?>(teacherEmail),
      'remoteStudentId': serializer.toJson<String?>(remoteStudentId),
      'remoteAuthUserId': serializer.toJson<String?>(remoteAuthUserId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Student copyWith({
    int? id,
    String? name,
    String? schoolStage,
    Value<String?> teacherEmail = const Value.absent(),
    Value<String?> remoteStudentId = const Value.absent(),
    Value<String?> remoteAuthUserId = const Value.absent(),
    DateTime? createdAt,
  }) => Student(
    id: id ?? this.id,
    name: name ?? this.name,
    schoolStage: schoolStage ?? this.schoolStage,
    teacherEmail: teacherEmail.present ? teacherEmail.value : this.teacherEmail,
    remoteStudentId: remoteStudentId.present
        ? remoteStudentId.value
        : this.remoteStudentId,
    remoteAuthUserId: remoteAuthUserId.present
        ? remoteAuthUserId.value
        : this.remoteAuthUserId,
    createdAt: createdAt ?? this.createdAt,
  );
  Student copyWithCompanion(StudentsCompanion data) {
    return Student(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      schoolStage: data.schoolStage.present
          ? data.schoolStage.value
          : this.schoolStage,
      teacherEmail: data.teacherEmail.present
          ? data.teacherEmail.value
          : this.teacherEmail,
      remoteStudentId: data.remoteStudentId.present
          ? data.remoteStudentId.value
          : this.remoteStudentId,
      remoteAuthUserId: data.remoteAuthUserId.present
          ? data.remoteAuthUserId.value
          : this.remoteAuthUserId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Student(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('teacherEmail: $teacherEmail, ')
          ..write('remoteStudentId: $remoteStudentId, ')
          ..write('remoteAuthUserId: $remoteAuthUserId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    schoolStage,
    teacherEmail,
    remoteStudentId,
    remoteAuthUserId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Student &&
          other.id == this.id &&
          other.name == this.name &&
          other.schoolStage == this.schoolStage &&
          other.teacherEmail == this.teacherEmail &&
          other.remoteStudentId == this.remoteStudentId &&
          other.remoteAuthUserId == this.remoteAuthUserId &&
          other.createdAt == this.createdAt);
}

class StudentsCompanion extends UpdateCompanion<Student> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> schoolStage;
  final Value<String?> teacherEmail;
  final Value<String?> remoteStudentId;
  final Value<String?> remoteAuthUserId;
  final Value<DateTime> createdAt;
  const StudentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.schoolStage = const Value.absent(),
    this.teacherEmail = const Value.absent(),
    this.remoteStudentId = const Value.absent(),
    this.remoteAuthUserId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StudentsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String schoolStage,
    this.teacherEmail = const Value.absent(),
    this.remoteStudentId = const Value.absent(),
    this.remoteAuthUserId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       schoolStage = Value(schoolStage);
  static Insertable<Student> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? schoolStage,
    Expression<String>? teacherEmail,
    Expression<String>? remoteStudentId,
    Expression<String>? remoteAuthUserId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (schoolStage != null) 'school_stage': schoolStage,
      if (teacherEmail != null) 'teacher_email': teacherEmail,
      if (remoteStudentId != null) 'remote_student_id': remoteStudentId,
      if (remoteAuthUserId != null) 'remote_auth_user_id': remoteAuthUserId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StudentsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? schoolStage,
    Value<String?>? teacherEmail,
    Value<String?>? remoteStudentId,
    Value<String?>? remoteAuthUserId,
    Value<DateTime>? createdAt,
  }) {
    return StudentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      schoolStage: schoolStage ?? this.schoolStage,
      teacherEmail: teacherEmail ?? this.teacherEmail,
      remoteStudentId: remoteStudentId ?? this.remoteStudentId,
      remoteAuthUserId: remoteAuthUserId ?? this.remoteAuthUserId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (schoolStage.present) {
      map['school_stage'] = Variable<String>(schoolStage.value);
    }
    if (teacherEmail.present) {
      map['teacher_email'] = Variable<String>(teacherEmail.value);
    }
    if (remoteStudentId.present) {
      map['remote_student_id'] = Variable<String>(remoteStudentId.value);
    }
    if (remoteAuthUserId.present) {
      map['remote_auth_user_id'] = Variable<String>(remoteAuthUserId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('teacherEmail: $teacherEmail, ')
          ..write('remoteStudentId: $remoteStudentId, ')
          ..write('remoteAuthUserId: $remoteAuthUserId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PetsTable extends Pets with TableInfo<$PetsTable, Pet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sadImageMeta = const VerificationMeta(
    'sadImage',
  );
  @override
  late final GeneratedColumn<String> sadImage = GeneratedColumn<String>(
    'sad_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _normalImageMeta = const VerificationMeta(
    'normalImage',
  );
  @override
  late final GeneratedColumn<String> normalImage = GeneratedColumn<String>(
    'normal_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _happyImageMeta = const VerificationMeta(
    'happyImage',
  );
  @override
  late final GeneratedColumn<String> happyImage = GeneratedColumn<String>(
    'happy_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selectionImageMeta = const VerificationMeta(
    'selectionImage',
  );
  @override
  late final GeneratedColumn<String> selectionImage = GeneratedColumn<String>(
    'selection_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    sadImage,
    normalImage,
    happyImage,
    selectionImage,
    isAvailable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('sad_image')) {
      context.handle(
        _sadImageMeta,
        sadImage.isAcceptableOrUnknown(data['sad_image']!, _sadImageMeta),
      );
    }
    if (data.containsKey('normal_image')) {
      context.handle(
        _normalImageMeta,
        normalImage.isAcceptableOrUnknown(
          data['normal_image']!,
          _normalImageMeta,
        ),
      );
    }
    if (data.containsKey('happy_image')) {
      context.handle(
        _happyImageMeta,
        happyImage.isAcceptableOrUnknown(data['happy_image']!, _happyImageMeta),
      );
    }
    if (data.containsKey('selection_image')) {
      context.handle(
        _selectionImageMeta,
        selectionImage.isAcceptableOrUnknown(
          data['selection_image']!,
          _selectionImageMeta,
        ),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      sadImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sad_image'],
      ),
      normalImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normal_image'],
      ),
      happyImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}happy_image'],
      ),
      selectionImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selection_image'],
      ),
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
    );
  }

  @override
  $PetsTable createAlias(String alias) {
    return $PetsTable(attachedDatabase, alias);
  }
}

class Pet extends DataClass implements Insertable<Pet> {
  final int id;
  final String name;
  final String description;
  final String? sadImage;
  final String? normalImage;
  final String? happyImage;
  final String? selectionImage;
  final bool isAvailable;
  const Pet({
    required this.id,
    required this.name,
    required this.description,
    this.sadImage,
    this.normalImage,
    this.happyImage,
    this.selectionImage,
    required this.isAvailable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || sadImage != null) {
      map['sad_image'] = Variable<String>(sadImage);
    }
    if (!nullToAbsent || normalImage != null) {
      map['normal_image'] = Variable<String>(normalImage);
    }
    if (!nullToAbsent || happyImage != null) {
      map['happy_image'] = Variable<String>(happyImage);
    }
    if (!nullToAbsent || selectionImage != null) {
      map['selection_image'] = Variable<String>(selectionImage);
    }
    map['is_available'] = Variable<bool>(isAvailable);
    return map;
  }

  PetsCompanion toCompanion(bool nullToAbsent) {
    return PetsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      sadImage: sadImage == null && nullToAbsent
          ? const Value.absent()
          : Value(sadImage),
      normalImage: normalImage == null && nullToAbsent
          ? const Value.absent()
          : Value(normalImage),
      happyImage: happyImage == null && nullToAbsent
          ? const Value.absent()
          : Value(happyImage),
      selectionImage: selectionImage == null && nullToAbsent
          ? const Value.absent()
          : Value(selectionImage),
      isAvailable: Value(isAvailable),
    );
  }

  factory Pet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pet(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      sadImage: serializer.fromJson<String?>(json['sadImage']),
      normalImage: serializer.fromJson<String?>(json['normalImage']),
      happyImage: serializer.fromJson<String?>(json['happyImage']),
      selectionImage: serializer.fromJson<String?>(json['selectionImage']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'sadImage': serializer.toJson<String?>(sadImage),
      'normalImage': serializer.toJson<String?>(normalImage),
      'happyImage': serializer.toJson<String?>(happyImage),
      'selectionImage': serializer.toJson<String?>(selectionImage),
      'isAvailable': serializer.toJson<bool>(isAvailable),
    };
  }

  Pet copyWith({
    int? id,
    String? name,
    String? description,
    Value<String?> sadImage = const Value.absent(),
    Value<String?> normalImage = const Value.absent(),
    Value<String?> happyImage = const Value.absent(),
    Value<String?> selectionImage = const Value.absent(),
    bool? isAvailable,
  }) => Pet(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    sadImage: sadImage.present ? sadImage.value : this.sadImage,
    normalImage: normalImage.present ? normalImage.value : this.normalImage,
    happyImage: happyImage.present ? happyImage.value : this.happyImage,
    selectionImage: selectionImage.present
        ? selectionImage.value
        : this.selectionImage,
    isAvailable: isAvailable ?? this.isAvailable,
  );
  Pet copyWithCompanion(PetsCompanion data) {
    return Pet(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      sadImage: data.sadImage.present ? data.sadImage.value : this.sadImage,
      normalImage: data.normalImage.present
          ? data.normalImage.value
          : this.normalImage,
      happyImage: data.happyImage.present
          ? data.happyImage.value
          : this.happyImage,
      selectionImage: data.selectionImage.present
          ? data.selectionImage.value
          : this.selectionImage,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pet(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sadImage: $sadImage, ')
          ..write('normalImage: $normalImage, ')
          ..write('happyImage: $happyImage, ')
          ..write('selectionImage: $selectionImage, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    sadImage,
    normalImage,
    happyImage,
    selectionImage,
    isAvailable,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pet &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.sadImage == this.sadImage &&
          other.normalImage == this.normalImage &&
          other.happyImage == this.happyImage &&
          other.selectionImage == this.selectionImage &&
          other.isAvailable == this.isAvailable);
}

class PetsCompanion extends UpdateCompanion<Pet> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> sadImage;
  final Value<String?> normalImage;
  final Value<String?> happyImage;
  final Value<String?> selectionImage;
  final Value<bool> isAvailable;
  const PetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.sadImage = const Value.absent(),
    this.normalImage = const Value.absent(),
    this.happyImage = const Value.absent(),
    this.selectionImage = const Value.absent(),
    this.isAvailable = const Value.absent(),
  });
  PetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.sadImage = const Value.absent(),
    this.normalImage = const Value.absent(),
    this.happyImage = const Value.absent(),
    this.selectionImage = const Value.absent(),
    this.isAvailable = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Pet> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? sadImage,
    Expression<String>? normalImage,
    Expression<String>? happyImage,
    Expression<String>? selectionImage,
    Expression<bool>? isAvailable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (sadImage != null) 'sad_image': sadImage,
      if (normalImage != null) 'normal_image': normalImage,
      if (happyImage != null) 'happy_image': happyImage,
      if (selectionImage != null) 'selection_image': selectionImage,
      if (isAvailable != null) 'is_available': isAvailable,
    });
  }

  PetsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? sadImage,
    Value<String?>? normalImage,
    Value<String?>? happyImage,
    Value<String?>? selectionImage,
    Value<bool>? isAvailable,
  }) {
    return PetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sadImage: sadImage ?? this.sadImage,
      normalImage: normalImage ?? this.normalImage,
      happyImage: happyImage ?? this.happyImage,
      selectionImage: selectionImage ?? this.selectionImage,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sadImage.present) {
      map['sad_image'] = Variable<String>(sadImage.value);
    }
    if (normalImage.present) {
      map['normal_image'] = Variable<String>(normalImage.value);
    }
    if (happyImage.present) {
      map['happy_image'] = Variable<String>(happyImage.value);
    }
    if (selectionImage.present) {
      map['selection_image'] = Variable<String>(selectionImage.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sadImage: $sadImage, ')
          ..write('normalImage: $normalImage, ')
          ..write('happyImage: $happyImage, ')
          ..write('selectionImage: $selectionImage, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }
}

class $StudentPetsTable extends StudentPets
    with TableInfo<$StudentPetsTable, StudentPet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentPetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id)',
    ),
  );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _experienceMeta = const VerificationMeta(
    'experience',
  );
  @override
  late final GeneratedColumn<int> experience = GeneratedColumn<int>(
    'experience',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _isSelectedMeta = const VerificationMeta(
    'isSelected',
  );
  @override
  late final GeneratedColumn<bool> isSelected = GeneratedColumn<bool>(
    'is_selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_selected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _acquiredAtMeta = const VerificationMeta(
    'acquiredAt',
  );
  @override
  late final GeneratedColumn<DateTime> acquiredAt = GeneratedColumn<DateTime>(
    'acquired_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    petId,
    customName,
    level,
    experience,
    mood,
    isSelected,
    acquiredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentPet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('experience')) {
      context.handle(
        _experienceMeta,
        experience.isAcceptableOrUnknown(data['experience']!, _experienceMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('is_selected')) {
      context.handle(
        _isSelectedMeta,
        isSelected.isAcceptableOrUnknown(data['is_selected']!, _isSelectedMeta),
      );
    }
    if (data.containsKey('acquired_at')) {
      context.handle(
        _acquiredAtMeta,
        acquiredAt.isAcceptableOrUnknown(data['acquired_at']!, _acquiredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {studentId, petId},
  ];
  @override
  StudentPet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentPet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      experience: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}experience'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      isSelected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_selected'],
      )!,
      acquiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acquired_at'],
      )!,
    );
  }

  @override
  $StudentPetsTable createAlias(String alias) {
    return $StudentPetsTable(attachedDatabase, alias);
  }
}

class StudentPet extends DataClass implements Insertable<StudentPet> {
  final int id;
  final int studentId;
  final int petId;
  final String? customName;
  final int level;
  final int experience;
  final String mood;
  final bool isSelected;
  final DateTime acquiredAt;
  const StudentPet({
    required this.id,
    required this.studentId,
    required this.petId,
    this.customName,
    required this.level,
    required this.experience,
    required this.mood,
    required this.isSelected,
    required this.acquiredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['pet_id'] = Variable<int>(petId);
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    map['level'] = Variable<int>(level);
    map['experience'] = Variable<int>(experience);
    map['mood'] = Variable<String>(mood);
    map['is_selected'] = Variable<bool>(isSelected);
    map['acquired_at'] = Variable<DateTime>(acquiredAt);
    return map;
  }

  StudentPetsCompanion toCompanion(bool nullToAbsent) {
    return StudentPetsCompanion(
      id: Value(id),
      studentId: Value(studentId),
      petId: Value(petId),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      level: Value(level),
      experience: Value(experience),
      mood: Value(mood),
      isSelected: Value(isSelected),
      acquiredAt: Value(acquiredAt),
    );
  }

  factory StudentPet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentPet(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      petId: serializer.fromJson<int>(json['petId']),
      customName: serializer.fromJson<String?>(json['customName']),
      level: serializer.fromJson<int>(json['level']),
      experience: serializer.fromJson<int>(json['experience']),
      mood: serializer.fromJson<String>(json['mood']),
      isSelected: serializer.fromJson<bool>(json['isSelected']),
      acquiredAt: serializer.fromJson<DateTime>(json['acquiredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'petId': serializer.toJson<int>(petId),
      'customName': serializer.toJson<String?>(customName),
      'level': serializer.toJson<int>(level),
      'experience': serializer.toJson<int>(experience),
      'mood': serializer.toJson<String>(mood),
      'isSelected': serializer.toJson<bool>(isSelected),
      'acquiredAt': serializer.toJson<DateTime>(acquiredAt),
    };
  }

  StudentPet copyWith({
    int? id,
    int? studentId,
    int? petId,
    Value<String?> customName = const Value.absent(),
    int? level,
    int? experience,
    String? mood,
    bool? isSelected,
    DateTime? acquiredAt,
  }) => StudentPet(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    petId: petId ?? this.petId,
    customName: customName.present ? customName.value : this.customName,
    level: level ?? this.level,
    experience: experience ?? this.experience,
    mood: mood ?? this.mood,
    isSelected: isSelected ?? this.isSelected,
    acquiredAt: acquiredAt ?? this.acquiredAt,
  );
  StudentPet copyWithCompanion(StudentPetsCompanion data) {
    return StudentPet(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      petId: data.petId.present ? data.petId.value : this.petId,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      level: data.level.present ? data.level.value : this.level,
      experience: data.experience.present
          ? data.experience.value
          : this.experience,
      mood: data.mood.present ? data.mood.value : this.mood,
      isSelected: data.isSelected.present
          ? data.isSelected.value
          : this.isSelected,
      acquiredAt: data.acquiredAt.present
          ? data.acquiredAt.value
          : this.acquiredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentPet(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('petId: $petId, ')
          ..write('customName: $customName, ')
          ..write('level: $level, ')
          ..write('experience: $experience, ')
          ..write('mood: $mood, ')
          ..write('isSelected: $isSelected, ')
          ..write('acquiredAt: $acquiredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    petId,
    customName,
    level,
    experience,
    mood,
    isSelected,
    acquiredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentPet &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.petId == this.petId &&
          other.customName == this.customName &&
          other.level == this.level &&
          other.experience == this.experience &&
          other.mood == this.mood &&
          other.isSelected == this.isSelected &&
          other.acquiredAt == this.acquiredAt);
}

class StudentPetsCompanion extends UpdateCompanion<StudentPet> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<int> petId;
  final Value<String?> customName;
  final Value<int> level;
  final Value<int> experience;
  final Value<String> mood;
  final Value<bool> isSelected;
  final Value<DateTime> acquiredAt;
  const StudentPetsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.petId = const Value.absent(),
    this.customName = const Value.absent(),
    this.level = const Value.absent(),
    this.experience = const Value.absent(),
    this.mood = const Value.absent(),
    this.isSelected = const Value.absent(),
    this.acquiredAt = const Value.absent(),
  });
  StudentPetsCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required int petId,
    this.customName = const Value.absent(),
    this.level = const Value.absent(),
    this.experience = const Value.absent(),
    this.mood = const Value.absent(),
    this.isSelected = const Value.absent(),
    this.acquiredAt = const Value.absent(),
  }) : studentId = Value(studentId),
       petId = Value(petId);
  static Insertable<StudentPet> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? petId,
    Expression<String>? customName,
    Expression<int>? level,
    Expression<int>? experience,
    Expression<String>? mood,
    Expression<bool>? isSelected,
    Expression<DateTime>? acquiredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (petId != null) 'pet_id': petId,
      if (customName != null) 'custom_name': customName,
      if (level != null) 'level': level,
      if (experience != null) 'experience': experience,
      if (mood != null) 'mood': mood,
      if (isSelected != null) 'is_selected': isSelected,
      if (acquiredAt != null) 'acquired_at': acquiredAt,
    });
  }

  StudentPetsCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<int>? petId,
    Value<String?>? customName,
    Value<int>? level,
    Value<int>? experience,
    Value<String>? mood,
    Value<bool>? isSelected,
    Value<DateTime>? acquiredAt,
  }) {
    return StudentPetsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      petId: petId ?? this.petId,
      customName: customName ?? this.customName,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      mood: mood ?? this.mood,
      isSelected: isSelected ?? this.isSelected,
      acquiredAt: acquiredAt ?? this.acquiredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (experience.present) {
      map['experience'] = Variable<int>(experience.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (isSelected.present) {
      map['is_selected'] = Variable<bool>(isSelected.value);
    }
    if (acquiredAt.present) {
      map['acquired_at'] = Variable<DateTime>(acquiredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentPetsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('petId: $petId, ')
          ..write('customName: $customName, ')
          ..write('level: $level, ')
          ..write('experience: $experience, ')
          ..write('mood: $mood, ')
          ..write('isSelected: $isSelected, ')
          ..write('acquiredAt: $acquiredAt')
          ..write(')'))
        .toString();
  }
}

class $EmotionsTable extends Emotions with TableInfo<$EmotionsTable, Emotion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmotionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    imagePath,
    color,
    displayOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emotions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Emotion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Emotion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Emotion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $EmotionsTable createAlias(String alias) {
    return $EmotionsTable(attachedDatabase, alias);
  }
}

class Emotion extends DataClass implements Insertable<Emotion> {
  final int id;
  final String name;
  final String description;
  final String? imagePath;
  final String? color;
  final int displayOrder;
  const Emotion({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath,
    this.color,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  EmotionsCompanion toCompanion(bool nullToAbsent) {
    return EmotionsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      displayOrder: Value(displayOrder),
    );
  }

  factory Emotion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Emotion(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      color: serializer.fromJson<String?>(json['color']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'imagePath': serializer.toJson<String?>(imagePath),
      'color': serializer.toJson<String?>(color),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  Emotion copyWith({
    int? id,
    String? name,
    String? description,
    Value<String?> imagePath = const Value.absent(),
    Value<String?> color = const Value.absent(),
    int? displayOrder,
  }) => Emotion(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    color: color.present ? color.value : this.color,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  Emotion copyWithCompanion(EmotionsCompanion data) {
    return Emotion(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      color: data.color.present ? data.color.value : this.color,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Emotion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, imagePath, color, displayOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Emotion &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.color == this.color &&
          other.displayOrder == this.displayOrder);
}

class EmotionsCompanion extends UpdateCompanion<Emotion> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> imagePath;
  final Value<String?> color;
  final Value<int> displayOrder;
  const EmotionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
  });
  EmotionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.color = const Value.absent(),
    required int displayOrder,
  }) : name = Value(name),
       displayOrder = Value(displayOrder);
  static Insertable<Emotion> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<String>? color,
    Expression<int>? displayOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (color != null) 'color': color,
      if (displayOrder != null) 'display_order': displayOrder,
    });
  }

  EmotionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? imagePath,
    Value<String?>? color,
    Value<int>? displayOrder,
  }) {
    return EmotionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      color: color ?? this.color,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmotionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }
}

class $EmotionRecordsTable extends EmotionRecords
    with TableInfo<$EmotionRecordsTable, EmotionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmotionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _emotionIdMeta = const VerificationMeta(
    'emotionId',
  );
  @override
  late final GeneratedColumn<int> emotionId = GeneratedColumn<int>(
    'emotion_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES emotions (id)',
    ),
  );
  static const VerificationMeta _recordDateMeta = const VerificationMeta(
    'recordDate',
  );
  @override
  late final GeneratedColumn<DateTime> recordDate = GeneratedColumn<DateTime>(
    'record_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stickersMeta = const VerificationMeta(
    'stickers',
  );
  @override
  late final GeneratedColumn<String> stickers = GeneratedColumn<String>(
    'stickers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    emotionId,
    recordDate,
    notes,
    stickers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emotion_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmotionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('emotion_id')) {
      context.handle(
        _emotionIdMeta,
        emotionId.isAcceptableOrUnknown(data['emotion_id']!, _emotionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_emotionIdMeta);
    }
    if (data.containsKey('record_date')) {
      context.handle(
        _recordDateMeta,
        recordDate.isAcceptableOrUnknown(data['record_date']!, _recordDateMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('stickers')) {
      context.handle(
        _stickersMeta,
        stickers.isAcceptableOrUnknown(data['stickers']!, _stickersMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmotionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmotionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      emotionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emotion_id'],
      )!,
      recordDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}record_date'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      stickers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stickers'],
      )!,
    );
  }

  @override
  $EmotionRecordsTable createAlias(String alias) {
    return $EmotionRecordsTable(attachedDatabase, alias);
  }
}

class EmotionRecord extends DataClass implements Insertable<EmotionRecord> {
  final int id;
  final int studentId;
  final int emotionId;
  final DateTime recordDate;
  final String? notes;
  final String stickers;
  const EmotionRecord({
    required this.id,
    required this.studentId,
    required this.emotionId,
    required this.recordDate,
    this.notes,
    required this.stickers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['emotion_id'] = Variable<int>(emotionId);
    map['record_date'] = Variable<DateTime>(recordDate);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['stickers'] = Variable<String>(stickers);
    return map;
  }

  EmotionRecordsCompanion toCompanion(bool nullToAbsent) {
    return EmotionRecordsCompanion(
      id: Value(id),
      studentId: Value(studentId),
      emotionId: Value(emotionId),
      recordDate: Value(recordDate),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      stickers: Value(stickers),
    );
  }

  factory EmotionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmotionRecord(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      emotionId: serializer.fromJson<int>(json['emotionId']),
      recordDate: serializer.fromJson<DateTime>(json['recordDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      stickers: serializer.fromJson<String>(json['stickers']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'emotionId': serializer.toJson<int>(emotionId),
      'recordDate': serializer.toJson<DateTime>(recordDate),
      'notes': serializer.toJson<String?>(notes),
      'stickers': serializer.toJson<String>(stickers),
    };
  }

  EmotionRecord copyWith({
    int? id,
    int? studentId,
    int? emotionId,
    DateTime? recordDate,
    Value<String?> notes = const Value.absent(),
    String? stickers,
  }) => EmotionRecord(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    emotionId: emotionId ?? this.emotionId,
    recordDate: recordDate ?? this.recordDate,
    notes: notes.present ? notes.value : this.notes,
    stickers: stickers ?? this.stickers,
  );
  EmotionRecord copyWithCompanion(EmotionRecordsCompanion data) {
    return EmotionRecord(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      emotionId: data.emotionId.present ? data.emotionId.value : this.emotionId,
      recordDate: data.recordDate.present
          ? data.recordDate.value
          : this.recordDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      stickers: data.stickers.present ? data.stickers.value : this.stickers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmotionRecord(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('emotionId: $emotionId, ')
          ..write('recordDate: $recordDate, ')
          ..write('notes: $notes, ')
          ..write('stickers: $stickers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, studentId, emotionId, recordDate, notes, stickers);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmotionRecord &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.emotionId == this.emotionId &&
          other.recordDate == this.recordDate &&
          other.notes == this.notes &&
          other.stickers == this.stickers);
}

class EmotionRecordsCompanion extends UpdateCompanion<EmotionRecord> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<int> emotionId;
  final Value<DateTime> recordDate;
  final Value<String?> notes;
  final Value<String> stickers;
  const EmotionRecordsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.emotionId = const Value.absent(),
    this.recordDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.stickers = const Value.absent(),
  });
  EmotionRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required int emotionId,
    this.recordDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.stickers = const Value.absent(),
  }) : studentId = Value(studentId),
       emotionId = Value(emotionId);
  static Insertable<EmotionRecord> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? emotionId,
    Expression<DateTime>? recordDate,
    Expression<String>? notes,
    Expression<String>? stickers,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (emotionId != null) 'emotion_id': emotionId,
      if (recordDate != null) 'record_date': recordDate,
      if (notes != null) 'notes': notes,
      if (stickers != null) 'stickers': stickers,
    });
  }

  EmotionRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<int>? emotionId,
    Value<DateTime>? recordDate,
    Value<String?>? notes,
    Value<String>? stickers,
  }) {
    return EmotionRecordsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      emotionId: emotionId ?? this.emotionId,
      recordDate: recordDate ?? this.recordDate,
      notes: notes ?? this.notes,
      stickers: stickers ?? this.stickers,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (emotionId.present) {
      map['emotion_id'] = Variable<int>(emotionId.value);
    }
    if (recordDate.present) {
      map['record_date'] = Variable<DateTime>(recordDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (stickers.present) {
      map['stickers'] = Variable<String>(stickers.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmotionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('emotionId: $emotionId, ')
          ..write('recordDate: $recordDate, ')
          ..write('notes: $notes, ')
          ..write('stickers: $stickers')
          ..write(')'))
        .toString();
  }
}

class $EmotionAnswersTable extends EmotionAnswers
    with TableInfo<$EmotionAnswersTable, EmotionAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmotionAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _emotionRecordIdMeta = const VerificationMeta(
    'emotionRecordId',
  );
  @override
  late final GeneratedColumn<int> emotionRecordId = GeneratedColumn<int>(
    'emotion_record_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES emotion_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerOrderMeta = const VerificationMeta(
    'answerOrder',
  );
  @override
  late final GeneratedColumn<int> answerOrder = GeneratedColumn<int>(
    'answer_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    emotionRecordId,
    question,
    answer,
    answerOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emotion_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmotionAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('emotion_record_id')) {
      context.handle(
        _emotionRecordIdMeta,
        emotionRecordId.isAcceptableOrUnknown(
          data['emotion_record_id']!,
          _emotionRecordIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emotionRecordIdMeta);
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('answer_order')) {
      context.handle(
        _answerOrderMeta,
        answerOrder.isAcceptableOrUnknown(
          data['answer_order']!,
          _answerOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answerOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmotionAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmotionAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      emotionRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emotion_record_id'],
      )!,
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      answerOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer_order'],
      )!,
    );
  }

  @override
  $EmotionAnswersTable createAlias(String alias) {
    return $EmotionAnswersTable(attachedDatabase, alias);
  }
}

class EmotionAnswer extends DataClass implements Insertable<EmotionAnswer> {
  final int id;
  final int emotionRecordId;
  final String question;
  final String answer;
  final int answerOrder;
  const EmotionAnswer({
    required this.id,
    required this.emotionRecordId,
    required this.question,
    required this.answer,
    required this.answerOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['emotion_record_id'] = Variable<int>(emotionRecordId);
    map['question'] = Variable<String>(question);
    map['answer'] = Variable<String>(answer);
    map['answer_order'] = Variable<int>(answerOrder);
    return map;
  }

  EmotionAnswersCompanion toCompanion(bool nullToAbsent) {
    return EmotionAnswersCompanion(
      id: Value(id),
      emotionRecordId: Value(emotionRecordId),
      question: Value(question),
      answer: Value(answer),
      answerOrder: Value(answerOrder),
    );
  }

  factory EmotionAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmotionAnswer(
      id: serializer.fromJson<int>(json['id']),
      emotionRecordId: serializer.fromJson<int>(json['emotionRecordId']),
      question: serializer.fromJson<String>(json['question']),
      answer: serializer.fromJson<String>(json['answer']),
      answerOrder: serializer.fromJson<int>(json['answerOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'emotionRecordId': serializer.toJson<int>(emotionRecordId),
      'question': serializer.toJson<String>(question),
      'answer': serializer.toJson<String>(answer),
      'answerOrder': serializer.toJson<int>(answerOrder),
    };
  }

  EmotionAnswer copyWith({
    int? id,
    int? emotionRecordId,
    String? question,
    String? answer,
    int? answerOrder,
  }) => EmotionAnswer(
    id: id ?? this.id,
    emotionRecordId: emotionRecordId ?? this.emotionRecordId,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    answerOrder: answerOrder ?? this.answerOrder,
  );
  EmotionAnswer copyWithCompanion(EmotionAnswersCompanion data) {
    return EmotionAnswer(
      id: data.id.present ? data.id.value : this.id,
      emotionRecordId: data.emotionRecordId.present
          ? data.emotionRecordId.value
          : this.emotionRecordId,
      question: data.question.present ? data.question.value : this.question,
      answer: data.answer.present ? data.answer.value : this.answer,
      answerOrder: data.answerOrder.present
          ? data.answerOrder.value
          : this.answerOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmotionAnswer(')
          ..write('id: $id, ')
          ..write('emotionRecordId: $emotionRecordId, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('answerOrder: $answerOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, emotionRecordId, question, answer, answerOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmotionAnswer &&
          other.id == this.id &&
          other.emotionRecordId == this.emotionRecordId &&
          other.question == this.question &&
          other.answer == this.answer &&
          other.answerOrder == this.answerOrder);
}

class EmotionAnswersCompanion extends UpdateCompanion<EmotionAnswer> {
  final Value<int> id;
  final Value<int> emotionRecordId;
  final Value<String> question;
  final Value<String> answer;
  final Value<int> answerOrder;
  const EmotionAnswersCompanion({
    this.id = const Value.absent(),
    this.emotionRecordId = const Value.absent(),
    this.question = const Value.absent(),
    this.answer = const Value.absent(),
    this.answerOrder = const Value.absent(),
  });
  EmotionAnswersCompanion.insert({
    this.id = const Value.absent(),
    required int emotionRecordId,
    required String question,
    required String answer,
    required int answerOrder,
  }) : emotionRecordId = Value(emotionRecordId),
       question = Value(question),
       answer = Value(answer),
       answerOrder = Value(answerOrder);
  static Insertable<EmotionAnswer> custom({
    Expression<int>? id,
    Expression<int>? emotionRecordId,
    Expression<String>? question,
    Expression<String>? answer,
    Expression<int>? answerOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (emotionRecordId != null) 'emotion_record_id': emotionRecordId,
      if (question != null) 'question': question,
      if (answer != null) 'answer': answer,
      if (answerOrder != null) 'answer_order': answerOrder,
    });
  }

  EmotionAnswersCompanion copyWith({
    Value<int>? id,
    Value<int>? emotionRecordId,
    Value<String>? question,
    Value<String>? answer,
    Value<int>? answerOrder,
  }) {
    return EmotionAnswersCompanion(
      id: id ?? this.id,
      emotionRecordId: emotionRecordId ?? this.emotionRecordId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      answerOrder: answerOrder ?? this.answerOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (emotionRecordId.present) {
      map['emotion_record_id'] = Variable<int>(emotionRecordId.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (answerOrder.present) {
      map['answer_order'] = Variable<int>(answerOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmotionAnswersCompanion(')
          ..write('id: $id, ')
          ..write('emotionRecordId: $emotionRecordId, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('answerOrder: $answerOrder')
          ..write(')'))
        .toString();
  }
}

class $GamesTable extends Games with TableInfo<$GamesTable, Game> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    imagePath,
    isAvailable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<Game> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Game map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Game(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class Game extends DataClass implements Insertable<Game> {
  final int id;
  final String name;
  final String description;
  final String? imagePath;
  final bool isAvailable;
  const Game({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath,
    required this.isAvailable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['is_available'] = Variable<bool>(isAvailable);
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      isAvailable: Value(isAvailable),
    );
  }

  factory Game.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Game(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'imagePath': serializer.toJson<String?>(imagePath),
      'isAvailable': serializer.toJson<bool>(isAvailable),
    };
  }

  Game copyWith({
    int? id,
    String? name,
    String? description,
    Value<String?> imagePath = const Value.absent(),
    bool? isAvailable,
  }) => Game(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    isAvailable: isAvailable ?? this.isAvailable,
  );
  Game copyWithCompanion(GamesCompanion data) {
    return Game(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Game(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, imagePath, isAvailable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Game &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.isAvailable == this.isAvailable);
}

class GamesCompanion extends UpdateCompanion<Game> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> imagePath;
  final Value<bool> isAvailable;
  const GamesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isAvailable = const Value.absent(),
  });
  GamesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isAvailable = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Game> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<bool>? isAvailable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (isAvailable != null) 'is_available': isAvailable,
    });
  }

  GamesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? imagePath,
    Value<bool>? isAvailable,
  }) {
    return GamesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }
}

class $GameResultsTable extends GameResults
    with TableInfo<$GameResultsTable, GameResult> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (id)',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultDataMeta = const VerificationMeta(
    'resultData',
  );
  @override
  late final GeneratedColumn<String> resultData = GeneratedColumn<String>(
    'result_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starsEarnedMeta = const VerificationMeta(
    'starsEarned',
  );
  @override
  late final GeneratedColumn<int> starsEarned = GeneratedColumn<int>(
    'stars_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _experienceEarnedMeta = const VerificationMeta(
    'experienceEarned',
  );
  @override
  late final GeneratedColumn<int> experienceEarned = GeneratedColumn<int>(
    'experience_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    gameId,
    score,
    resultData,
    starsEarned,
    experienceEarned,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameResult> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('result_data')) {
      context.handle(
        _resultDataMeta,
        resultData.isAcceptableOrUnknown(data['result_data']!, _resultDataMeta),
      );
    }
    if (data.containsKey('stars_earned')) {
      context.handle(
        _starsEarnedMeta,
        starsEarned.isAcceptableOrUnknown(
          data['stars_earned']!,
          _starsEarnedMeta,
        ),
      );
    }
    if (data.containsKey('experience_earned')) {
      context.handle(
        _experienceEarnedMeta,
        experienceEarned.isAcceptableOrUnknown(
          data['experience_earned']!,
          _experienceEarnedMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameResult map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameResult(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      ),
      resultData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_data'],
      ),
      starsEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars_earned'],
      )!,
      experienceEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}experience_earned'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $GameResultsTable createAlias(String alias) {
    return $GameResultsTable(attachedDatabase, alias);
  }
}

class GameResult extends DataClass implements Insertable<GameResult> {
  final int id;
  final int studentId;
  final int gameId;
  final int? score;
  final String? resultData;
  final int starsEarned;
  final int experienceEarned;
  final DateTime completedAt;
  const GameResult({
    required this.id,
    required this.studentId,
    required this.gameId,
    this.score,
    this.resultData,
    required this.starsEarned,
    required this.experienceEarned,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['game_id'] = Variable<int>(gameId);
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<int>(score);
    }
    if (!nullToAbsent || resultData != null) {
      map['result_data'] = Variable<String>(resultData);
    }
    map['stars_earned'] = Variable<int>(starsEarned);
    map['experience_earned'] = Variable<int>(experienceEarned);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  GameResultsCompanion toCompanion(bool nullToAbsent) {
    return GameResultsCompanion(
      id: Value(id),
      studentId: Value(studentId),
      gameId: Value(gameId),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      resultData: resultData == null && nullToAbsent
          ? const Value.absent()
          : Value(resultData),
      starsEarned: Value(starsEarned),
      experienceEarned: Value(experienceEarned),
      completedAt: Value(completedAt),
    );
  }

  factory GameResult.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameResult(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      gameId: serializer.fromJson<int>(json['gameId']),
      score: serializer.fromJson<int?>(json['score']),
      resultData: serializer.fromJson<String?>(json['resultData']),
      starsEarned: serializer.fromJson<int>(json['starsEarned']),
      experienceEarned: serializer.fromJson<int>(json['experienceEarned']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'gameId': serializer.toJson<int>(gameId),
      'score': serializer.toJson<int?>(score),
      'resultData': serializer.toJson<String?>(resultData),
      'starsEarned': serializer.toJson<int>(starsEarned),
      'experienceEarned': serializer.toJson<int>(experienceEarned),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  GameResult copyWith({
    int? id,
    int? studentId,
    int? gameId,
    Value<int?> score = const Value.absent(),
    Value<String?> resultData = const Value.absent(),
    int? starsEarned,
    int? experienceEarned,
    DateTime? completedAt,
  }) => GameResult(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    gameId: gameId ?? this.gameId,
    score: score.present ? score.value : this.score,
    resultData: resultData.present ? resultData.value : this.resultData,
    starsEarned: starsEarned ?? this.starsEarned,
    experienceEarned: experienceEarned ?? this.experienceEarned,
    completedAt: completedAt ?? this.completedAt,
  );
  GameResult copyWithCompanion(GameResultsCompanion data) {
    return GameResult(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      score: data.score.present ? data.score.value : this.score,
      resultData: data.resultData.present
          ? data.resultData.value
          : this.resultData,
      starsEarned: data.starsEarned.present
          ? data.starsEarned.value
          : this.starsEarned,
      experienceEarned: data.experienceEarned.present
          ? data.experienceEarned.value
          : this.experienceEarned,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameResult(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('gameId: $gameId, ')
          ..write('score: $score, ')
          ..write('resultData: $resultData, ')
          ..write('starsEarned: $starsEarned, ')
          ..write('experienceEarned: $experienceEarned, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    gameId,
    score,
    resultData,
    starsEarned,
    experienceEarned,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameResult &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.gameId == this.gameId &&
          other.score == this.score &&
          other.resultData == this.resultData &&
          other.starsEarned == this.starsEarned &&
          other.experienceEarned == this.experienceEarned &&
          other.completedAt == this.completedAt);
}

class GameResultsCompanion extends UpdateCompanion<GameResult> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<int> gameId;
  final Value<int?> score;
  final Value<String?> resultData;
  final Value<int> starsEarned;
  final Value<int> experienceEarned;
  final Value<DateTime> completedAt;
  const GameResultsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.gameId = const Value.absent(),
    this.score = const Value.absent(),
    this.resultData = const Value.absent(),
    this.starsEarned = const Value.absent(),
    this.experienceEarned = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  GameResultsCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required int gameId,
    this.score = const Value.absent(),
    this.resultData = const Value.absent(),
    this.starsEarned = const Value.absent(),
    this.experienceEarned = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       gameId = Value(gameId);
  static Insertable<GameResult> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? gameId,
    Expression<int>? score,
    Expression<String>? resultData,
    Expression<int>? starsEarned,
    Expression<int>? experienceEarned,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (gameId != null) 'game_id': gameId,
      if (score != null) 'score': score,
      if (resultData != null) 'result_data': resultData,
      if (starsEarned != null) 'stars_earned': starsEarned,
      if (experienceEarned != null) 'experience_earned': experienceEarned,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  GameResultsCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<int>? gameId,
    Value<int?>? score,
    Value<String?>? resultData,
    Value<int>? starsEarned,
    Value<int>? experienceEarned,
    Value<DateTime>? completedAt,
  }) {
    return GameResultsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      gameId: gameId ?? this.gameId,
      score: score ?? this.score,
      resultData: resultData ?? this.resultData,
      starsEarned: starsEarned ?? this.starsEarned,
      experienceEarned: experienceEarned ?? this.experienceEarned,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (resultData.present) {
      map['result_data'] = Variable<String>(resultData.value);
    }
    if (starsEarned.present) {
      map['stars_earned'] = Variable<int>(starsEarned.value);
    }
    if (experienceEarned.present) {
      map['experience_earned'] = Variable<int>(experienceEarned.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameResultsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('gameId: $gameId, ')
          ..write('score: $score, ')
          ..write('resultData: $resultData, ')
          ..write('starsEarned: $starsEarned, ')
          ..write('experienceEarned: $experienceEarned, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $AccessoriesTable extends Accessories
    with TableInfo<$AccessoriesTable, Accessory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccessoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    imagePath,
    category,
    price,
    isAvailable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accessories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Accessory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Accessory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Accessory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
    );
  }

  @override
  $AccessoriesTable createAlias(String alias) {
    return $AccessoriesTable(attachedDatabase, alias);
  }
}

class Accessory extends DataClass implements Insertable<Accessory> {
  final int id;
  final String name;
  final String description;
  final String? imagePath;
  final String category;
  final int price;
  final bool isAvailable;
  const Accessory({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath,
    required this.category,
    required this.price,
    required this.isAvailable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['category'] = Variable<String>(category);
    map['price'] = Variable<int>(price);
    map['is_available'] = Variable<bool>(isAvailable);
    return map;
  }

  AccessoriesCompanion toCompanion(bool nullToAbsent) {
    return AccessoriesCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      category: Value(category),
      price: Value(price),
      isAvailable: Value(isAvailable),
    );
  }

  factory Accessory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Accessory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      category: serializer.fromJson<String>(json['category']),
      price: serializer.fromJson<int>(json['price']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'imagePath': serializer.toJson<String?>(imagePath),
      'category': serializer.toJson<String>(category),
      'price': serializer.toJson<int>(price),
      'isAvailable': serializer.toJson<bool>(isAvailable),
    };
  }

  Accessory copyWith({
    int? id,
    String? name,
    String? description,
    Value<String?> imagePath = const Value.absent(),
    String? category,
    int? price,
    bool? isAvailable,
  }) => Accessory(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    category: category ?? this.category,
    price: price ?? this.price,
    isAvailable: isAvailable ?? this.isAvailable,
  );
  Accessory copyWithCompanion(AccessoriesCompanion data) {
    return Accessory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      category: data.category.present ? data.category.value : this.category,
      price: data.price.present ? data.price.value : this.price,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Accessory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('category: $category, ')
          ..write('price: $price, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    imagePath,
    category,
    price,
    isAvailable,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Accessory &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.category == this.category &&
          other.price == this.price &&
          other.isAvailable == this.isAvailable);
}

class AccessoriesCompanion extends UpdateCompanion<Accessory> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> imagePath;
  final Value<String> category;
  final Value<int> price;
  final Value<bool> isAvailable;
  const AccessoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.category = const Value.absent(),
    this.price = const Value.absent(),
    this.isAvailable = const Value.absent(),
  });
  AccessoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    required String category,
    this.price = const Value.absent(),
    this.isAvailable = const Value.absent(),
  }) : name = Value(name),
       category = Value(category);
  static Insertable<Accessory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<String>? category,
    Expression<int>? price,
    Expression<bool>? isAvailable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (category != null) 'category': category,
      if (price != null) 'price': price,
      if (isAvailable != null) 'is_available': isAvailable,
    });
  }

  AccessoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? imagePath,
    Value<String>? category,
    Value<int>? price,
    Value<bool>? isAvailable,
  }) {
    return AccessoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccessoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('category: $category, ')
          ..write('price: $price, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }
}

class $StudentAccessoriesTable extends StudentAccessories
    with TableInfo<$StudentAccessoriesTable, StudentAccessory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentAccessoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _accessoryIdMeta = const VerificationMeta(
    'accessoryId',
  );
  @override
  late final GeneratedColumn<int> accessoryId = GeneratedColumn<int>(
    'accessory_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accessories (id)',
    ),
  );
  static const VerificationMeta _isEquippedMeta = const VerificationMeta(
    'isEquipped',
  );
  @override
  late final GeneratedColumn<bool> isEquipped = GeneratedColumn<bool>(
    'is_equipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_equipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    accessoryId,
    isEquipped,
    purchasedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_accessories';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentAccessory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('accessory_id')) {
      context.handle(
        _accessoryIdMeta,
        accessoryId.isAcceptableOrUnknown(
          data['accessory_id']!,
          _accessoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accessoryIdMeta);
    }
    if (data.containsKey('is_equipped')) {
      context.handle(
        _isEquippedMeta,
        isEquipped.isAcceptableOrUnknown(data['is_equipped']!, _isEquippedMeta),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {studentId, accessoryId},
  ];
  @override
  StudentAccessory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentAccessory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      accessoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accessory_id'],
      )!,
      isEquipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_equipped'],
      )!,
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      )!,
    );
  }

  @override
  $StudentAccessoriesTable createAlias(String alias) {
    return $StudentAccessoriesTable(attachedDatabase, alias);
  }
}

class StudentAccessory extends DataClass
    implements Insertable<StudentAccessory> {
  final int id;
  final int studentId;
  final int accessoryId;
  final bool isEquipped;
  final DateTime purchasedAt;
  const StudentAccessory({
    required this.id,
    required this.studentId,
    required this.accessoryId,
    required this.isEquipped,
    required this.purchasedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['accessory_id'] = Variable<int>(accessoryId);
    map['is_equipped'] = Variable<bool>(isEquipped);
    map['purchased_at'] = Variable<DateTime>(purchasedAt);
    return map;
  }

  StudentAccessoriesCompanion toCompanion(bool nullToAbsent) {
    return StudentAccessoriesCompanion(
      id: Value(id),
      studentId: Value(studentId),
      accessoryId: Value(accessoryId),
      isEquipped: Value(isEquipped),
      purchasedAt: Value(purchasedAt),
    );
  }

  factory StudentAccessory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentAccessory(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      accessoryId: serializer.fromJson<int>(json['accessoryId']),
      isEquipped: serializer.fromJson<bool>(json['isEquipped']),
      purchasedAt: serializer.fromJson<DateTime>(json['purchasedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'accessoryId': serializer.toJson<int>(accessoryId),
      'isEquipped': serializer.toJson<bool>(isEquipped),
      'purchasedAt': serializer.toJson<DateTime>(purchasedAt),
    };
  }

  StudentAccessory copyWith({
    int? id,
    int? studentId,
    int? accessoryId,
    bool? isEquipped,
    DateTime? purchasedAt,
  }) => StudentAccessory(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    accessoryId: accessoryId ?? this.accessoryId,
    isEquipped: isEquipped ?? this.isEquipped,
    purchasedAt: purchasedAt ?? this.purchasedAt,
  );
  StudentAccessory copyWithCompanion(StudentAccessoriesCompanion data) {
    return StudentAccessory(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      accessoryId: data.accessoryId.present
          ? data.accessoryId.value
          : this.accessoryId,
      isEquipped: data.isEquipped.present
          ? data.isEquipped.value
          : this.isEquipped,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentAccessory(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('accessoryId: $accessoryId, ')
          ..write('isEquipped: $isEquipped, ')
          ..write('purchasedAt: $purchasedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, studentId, accessoryId, isEquipped, purchasedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentAccessory &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.accessoryId == this.accessoryId &&
          other.isEquipped == this.isEquipped &&
          other.purchasedAt == this.purchasedAt);
}

class StudentAccessoriesCompanion extends UpdateCompanion<StudentAccessory> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<int> accessoryId;
  final Value<bool> isEquipped;
  final Value<DateTime> purchasedAt;
  const StudentAccessoriesCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.accessoryId = const Value.absent(),
    this.isEquipped = const Value.absent(),
    this.purchasedAt = const Value.absent(),
  });
  StudentAccessoriesCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required int accessoryId,
    this.isEquipped = const Value.absent(),
    this.purchasedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       accessoryId = Value(accessoryId);
  static Insertable<StudentAccessory> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? accessoryId,
    Expression<bool>? isEquipped,
    Expression<DateTime>? purchasedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (accessoryId != null) 'accessory_id': accessoryId,
      if (isEquipped != null) 'is_equipped': isEquipped,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
    });
  }

  StudentAccessoriesCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<int>? accessoryId,
    Value<bool>? isEquipped,
    Value<DateTime>? purchasedAt,
  }) {
    return StudentAccessoriesCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      accessoryId: accessoryId ?? this.accessoryId,
      isEquipped: isEquipped ?? this.isEquipped,
      purchasedAt: purchasedAt ?? this.purchasedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (accessoryId.present) {
      map['accessory_id'] = Variable<int>(accessoryId.value);
    }
    if (isEquipped.present) {
      map['is_equipped'] = Variable<bool>(isEquipped.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentAccessoriesCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('accessoryId: $accessoryId, ')
          ..write('isEquipped: $isEquipped, ')
          ..write('purchasedAt: $purchasedAt')
          ..write(')'))
        .toString();
  }
}

class $BackgroundsTable extends Backgrounds
    with TableInfo<$BackgroundsTable, Background> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BackgroundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    imagePath,
    price,
    isAvailable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backgrounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Background> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Background map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Background(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
    );
  }

  @override
  $BackgroundsTable createAlias(String alias) {
    return $BackgroundsTable(attachedDatabase, alias);
  }
}

class Background extends DataClass implements Insertable<Background> {
  final int id;
  final String name;
  final String description;
  final String? imagePath;
  final int price;
  final bool isAvailable;
  const Background({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath,
    required this.price,
    required this.isAvailable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['price'] = Variable<int>(price);
    map['is_available'] = Variable<bool>(isAvailable);
    return map;
  }

  BackgroundsCompanion toCompanion(bool nullToAbsent) {
    return BackgroundsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      price: Value(price),
      isAvailable: Value(isAvailable),
    );
  }

  factory Background.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Background(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      price: serializer.fromJson<int>(json['price']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'imagePath': serializer.toJson<String?>(imagePath),
      'price': serializer.toJson<int>(price),
      'isAvailable': serializer.toJson<bool>(isAvailable),
    };
  }

  Background copyWith({
    int? id,
    String? name,
    String? description,
    Value<String?> imagePath = const Value.absent(),
    int? price,
    bool? isAvailable,
  }) => Background(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    price: price ?? this.price,
    isAvailable: isAvailable ?? this.isAvailable,
  );
  Background copyWithCompanion(BackgroundsCompanion data) {
    return Background(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      price: data.price.present ? data.price.value : this.price,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Background(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('price: $price, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, imagePath, price, isAvailable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Background &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.price == this.price &&
          other.isAvailable == this.isAvailable);
}

class BackgroundsCompanion extends UpdateCompanion<Background> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> imagePath;
  final Value<int> price;
  final Value<bool> isAvailable;
  const BackgroundsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.price = const Value.absent(),
    this.isAvailable = const Value.absent(),
  });
  BackgroundsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.price = const Value.absent(),
    this.isAvailable = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Background> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<int>? price,
    Expression<bool>? isAvailable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (price != null) 'price': price,
      if (isAvailable != null) 'is_available': isAvailable,
    });
  }

  BackgroundsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? imagePath,
    Value<int>? price,
    Value<bool>? isAvailable,
  }) {
    return BackgroundsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackgroundsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('price: $price, ')
          ..write('isAvailable: $isAvailable')
          ..write(')'))
        .toString();
  }
}

class $StudentBackgroundsTable extends StudentBackgrounds
    with TableInfo<$StudentBackgroundsTable, StudentBackground> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentBackgroundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _backgroundIdMeta = const VerificationMeta(
    'backgroundId',
  );
  @override
  late final GeneratedColumn<int> backgroundId = GeneratedColumn<int>(
    'background_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES backgrounds (id)',
    ),
  );
  static const VerificationMeta _isSelectedMeta = const VerificationMeta(
    'isSelected',
  );
  @override
  late final GeneratedColumn<bool> isSelected = GeneratedColumn<bool>(
    'is_selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_selected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    backgroundId,
    isSelected,
    purchasedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_backgrounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentBackground> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('background_id')) {
      context.handle(
        _backgroundIdMeta,
        backgroundId.isAcceptableOrUnknown(
          data['background_id']!,
          _backgroundIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_backgroundIdMeta);
    }
    if (data.containsKey('is_selected')) {
      context.handle(
        _isSelectedMeta,
        isSelected.isAcceptableOrUnknown(data['is_selected']!, _isSelectedMeta),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {studentId, backgroundId},
  ];
  @override
  StudentBackground map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentBackground(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      backgroundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}background_id'],
      )!,
      isSelected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_selected'],
      )!,
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      )!,
    );
  }

  @override
  $StudentBackgroundsTable createAlias(String alias) {
    return $StudentBackgroundsTable(attachedDatabase, alias);
  }
}

class StudentBackground extends DataClass
    implements Insertable<StudentBackground> {
  final int id;
  final int studentId;
  final int backgroundId;
  final bool isSelected;
  final DateTime purchasedAt;
  const StudentBackground({
    required this.id,
    required this.studentId,
    required this.backgroundId,
    required this.isSelected,
    required this.purchasedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['background_id'] = Variable<int>(backgroundId);
    map['is_selected'] = Variable<bool>(isSelected);
    map['purchased_at'] = Variable<DateTime>(purchasedAt);
    return map;
  }

  StudentBackgroundsCompanion toCompanion(bool nullToAbsent) {
    return StudentBackgroundsCompanion(
      id: Value(id),
      studentId: Value(studentId),
      backgroundId: Value(backgroundId),
      isSelected: Value(isSelected),
      purchasedAt: Value(purchasedAt),
    );
  }

  factory StudentBackground.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentBackground(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      backgroundId: serializer.fromJson<int>(json['backgroundId']),
      isSelected: serializer.fromJson<bool>(json['isSelected']),
      purchasedAt: serializer.fromJson<DateTime>(json['purchasedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'backgroundId': serializer.toJson<int>(backgroundId),
      'isSelected': serializer.toJson<bool>(isSelected),
      'purchasedAt': serializer.toJson<DateTime>(purchasedAt),
    };
  }

  StudentBackground copyWith({
    int? id,
    int? studentId,
    int? backgroundId,
    bool? isSelected,
    DateTime? purchasedAt,
  }) => StudentBackground(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    backgroundId: backgroundId ?? this.backgroundId,
    isSelected: isSelected ?? this.isSelected,
    purchasedAt: purchasedAt ?? this.purchasedAt,
  );
  StudentBackground copyWithCompanion(StudentBackgroundsCompanion data) {
    return StudentBackground(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      backgroundId: data.backgroundId.present
          ? data.backgroundId.value
          : this.backgroundId,
      isSelected: data.isSelected.present
          ? data.isSelected.value
          : this.isSelected,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentBackground(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('backgroundId: $backgroundId, ')
          ..write('isSelected: $isSelected, ')
          ..write('purchasedAt: $purchasedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, studentId, backgroundId, isSelected, purchasedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentBackground &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.backgroundId == this.backgroundId &&
          other.isSelected == this.isSelected &&
          other.purchasedAt == this.purchasedAt);
}

class StudentBackgroundsCompanion extends UpdateCompanion<StudentBackground> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<int> backgroundId;
  final Value<bool> isSelected;
  final Value<DateTime> purchasedAt;
  const StudentBackgroundsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.backgroundId = const Value.absent(),
    this.isSelected = const Value.absent(),
    this.purchasedAt = const Value.absent(),
  });
  StudentBackgroundsCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required int backgroundId,
    this.isSelected = const Value.absent(),
    this.purchasedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       backgroundId = Value(backgroundId);
  static Insertable<StudentBackground> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? backgroundId,
    Expression<bool>? isSelected,
    Expression<DateTime>? purchasedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (backgroundId != null) 'background_id': backgroundId,
      if (isSelected != null) 'is_selected': isSelected,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
    });
  }

  StudentBackgroundsCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<int>? backgroundId,
    Value<bool>? isSelected,
    Value<DateTime>? purchasedAt,
  }) {
    return StudentBackgroundsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      backgroundId: backgroundId ?? this.backgroundId,
      isSelected: isSelected ?? this.isSelected,
      purchasedAt: purchasedAt ?? this.purchasedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (backgroundId.present) {
      map['background_id'] = Variable<int>(backgroundId.value);
    }
    if (isSelected.present) {
      map['is_selected'] = Variable<bool>(isSelected.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentBackgroundsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('backgroundId: $backgroundId, ')
          ..write('isSelected: $isSelected, ')
          ..write('purchasedAt: $purchasedAt')
          ..write(')'))
        .toString();
  }
}

class $StudentSettingsTable extends StudentSettings
    with TableInfo<$StudentSettingsTable, StudentSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _soundEnabledMeta = const VerificationMeta(
    'soundEnabled',
  );
  @override
  late final GeneratedColumn<bool> soundEnabled = GeneratedColumn<bool>(
    'sound_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sound_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _musicEnabledMeta = const VerificationMeta(
    'musicEnabled',
  );
  @override
  late final GeneratedColumn<bool> musicEnabled = GeneratedColumn<bool>(
    'music_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("music_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _textSizeMeta = const VerificationMeta(
    'textSize',
  );
  @override
  late final GeneratedColumn<int> textSize = GeneratedColumn<int>(
    'text_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _animationsEnabledMeta = const VerificationMeta(
    'animationsEnabled',
  );
  @override
  late final GeneratedColumn<bool> animationsEnabled = GeneratedColumn<bool>(
    'animations_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("animations_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _highContrastMeta = const VerificationMeta(
    'highContrast',
  );
  @override
  late final GeneratedColumn<bool> highContrast = GeneratedColumn<bool>(
    'high_contrast',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("high_contrast" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    soundEnabled,
    musicEnabled,
    textSize,
    animationsEnabled,
    highContrast,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('sound_enabled')) {
      context.handle(
        _soundEnabledMeta,
        soundEnabled.isAcceptableOrUnknown(
          data['sound_enabled']!,
          _soundEnabledMeta,
        ),
      );
    }
    if (data.containsKey('music_enabled')) {
      context.handle(
        _musicEnabledMeta,
        musicEnabled.isAcceptableOrUnknown(
          data['music_enabled']!,
          _musicEnabledMeta,
        ),
      );
    }
    if (data.containsKey('text_size')) {
      context.handle(
        _textSizeMeta,
        textSize.isAcceptableOrUnknown(data['text_size']!, _textSizeMeta),
      );
    }
    if (data.containsKey('animations_enabled')) {
      context.handle(
        _animationsEnabledMeta,
        animationsEnabled.isAcceptableOrUnknown(
          data['animations_enabled']!,
          _animationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('high_contrast')) {
      context.handle(
        _highContrastMeta,
        highContrast.isAcceptableOrUnknown(
          data['high_contrast']!,
          _highContrastMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudentSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      soundEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_enabled'],
      )!,
      musicEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}music_enabled'],
      )!,
      textSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}text_size'],
      )!,
      animationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}animations_enabled'],
      )!,
      highContrast: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}high_contrast'],
      )!,
    );
  }

  @override
  $StudentSettingsTable createAlias(String alias) {
    return $StudentSettingsTable(attachedDatabase, alias);
  }
}

class StudentSetting extends DataClass implements Insertable<StudentSetting> {
  final int id;
  final int studentId;
  final bool soundEnabled;
  final bool musicEnabled;
  final int textSize;
  final bool animationsEnabled;
  final bool highContrast;
  const StudentSetting({
    required this.id,
    required this.studentId,
    required this.soundEnabled,
    required this.musicEnabled,
    required this.textSize,
    required this.animationsEnabled,
    required this.highContrast,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['sound_enabled'] = Variable<bool>(soundEnabled);
    map['music_enabled'] = Variable<bool>(musicEnabled);
    map['text_size'] = Variable<int>(textSize);
    map['animations_enabled'] = Variable<bool>(animationsEnabled);
    map['high_contrast'] = Variable<bool>(highContrast);
    return map;
  }

  StudentSettingsCompanion toCompanion(bool nullToAbsent) {
    return StudentSettingsCompanion(
      id: Value(id),
      studentId: Value(studentId),
      soundEnabled: Value(soundEnabled),
      musicEnabled: Value(musicEnabled),
      textSize: Value(textSize),
      animationsEnabled: Value(animationsEnabled),
      highContrast: Value(highContrast),
    );
  }

  factory StudentSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentSetting(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      soundEnabled: serializer.fromJson<bool>(json['soundEnabled']),
      musicEnabled: serializer.fromJson<bool>(json['musicEnabled']),
      textSize: serializer.fromJson<int>(json['textSize']),
      animationsEnabled: serializer.fromJson<bool>(json['animationsEnabled']),
      highContrast: serializer.fromJson<bool>(json['highContrast']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'soundEnabled': serializer.toJson<bool>(soundEnabled),
      'musicEnabled': serializer.toJson<bool>(musicEnabled),
      'textSize': serializer.toJson<int>(textSize),
      'animationsEnabled': serializer.toJson<bool>(animationsEnabled),
      'highContrast': serializer.toJson<bool>(highContrast),
    };
  }

  StudentSetting copyWith({
    int? id,
    int? studentId,
    bool? soundEnabled,
    bool? musicEnabled,
    int? textSize,
    bool? animationsEnabled,
    bool? highContrast,
  }) => StudentSetting(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    musicEnabled: musicEnabled ?? this.musicEnabled,
    textSize: textSize ?? this.textSize,
    animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    highContrast: highContrast ?? this.highContrast,
  );
  StudentSetting copyWithCompanion(StudentSettingsCompanion data) {
    return StudentSetting(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      soundEnabled: data.soundEnabled.present
          ? data.soundEnabled.value
          : this.soundEnabled,
      musicEnabled: data.musicEnabled.present
          ? data.musicEnabled.value
          : this.musicEnabled,
      textSize: data.textSize.present ? data.textSize.value : this.textSize,
      animationsEnabled: data.animationsEnabled.present
          ? data.animationsEnabled.value
          : this.animationsEnabled,
      highContrast: data.highContrast.present
          ? data.highContrast.value
          : this.highContrast,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentSetting(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('soundEnabled: $soundEnabled, ')
          ..write('musicEnabled: $musicEnabled, ')
          ..write('textSize: $textSize, ')
          ..write('animationsEnabled: $animationsEnabled, ')
          ..write('highContrast: $highContrast')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    soundEnabled,
    musicEnabled,
    textSize,
    animationsEnabled,
    highContrast,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentSetting &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.soundEnabled == this.soundEnabled &&
          other.musicEnabled == this.musicEnabled &&
          other.textSize == this.textSize &&
          other.animationsEnabled == this.animationsEnabled &&
          other.highContrast == this.highContrast);
}

class StudentSettingsCompanion extends UpdateCompanion<StudentSetting> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<bool> soundEnabled;
  final Value<bool> musicEnabled;
  final Value<int> textSize;
  final Value<bool> animationsEnabled;
  final Value<bool> highContrast;
  const StudentSettingsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.soundEnabled = const Value.absent(),
    this.musicEnabled = const Value.absent(),
    this.textSize = const Value.absent(),
    this.animationsEnabled = const Value.absent(),
    this.highContrast = const Value.absent(),
  });
  StudentSettingsCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    this.soundEnabled = const Value.absent(),
    this.musicEnabled = const Value.absent(),
    this.textSize = const Value.absent(),
    this.animationsEnabled = const Value.absent(),
    this.highContrast = const Value.absent(),
  }) : studentId = Value(studentId);
  static Insertable<StudentSetting> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<bool>? soundEnabled,
    Expression<bool>? musicEnabled,
    Expression<int>? textSize,
    Expression<bool>? animationsEnabled,
    Expression<bool>? highContrast,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (soundEnabled != null) 'sound_enabled': soundEnabled,
      if (musicEnabled != null) 'music_enabled': musicEnabled,
      if (textSize != null) 'text_size': textSize,
      if (animationsEnabled != null) 'animations_enabled': animationsEnabled,
      if (highContrast != null) 'high_contrast': highContrast,
    });
  }

  StudentSettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<bool>? soundEnabled,
    Value<bool>? musicEnabled,
    Value<int>? textSize,
    Value<bool>? animationsEnabled,
    Value<bool>? highContrast,
  }) {
    return StudentSettingsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      textSize: textSize ?? this.textSize,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (soundEnabled.present) {
      map['sound_enabled'] = Variable<bool>(soundEnabled.value);
    }
    if (musicEnabled.present) {
      map['music_enabled'] = Variable<bool>(musicEnabled.value);
    }
    if (textSize.present) {
      map['text_size'] = Variable<int>(textSize.value);
    }
    if (animationsEnabled.present) {
      map['animations_enabled'] = Variable<bool>(animationsEnabled.value);
    }
    if (highContrast.present) {
      map['high_contrast'] = Variable<bool>(highContrast.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentSettingsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('soundEnabled: $soundEnabled, ')
          ..write('musicEnabled: $musicEnabled, ')
          ..write('textSize: $textSize, ')
          ..write('animationsEnabled: $animationsEnabled, ')
          ..write('highContrast: $highContrast')
          ..write(')'))
        .toString();
  }
}

class $StudentProgressTable extends StudentProgress
    with TableInfo<$StudentProgressTable, StudentProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12),
  );
  static const VerificationMeta _totalExperienceMeta = const VerificationMeta(
    'totalExperience',
  );
  @override
  late final GeneratedColumn<int> totalExperience = GeneratedColumn<int>(
    'total_experience',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lifetimeStarsMeta = const VerificationMeta(
    'lifetimeStars',
  );
  @override
  late final GeneratedColumn<int> lifetimeStars = GeneratedColumn<int>(
    'lifetime_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12),
  );
  static const VerificationMeta _wellbeingMeta = const VerificationMeta(
    'wellbeing',
  );
  @override
  late final GeneratedColumn<int> wellbeing = GeneratedColumn<int>(
    'wellbeing',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(35),
  );
  static const VerificationMeta _currentEmotionIndexMeta =
      const VerificationMeta('currentEmotionIndex');
  @override
  late final GeneratedColumn<int> currentEmotionIndex = GeneratedColumn<int>(
    'current_emotion_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mascotMoodMeta = const VerificationMeta(
    'mascotMood',
  );
  @override
  late final GeneratedColumn<String> mascotMood = GeneratedColumn<String>(
    'mascot_mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _rouletteDateMeta = const VerificationMeta(
    'rouletteDate',
  );
  @override
  late final GeneratedColumn<String> rouletteDate = GeneratedColumn<String>(
    'roulette_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedGameIdsMeta = const VerificationMeta(
    'completedGameIds',
  );
  @override
  late final GeneratedColumn<String> completedGameIds = GeneratedColumn<String>(
    'completed_game_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _unlockedEmotionIndicesMeta =
      const VerificationMeta('unlockedEmotionIndices');
  @override
  late final GeneratedColumn<String> unlockedEmotionIndices =
      GeneratedColumn<String>(
        'unlocked_emotion_indices',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    stars,
    totalExperience,
    updatedAt,
    lifetimeStars,
    wellbeing,
    currentEmotionIndex,
    mascotMood,
    rouletteDate,
    completedGameIds,
    unlockedEmotionIndices,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    }
    if (data.containsKey('total_experience')) {
      context.handle(
        _totalExperienceMeta,
        totalExperience.isAcceptableOrUnknown(
          data['total_experience']!,
          _totalExperienceMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('lifetime_stars')) {
      context.handle(
        _lifetimeStarsMeta,
        lifetimeStars.isAcceptableOrUnknown(
          data['lifetime_stars']!,
          _lifetimeStarsMeta,
        ),
      );
    }
    if (data.containsKey('wellbeing')) {
      context.handle(
        _wellbeingMeta,
        wellbeing.isAcceptableOrUnknown(data['wellbeing']!, _wellbeingMeta),
      );
    }
    if (data.containsKey('current_emotion_index')) {
      context.handle(
        _currentEmotionIndexMeta,
        currentEmotionIndex.isAcceptableOrUnknown(
          data['current_emotion_index']!,
          _currentEmotionIndexMeta,
        ),
      );
    }
    if (data.containsKey('mascot_mood')) {
      context.handle(
        _mascotMoodMeta,
        mascotMood.isAcceptableOrUnknown(data['mascot_mood']!, _mascotMoodMeta),
      );
    }
    if (data.containsKey('roulette_date')) {
      context.handle(
        _rouletteDateMeta,
        rouletteDate.isAcceptableOrUnknown(
          data['roulette_date']!,
          _rouletteDateMeta,
        ),
      );
    }
    if (data.containsKey('completed_game_ids')) {
      context.handle(
        _completedGameIdsMeta,
        completedGameIds.isAcceptableOrUnknown(
          data['completed_game_ids']!,
          _completedGameIdsMeta,
        ),
      );
    }
    if (data.containsKey('unlocked_emotion_indices')) {
      context.handle(
        _unlockedEmotionIndicesMeta,
        unlockedEmotionIndices.isAcceptableOrUnknown(
          data['unlocked_emotion_indices']!,
          _unlockedEmotionIndicesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudentProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentProgressData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
      totalExperience: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_experience'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lifetimeStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lifetime_stars'],
      )!,
      wellbeing: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wellbeing'],
      )!,
      currentEmotionIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_emotion_index'],
      ),
      mascotMood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mascot_mood'],
      )!,
      rouletteDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roulette_date'],
      ),
      completedGameIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_game_ids'],
      )!,
      unlockedEmotionIndices: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unlocked_emotion_indices'],
      )!,
    );
  }

  @override
  $StudentProgressTable createAlias(String alias) {
    return $StudentProgressTable(attachedDatabase, alias);
  }
}

class StudentProgressData extends DataClass
    implements Insertable<StudentProgressData> {
  final int id;
  final int studentId;
  final int stars;
  final int totalExperience;
  final DateTime updatedAt;
  final int lifetimeStars;
  final int wellbeing;
  final int? currentEmotionIndex;
  final String mascotMood;
  final String? rouletteDate;
  final String completedGameIds;
  final String unlockedEmotionIndices;
  const StudentProgressData({
    required this.id,
    required this.studentId,
    required this.stars,
    required this.totalExperience,
    required this.updatedAt,
    required this.lifetimeStars,
    required this.wellbeing,
    this.currentEmotionIndex,
    required this.mascotMood,
    this.rouletteDate,
    required this.completedGameIds,
    required this.unlockedEmotionIndices,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['stars'] = Variable<int>(stars);
    map['total_experience'] = Variable<int>(totalExperience);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['lifetime_stars'] = Variable<int>(lifetimeStars);
    map['wellbeing'] = Variable<int>(wellbeing);
    if (!nullToAbsent || currentEmotionIndex != null) {
      map['current_emotion_index'] = Variable<int>(currentEmotionIndex);
    }
    map['mascot_mood'] = Variable<String>(mascotMood);
    if (!nullToAbsent || rouletteDate != null) {
      map['roulette_date'] = Variable<String>(rouletteDate);
    }
    map['completed_game_ids'] = Variable<String>(completedGameIds);
    map['unlocked_emotion_indices'] = Variable<String>(unlockedEmotionIndices);
    return map;
  }

  StudentProgressCompanion toCompanion(bool nullToAbsent) {
    return StudentProgressCompanion(
      id: Value(id),
      studentId: Value(studentId),
      stars: Value(stars),
      totalExperience: Value(totalExperience),
      updatedAt: Value(updatedAt),
      lifetimeStars: Value(lifetimeStars),
      wellbeing: Value(wellbeing),
      currentEmotionIndex: currentEmotionIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(currentEmotionIndex),
      mascotMood: Value(mascotMood),
      rouletteDate: rouletteDate == null && nullToAbsent
          ? const Value.absent()
          : Value(rouletteDate),
      completedGameIds: Value(completedGameIds),
      unlockedEmotionIndices: Value(unlockedEmotionIndices),
    );
  }

  factory StudentProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentProgressData(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      stars: serializer.fromJson<int>(json['stars']),
      totalExperience: serializer.fromJson<int>(json['totalExperience']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lifetimeStars: serializer.fromJson<int>(json['lifetimeStars']),
      wellbeing: serializer.fromJson<int>(json['wellbeing']),
      currentEmotionIndex: serializer.fromJson<int?>(
        json['currentEmotionIndex'],
      ),
      mascotMood: serializer.fromJson<String>(json['mascotMood']),
      rouletteDate: serializer.fromJson<String?>(json['rouletteDate']),
      completedGameIds: serializer.fromJson<String>(json['completedGameIds']),
      unlockedEmotionIndices: serializer.fromJson<String>(
        json['unlockedEmotionIndices'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'stars': serializer.toJson<int>(stars),
      'totalExperience': serializer.toJson<int>(totalExperience),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lifetimeStars': serializer.toJson<int>(lifetimeStars),
      'wellbeing': serializer.toJson<int>(wellbeing),
      'currentEmotionIndex': serializer.toJson<int?>(currentEmotionIndex),
      'mascotMood': serializer.toJson<String>(mascotMood),
      'rouletteDate': serializer.toJson<String?>(rouletteDate),
      'completedGameIds': serializer.toJson<String>(completedGameIds),
      'unlockedEmotionIndices': serializer.toJson<String>(
        unlockedEmotionIndices,
      ),
    };
  }

  StudentProgressData copyWith({
    int? id,
    int? studentId,
    int? stars,
    int? totalExperience,
    DateTime? updatedAt,
    int? lifetimeStars,
    int? wellbeing,
    Value<int?> currentEmotionIndex = const Value.absent(),
    String? mascotMood,
    Value<String?> rouletteDate = const Value.absent(),
    String? completedGameIds,
    String? unlockedEmotionIndices,
  }) => StudentProgressData(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    stars: stars ?? this.stars,
    totalExperience: totalExperience ?? this.totalExperience,
    updatedAt: updatedAt ?? this.updatedAt,
    lifetimeStars: lifetimeStars ?? this.lifetimeStars,
    wellbeing: wellbeing ?? this.wellbeing,
    currentEmotionIndex: currentEmotionIndex.present
        ? currentEmotionIndex.value
        : this.currentEmotionIndex,
    mascotMood: mascotMood ?? this.mascotMood,
    rouletteDate: rouletteDate.present ? rouletteDate.value : this.rouletteDate,
    completedGameIds: completedGameIds ?? this.completedGameIds,
    unlockedEmotionIndices:
        unlockedEmotionIndices ?? this.unlockedEmotionIndices,
  );
  StudentProgressData copyWithCompanion(StudentProgressCompanion data) {
    return StudentProgressData(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      stars: data.stars.present ? data.stars.value : this.stars,
      totalExperience: data.totalExperience.present
          ? data.totalExperience.value
          : this.totalExperience,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lifetimeStars: data.lifetimeStars.present
          ? data.lifetimeStars.value
          : this.lifetimeStars,
      wellbeing: data.wellbeing.present ? data.wellbeing.value : this.wellbeing,
      currentEmotionIndex: data.currentEmotionIndex.present
          ? data.currentEmotionIndex.value
          : this.currentEmotionIndex,
      mascotMood: data.mascotMood.present
          ? data.mascotMood.value
          : this.mascotMood,
      rouletteDate: data.rouletteDate.present
          ? data.rouletteDate.value
          : this.rouletteDate,
      completedGameIds: data.completedGameIds.present
          ? data.completedGameIds.value
          : this.completedGameIds,
      unlockedEmotionIndices: data.unlockedEmotionIndices.present
          ? data.unlockedEmotionIndices.value
          : this.unlockedEmotionIndices,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentProgressData(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('stars: $stars, ')
          ..write('totalExperience: $totalExperience, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lifetimeStars: $lifetimeStars, ')
          ..write('wellbeing: $wellbeing, ')
          ..write('currentEmotionIndex: $currentEmotionIndex, ')
          ..write('mascotMood: $mascotMood, ')
          ..write('rouletteDate: $rouletteDate, ')
          ..write('completedGameIds: $completedGameIds, ')
          ..write('unlockedEmotionIndices: $unlockedEmotionIndices')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    stars,
    totalExperience,
    updatedAt,
    lifetimeStars,
    wellbeing,
    currentEmotionIndex,
    mascotMood,
    rouletteDate,
    completedGameIds,
    unlockedEmotionIndices,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentProgressData &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.stars == this.stars &&
          other.totalExperience == this.totalExperience &&
          other.updatedAt == this.updatedAt &&
          other.lifetimeStars == this.lifetimeStars &&
          other.wellbeing == this.wellbeing &&
          other.currentEmotionIndex == this.currentEmotionIndex &&
          other.mascotMood == this.mascotMood &&
          other.rouletteDate == this.rouletteDate &&
          other.completedGameIds == this.completedGameIds &&
          other.unlockedEmotionIndices == this.unlockedEmotionIndices);
}

class StudentProgressCompanion extends UpdateCompanion<StudentProgressData> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<int> stars;
  final Value<int> totalExperience;
  final Value<DateTime> updatedAt;
  final Value<int> lifetimeStars;
  final Value<int> wellbeing;
  final Value<int?> currentEmotionIndex;
  final Value<String> mascotMood;
  final Value<String?> rouletteDate;
  final Value<String> completedGameIds;
  final Value<String> unlockedEmotionIndices;
  const StudentProgressCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.stars = const Value.absent(),
    this.totalExperience = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lifetimeStars = const Value.absent(),
    this.wellbeing = const Value.absent(),
    this.currentEmotionIndex = const Value.absent(),
    this.mascotMood = const Value.absent(),
    this.rouletteDate = const Value.absent(),
    this.completedGameIds = const Value.absent(),
    this.unlockedEmotionIndices = const Value.absent(),
  });
  StudentProgressCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    this.stars = const Value.absent(),
    this.totalExperience = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lifetimeStars = const Value.absent(),
    this.wellbeing = const Value.absent(),
    this.currentEmotionIndex = const Value.absent(),
    this.mascotMood = const Value.absent(),
    this.rouletteDate = const Value.absent(),
    this.completedGameIds = const Value.absent(),
    this.unlockedEmotionIndices = const Value.absent(),
  }) : studentId = Value(studentId);
  static Insertable<StudentProgressData> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? stars,
    Expression<int>? totalExperience,
    Expression<DateTime>? updatedAt,
    Expression<int>? lifetimeStars,
    Expression<int>? wellbeing,
    Expression<int>? currentEmotionIndex,
    Expression<String>? mascotMood,
    Expression<String>? rouletteDate,
    Expression<String>? completedGameIds,
    Expression<String>? unlockedEmotionIndices,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (stars != null) 'stars': stars,
      if (totalExperience != null) 'total_experience': totalExperience,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lifetimeStars != null) 'lifetime_stars': lifetimeStars,
      if (wellbeing != null) 'wellbeing': wellbeing,
      if (currentEmotionIndex != null)
        'current_emotion_index': currentEmotionIndex,
      if (mascotMood != null) 'mascot_mood': mascotMood,
      if (rouletteDate != null) 'roulette_date': rouletteDate,
      if (completedGameIds != null) 'completed_game_ids': completedGameIds,
      if (unlockedEmotionIndices != null)
        'unlocked_emotion_indices': unlockedEmotionIndices,
    });
  }

  StudentProgressCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<int>? stars,
    Value<int>? totalExperience,
    Value<DateTime>? updatedAt,
    Value<int>? lifetimeStars,
    Value<int>? wellbeing,
    Value<int?>? currentEmotionIndex,
    Value<String>? mascotMood,
    Value<String?>? rouletteDate,
    Value<String>? completedGameIds,
    Value<String>? unlockedEmotionIndices,
  }) {
    return StudentProgressCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      stars: stars ?? this.stars,
      totalExperience: totalExperience ?? this.totalExperience,
      updatedAt: updatedAt ?? this.updatedAt,
      lifetimeStars: lifetimeStars ?? this.lifetimeStars,
      wellbeing: wellbeing ?? this.wellbeing,
      currentEmotionIndex: currentEmotionIndex ?? this.currentEmotionIndex,
      mascotMood: mascotMood ?? this.mascotMood,
      rouletteDate: rouletteDate ?? this.rouletteDate,
      completedGameIds: completedGameIds ?? this.completedGameIds,
      unlockedEmotionIndices:
          unlockedEmotionIndices ?? this.unlockedEmotionIndices,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (totalExperience.present) {
      map['total_experience'] = Variable<int>(totalExperience.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lifetimeStars.present) {
      map['lifetime_stars'] = Variable<int>(lifetimeStars.value);
    }
    if (wellbeing.present) {
      map['wellbeing'] = Variable<int>(wellbeing.value);
    }
    if (currentEmotionIndex.present) {
      map['current_emotion_index'] = Variable<int>(currentEmotionIndex.value);
    }
    if (mascotMood.present) {
      map['mascot_mood'] = Variable<String>(mascotMood.value);
    }
    if (rouletteDate.present) {
      map['roulette_date'] = Variable<String>(rouletteDate.value);
    }
    if (completedGameIds.present) {
      map['completed_game_ids'] = Variable<String>(completedGameIds.value);
    }
    if (unlockedEmotionIndices.present) {
      map['unlocked_emotion_indices'] = Variable<String>(
        unlockedEmotionIndices.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentProgressCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('stars: $stars, ')
          ..write('totalExperience: $totalExperience, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lifetimeStars: $lifetimeStars, ')
          ..write('wellbeing: $wellbeing, ')
          ..write('currentEmotionIndex: $currentEmotionIndex, ')
          ..write('mascotMood: $mascotMood, ')
          ..write('rouletteDate: $rouletteDate, ')
          ..write('completedGameIds: $completedGameIds, ')
          ..write('unlockedEmotionIndices: $unlockedEmotionIndices')
          ..write(')'))
        .toString();
  }
}

class $AppPhrasesTable extends AppPhrases
    with TableInfo<$AppPhrasesTable, AppPhrase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPhrasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _phraseTextMeta = const VerificationMeta(
    'phraseText',
  );
  @override
  late final GeneratedColumn<String> phraseText = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emotionIdMeta = const VerificationMeta(
    'emotionId',
  );
  @override
  late final GeneratedColumn<int> emotionId = GeneratedColumn<int>(
    'emotion_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES emotions (id)',
    ),
  );
  static const VerificationMeta _schoolStageMeta = const VerificationMeta(
    'schoolStage',
  );
  @override
  late final GeneratedColumn<String> schoolStage = GeneratedColumn<String>(
    'school_stage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('es'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    phraseText,
    category,
    emotionId,
    schoolStage,
    language,
    isActive,
    displayOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_phrases';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPhrase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('text')) {
      context.handle(
        _phraseTextMeta,
        phraseText.isAcceptableOrUnknown(data['text']!, _phraseTextMeta),
      );
    } else if (isInserting) {
      context.missing(_phraseTextMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('emotion_id')) {
      context.handle(
        _emotionIdMeta,
        emotionId.isAcceptableOrUnknown(data['emotion_id']!, _emotionIdMeta),
      );
    }
    if (data.containsKey('school_stage')) {
      context.handle(
        _schoolStageMeta,
        schoolStage.isAcceptableOrUnknown(
          data['school_stage']!,
          _schoolStageMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppPhrase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPhrase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      phraseText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      emotionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emotion_id'],
      ),
      schoolStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_stage'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $AppPhrasesTable createAlias(String alias) {
    return $AppPhrasesTable(attachedDatabase, alias);
  }
}

class AppPhrase extends DataClass implements Insertable<AppPhrase> {
  final int id;
  final String phraseText;
  final String category;
  final int? emotionId;
  final String? schoolStage;
  final String language;
  final bool isActive;
  final int displayOrder;
  const AppPhrase({
    required this.id,
    required this.phraseText,
    required this.category,
    this.emotionId,
    this.schoolStage,
    required this.language,
    required this.isActive,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['text'] = Variable<String>(phraseText);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || emotionId != null) {
      map['emotion_id'] = Variable<int>(emotionId);
    }
    if (!nullToAbsent || schoolStage != null) {
      map['school_stage'] = Variable<String>(schoolStage);
    }
    map['language'] = Variable<String>(language);
    map['is_active'] = Variable<bool>(isActive);
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  AppPhrasesCompanion toCompanion(bool nullToAbsent) {
    return AppPhrasesCompanion(
      id: Value(id),
      phraseText: Value(phraseText),
      category: Value(category),
      emotionId: emotionId == null && nullToAbsent
          ? const Value.absent()
          : Value(emotionId),
      schoolStage: schoolStage == null && nullToAbsent
          ? const Value.absent()
          : Value(schoolStage),
      language: Value(language),
      isActive: Value(isActive),
      displayOrder: Value(displayOrder),
    );
  }

  factory AppPhrase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPhrase(
      id: serializer.fromJson<int>(json['id']),
      phraseText: serializer.fromJson<String>(json['phraseText']),
      category: serializer.fromJson<String>(json['category']),
      emotionId: serializer.fromJson<int?>(json['emotionId']),
      schoolStage: serializer.fromJson<String?>(json['schoolStage']),
      language: serializer.fromJson<String>(json['language']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'phraseText': serializer.toJson<String>(phraseText),
      'category': serializer.toJson<String>(category),
      'emotionId': serializer.toJson<int?>(emotionId),
      'schoolStage': serializer.toJson<String?>(schoolStage),
      'language': serializer.toJson<String>(language),
      'isActive': serializer.toJson<bool>(isActive),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  AppPhrase copyWith({
    int? id,
    String? phraseText,
    String? category,
    Value<int?> emotionId = const Value.absent(),
    Value<String?> schoolStage = const Value.absent(),
    String? language,
    bool? isActive,
    int? displayOrder,
  }) => AppPhrase(
    id: id ?? this.id,
    phraseText: phraseText ?? this.phraseText,
    category: category ?? this.category,
    emotionId: emotionId.present ? emotionId.value : this.emotionId,
    schoolStage: schoolStage.present ? schoolStage.value : this.schoolStage,
    language: language ?? this.language,
    isActive: isActive ?? this.isActive,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  AppPhrase copyWithCompanion(AppPhrasesCompanion data) {
    return AppPhrase(
      id: data.id.present ? data.id.value : this.id,
      phraseText: data.phraseText.present
          ? data.phraseText.value
          : this.phraseText,
      category: data.category.present ? data.category.value : this.category,
      emotionId: data.emotionId.present ? data.emotionId.value : this.emotionId,
      schoolStage: data.schoolStage.present
          ? data.schoolStage.value
          : this.schoolStage,
      language: data.language.present ? data.language.value : this.language,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPhrase(')
          ..write('id: $id, ')
          ..write('phraseText: $phraseText, ')
          ..write('category: $category, ')
          ..write('emotionId: $emotionId, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('language: $language, ')
          ..write('isActive: $isActive, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    phraseText,
    category,
    emotionId,
    schoolStage,
    language,
    isActive,
    displayOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPhrase &&
          other.id == this.id &&
          other.phraseText == this.phraseText &&
          other.category == this.category &&
          other.emotionId == this.emotionId &&
          other.schoolStage == this.schoolStage &&
          other.language == this.language &&
          other.isActive == this.isActive &&
          other.displayOrder == this.displayOrder);
}

class AppPhrasesCompanion extends UpdateCompanion<AppPhrase> {
  final Value<int> id;
  final Value<String> phraseText;
  final Value<String> category;
  final Value<int?> emotionId;
  final Value<String?> schoolStage;
  final Value<String> language;
  final Value<bool> isActive;
  final Value<int> displayOrder;
  const AppPhrasesCompanion({
    this.id = const Value.absent(),
    this.phraseText = const Value.absent(),
    this.category = const Value.absent(),
    this.emotionId = const Value.absent(),
    this.schoolStage = const Value.absent(),
    this.language = const Value.absent(),
    this.isActive = const Value.absent(),
    this.displayOrder = const Value.absent(),
  });
  AppPhrasesCompanion.insert({
    this.id = const Value.absent(),
    required String phraseText,
    required String category,
    this.emotionId = const Value.absent(),
    this.schoolStage = const Value.absent(),
    this.language = const Value.absent(),
    this.isActive = const Value.absent(),
    this.displayOrder = const Value.absent(),
  }) : phraseText = Value(phraseText),
       category = Value(category);
  static Insertable<AppPhrase> custom({
    Expression<int>? id,
    Expression<String>? phraseText,
    Expression<String>? category,
    Expression<int>? emotionId,
    Expression<String>? schoolStage,
    Expression<String>? language,
    Expression<bool>? isActive,
    Expression<int>? displayOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (phraseText != null) 'text': phraseText,
      if (category != null) 'category': category,
      if (emotionId != null) 'emotion_id': emotionId,
      if (schoolStage != null) 'school_stage': schoolStage,
      if (language != null) 'language': language,
      if (isActive != null) 'is_active': isActive,
      if (displayOrder != null) 'display_order': displayOrder,
    });
  }

  AppPhrasesCompanion copyWith({
    Value<int>? id,
    Value<String>? phraseText,
    Value<String>? category,
    Value<int?>? emotionId,
    Value<String?>? schoolStage,
    Value<String>? language,
    Value<bool>? isActive,
    Value<int>? displayOrder,
  }) {
    return AppPhrasesCompanion(
      id: id ?? this.id,
      phraseText: phraseText ?? this.phraseText,
      category: category ?? this.category,
      emotionId: emotionId ?? this.emotionId,
      schoolStage: schoolStage ?? this.schoolStage,
      language: language ?? this.language,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (phraseText.present) {
      map['text'] = Variable<String>(phraseText.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (emotionId.present) {
      map['emotion_id'] = Variable<int>(emotionId.value);
    }
    if (schoolStage.present) {
      map['school_stage'] = Variable<String>(schoolStage.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPhrasesCompanion(')
          ..write('id: $id, ')
          ..write('phraseText: $phraseText, ')
          ..write('category: $category, ')
          ..write('emotionId: $emotionId, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('language: $language, ')
          ..write('isActive: $isActive, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localStudentIdMeta = const VerificationMeta(
    'localStudentId',
  );
  @override
  late final GeneratedColumn<int> localStudentId = GeneratedColumn<int>(
    'local_student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students (id)',
    ),
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRecordIdMeta = const VerificationMeta(
    'sourceRecordId',
  );
  @override
  late final GeneratedColumn<int> sourceRecordId = GeneratedColumn<int>(
    'source_record_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enqueuedAtMeta = const VerificationMeta(
    'enqueuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> enqueuedAt = GeneratedColumn<DateTime>(
    'enqueued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    localStudentId,
    eventType,
    sourceRecordId,
    enqueuedAt,
    attemptCount,
    nextAttemptAt,
    lastErrorCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('local_student_id')) {
      context.handle(
        _localStudentIdMeta,
        localStudentId.isAcceptableOrUnknown(
          data['local_student_id']!,
          _localStudentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localStudentIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('source_record_id')) {
      context.handle(
        _sourceRecordIdMeta,
        sourceRecordId.isAcceptableOrUnknown(
          data['source_record_id']!,
          _sourceRecordIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceRecordIdMeta);
    }
    if (data.containsKey('enqueued_at')) {
      context.handle(
        _enqueuedAtMeta,
        enqueuedAt.isAcceptableOrUnknown(data['enqueued_at']!, _enqueuedAtMeta),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {eventType, sourceRecordId},
  ];
  @override
  SyncQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueData(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      localStudentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_student_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      sourceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_record_id'],
      )!,
      enqueuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}enqueued_at'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueData extends DataClass implements Insertable<SyncQueueData> {
  final String eventId;
  final int localStudentId;
  final String eventType;
  final int sourceRecordId;
  final DateTime enqueuedAt;
  final int attemptCount;
  final DateTime? nextAttemptAt;
  final String? lastErrorCode;
  const SyncQueueData({
    required this.eventId,
    required this.localStudentId,
    required this.eventType,
    required this.sourceRecordId,
    required this.enqueuedAt,
    required this.attemptCount,
    this.nextAttemptAt,
    this.lastErrorCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['local_student_id'] = Variable<int>(localStudentId);
    map['event_type'] = Variable<String>(eventType);
    map['source_record_id'] = Variable<int>(sourceRecordId);
    map['enqueued_at'] = Variable<DateTime>(enqueuedAt);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      eventId: Value(eventId),
      localStudentId: Value(localStudentId),
      eventType: Value(eventType),
      sourceRecordId: Value(sourceRecordId),
      enqueuedAt: Value(enqueuedAt),
      attemptCount: Value(attemptCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
    );
  }

  factory SyncQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueData(
      eventId: serializer.fromJson<String>(json['eventId']),
      localStudentId: serializer.fromJson<int>(json['localStudentId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      sourceRecordId: serializer.fromJson<int>(json['sourceRecordId']),
      enqueuedAt: serializer.fromJson<DateTime>(json['enqueuedAt']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'localStudentId': serializer.toJson<int>(localStudentId),
      'eventType': serializer.toJson<String>(eventType),
      'sourceRecordId': serializer.toJson<int>(sourceRecordId),
      'enqueuedAt': serializer.toJson<DateTime>(enqueuedAt),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
    };
  }

  SyncQueueData copyWith({
    String? eventId,
    int? localStudentId,
    String? eventType,
    int? sourceRecordId,
    DateTime? enqueuedAt,
    int? attemptCount,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
  }) => SyncQueueData(
    eventId: eventId ?? this.eventId,
    localStudentId: localStudentId ?? this.localStudentId,
    eventType: eventType ?? this.eventType,
    sourceRecordId: sourceRecordId ?? this.sourceRecordId,
    enqueuedAt: enqueuedAt ?? this.enqueuedAt,
    attemptCount: attemptCount ?? this.attemptCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
  );
  SyncQueueData copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      localStudentId: data.localStudentId.present
          ? data.localStudentId.value
          : this.localStudentId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      sourceRecordId: data.sourceRecordId.present
          ? data.sourceRecordId.value
          : this.sourceRecordId,
      enqueuedAt: data.enqueuedAt.present
          ? data.enqueuedAt.value
          : this.enqueuedAt,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueData(')
          ..write('eventId: $eventId, ')
          ..write('localStudentId: $localStudentId, ')
          ..write('eventType: $eventType, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('enqueuedAt: $enqueuedAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    localStudentId,
    eventType,
    sourceRecordId,
    enqueuedAt,
    attemptCount,
    nextAttemptAt,
    lastErrorCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueData &&
          other.eventId == this.eventId &&
          other.localStudentId == this.localStudentId &&
          other.eventType == this.eventType &&
          other.sourceRecordId == this.sourceRecordId &&
          other.enqueuedAt == this.enqueuedAt &&
          other.attemptCount == this.attemptCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastErrorCode == this.lastErrorCode);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueData> {
  final Value<String> eventId;
  final Value<int> localStudentId;
  final Value<String> eventType;
  final Value<int> sourceRecordId;
  final Value<DateTime> enqueuedAt;
  final Value<int> attemptCount;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastErrorCode;
  final Value<int> rowid;
  const SyncQueueCompanion({
    this.eventId = const Value.absent(),
    this.localStudentId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.sourceRecordId = const Value.absent(),
    this.enqueuedAt = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    required String eventId,
    required int localStudentId,
    required String eventType,
    required int sourceRecordId,
    this.enqueuedAt = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       localStudentId = Value(localStudentId),
       eventType = Value(eventType),
       sourceRecordId = Value(sourceRecordId);
  static Insertable<SyncQueueData> custom({
    Expression<String>? eventId,
    Expression<int>? localStudentId,
    Expression<String>? eventType,
    Expression<int>? sourceRecordId,
    Expression<DateTime>? enqueuedAt,
    Expression<int>? attemptCount,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastErrorCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (localStudentId != null) 'local_student_id': localStudentId,
      if (eventType != null) 'event_type': eventType,
      if (sourceRecordId != null) 'source_record_id': sourceRecordId,
      if (enqueuedAt != null) 'enqueued_at': enqueuedAt,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncQueueCompanion copyWith({
    Value<String>? eventId,
    Value<int>? localStudentId,
    Value<String>? eventType,
    Value<int>? sourceRecordId,
    Value<DateTime>? enqueuedAt,
    Value<int>? attemptCount,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastErrorCode,
    Value<int>? rowid,
  }) {
    return SyncQueueCompanion(
      eventId: eventId ?? this.eventId,
      localStudentId: localStudentId ?? this.localStudentId,
      eventType: eventType ?? this.eventType,
      sourceRecordId: sourceRecordId ?? this.sourceRecordId,
      enqueuedAt: enqueuedAt ?? this.enqueuedAt,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (localStudentId.present) {
      map['local_student_id'] = Variable<int>(localStudentId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (sourceRecordId.present) {
      map['source_record_id'] = Variable<int>(sourceRecordId.value);
    }
    if (enqueuedAt.present) {
      map['enqueued_at'] = Variable<DateTime>(enqueuedAt.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('eventId: $eventId, ')
          ..write('localStudentId: $localStudentId, ')
          ..write('eventType: $eventType, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('enqueuedAt: $enqueuedAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameQuestionsTable extends GameQuestions
    with TableInfo<$GameQuestionsTable, GameQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emotionMeta = const VerificationMeta(
    'emotion',
  );
  @override
  late final GeneratedColumn<String> emotion = GeneratedColumn<String>(
    'emotion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schoolStageMeta = const VerificationMeta(
    'schoolStage',
  );
  @override
  late final GeneratedColumn<String> schoolStage = GeneratedColumn<String>(
    'school_stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswerMeta = const VerificationMeta(
    'correctAnswer',
  );
  @override
  late final GeneratedColumn<String> correctAnswer = GeneratedColumn<String>(
    'correct_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectAnswersJsonMeta =
      const VerificationMeta('incorrectAnswersJson');
  @override
  late final GeneratedColumn<String> incorrectAnswersJson =
      GeneratedColumn<String>(
        'incorrect_answers_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    emotion,
    schoolStage,
    prompt,
    correctAnswer,
    incorrectAnswersJson,
    displayOrder,
    enabled,
    explanation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('emotion')) {
      context.handle(
        _emotionMeta,
        emotion.isAcceptableOrUnknown(data['emotion']!, _emotionMeta),
      );
    } else if (isInserting) {
      context.missing(_emotionMeta);
    }
    if (data.containsKey('school_stage')) {
      context.handle(
        _schoolStageMeta,
        schoolStage.isAcceptableOrUnknown(
          data['school_stage']!,
          _schoolStageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schoolStageMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('correct_answer')) {
      context.handle(
        _correctAnswerMeta,
        correctAnswer.isAcceptableOrUnknown(
          data['correct_answer']!,
          _correctAnswerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswerMeta);
    }
    if (data.containsKey('incorrect_answers_json')) {
      context.handle(
        _incorrectAnswersJsonMeta,
        incorrectAnswersJson.isAcceptableOrUnknown(
          data['incorrect_answers_json']!,
          _incorrectAnswersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectAnswersJsonMeta);
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      emotion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emotion'],
      )!,
      schoolStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_stage'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      correctAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_answer'],
      )!,
      incorrectAnswersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incorrect_answers_json'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      ),
    );
  }

  @override
  $GameQuestionsTable createAlias(String alias) {
    return $GameQuestionsTable(attachedDatabase, alias);
  }
}

class GameQuestion extends DataClass implements Insertable<GameQuestion> {
  final String id;
  final String gameId;
  final String emotion;
  final String schoolStage;
  final String prompt;
  final String correctAnswer;
  final String incorrectAnswersJson;
  final int displayOrder;
  final bool enabled;
  final String? explanation;
  const GameQuestion({
    required this.id,
    required this.gameId,
    required this.emotion,
    required this.schoolStage,
    required this.prompt,
    required this.correctAnswer,
    required this.incorrectAnswersJson,
    required this.displayOrder,
    required this.enabled,
    this.explanation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['game_id'] = Variable<String>(gameId);
    map['emotion'] = Variable<String>(emotion);
    map['school_stage'] = Variable<String>(schoolStage);
    map['prompt'] = Variable<String>(prompt);
    map['correct_answer'] = Variable<String>(correctAnswer);
    map['incorrect_answers_json'] = Variable<String>(incorrectAnswersJson);
    map['display_order'] = Variable<int>(displayOrder);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || explanation != null) {
      map['explanation'] = Variable<String>(explanation);
    }
    return map;
  }

  GameQuestionsCompanion toCompanion(bool nullToAbsent) {
    return GameQuestionsCompanion(
      id: Value(id),
      gameId: Value(gameId),
      emotion: Value(emotion),
      schoolStage: Value(schoolStage),
      prompt: Value(prompt),
      correctAnswer: Value(correctAnswer),
      incorrectAnswersJson: Value(incorrectAnswersJson),
      displayOrder: Value(displayOrder),
      enabled: Value(enabled),
      explanation: explanation == null && nullToAbsent
          ? const Value.absent()
          : Value(explanation),
    );
  }

  factory GameQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameQuestion(
      id: serializer.fromJson<String>(json['id']),
      gameId: serializer.fromJson<String>(json['gameId']),
      emotion: serializer.fromJson<String>(json['emotion']),
      schoolStage: serializer.fromJson<String>(json['schoolStage']),
      prompt: serializer.fromJson<String>(json['prompt']),
      correctAnswer: serializer.fromJson<String>(json['correctAnswer']),
      incorrectAnswersJson: serializer.fromJson<String>(
        json['incorrectAnswersJson'],
      ),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      explanation: serializer.fromJson<String?>(json['explanation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gameId': serializer.toJson<String>(gameId),
      'emotion': serializer.toJson<String>(emotion),
      'schoolStage': serializer.toJson<String>(schoolStage),
      'prompt': serializer.toJson<String>(prompt),
      'correctAnswer': serializer.toJson<String>(correctAnswer),
      'incorrectAnswersJson': serializer.toJson<String>(incorrectAnswersJson),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'enabled': serializer.toJson<bool>(enabled),
      'explanation': serializer.toJson<String?>(explanation),
    };
  }

  GameQuestion copyWith({
    String? id,
    String? gameId,
    String? emotion,
    String? schoolStage,
    String? prompt,
    String? correctAnswer,
    String? incorrectAnswersJson,
    int? displayOrder,
    bool? enabled,
    Value<String?> explanation = const Value.absent(),
  }) => GameQuestion(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    emotion: emotion ?? this.emotion,
    schoolStage: schoolStage ?? this.schoolStage,
    prompt: prompt ?? this.prompt,
    correctAnswer: correctAnswer ?? this.correctAnswer,
    incorrectAnswersJson: incorrectAnswersJson ?? this.incorrectAnswersJson,
    displayOrder: displayOrder ?? this.displayOrder,
    enabled: enabled ?? this.enabled,
    explanation: explanation.present ? explanation.value : this.explanation,
  );
  GameQuestion copyWithCompanion(GameQuestionsCompanion data) {
    return GameQuestion(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      emotion: data.emotion.present ? data.emotion.value : this.emotion,
      schoolStage: data.schoolStage.present
          ? data.schoolStage.value
          : this.schoolStage,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      correctAnswer: data.correctAnswer.present
          ? data.correctAnswer.value
          : this.correctAnswer,
      incorrectAnswersJson: data.incorrectAnswersJson.present
          ? data.incorrectAnswersJson.value
          : this.incorrectAnswersJson,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameQuestion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('emotion: $emotion, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('prompt: $prompt, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('incorrectAnswersJson: $incorrectAnswersJson, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('enabled: $enabled, ')
          ..write('explanation: $explanation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gameId,
    emotion,
    schoolStage,
    prompt,
    correctAnswer,
    incorrectAnswersJson,
    displayOrder,
    enabled,
    explanation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameQuestion &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.emotion == this.emotion &&
          other.schoolStage == this.schoolStage &&
          other.prompt == this.prompt &&
          other.correctAnswer == this.correctAnswer &&
          other.incorrectAnswersJson == this.incorrectAnswersJson &&
          other.displayOrder == this.displayOrder &&
          other.enabled == this.enabled &&
          other.explanation == this.explanation);
}

class GameQuestionsCompanion extends UpdateCompanion<GameQuestion> {
  final Value<String> id;
  final Value<String> gameId;
  final Value<String> emotion;
  final Value<String> schoolStage;
  final Value<String> prompt;
  final Value<String> correctAnswer;
  final Value<String> incorrectAnswersJson;
  final Value<int> displayOrder;
  final Value<bool> enabled;
  final Value<String?> explanation;
  final Value<int> rowid;
  const GameQuestionsCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.emotion = const Value.absent(),
    this.schoolStage = const Value.absent(),
    this.prompt = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.incorrectAnswersJson = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.enabled = const Value.absent(),
    this.explanation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameQuestionsCompanion.insert({
    required String id,
    required String gameId,
    required String emotion,
    required String schoolStage,
    required String prompt,
    required String correctAnswer,
    required String incorrectAnswersJson,
    required int displayOrder,
    this.enabled = const Value.absent(),
    this.explanation = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       gameId = Value(gameId),
       emotion = Value(emotion),
       schoolStage = Value(schoolStage),
       prompt = Value(prompt),
       correctAnswer = Value(correctAnswer),
       incorrectAnswersJson = Value(incorrectAnswersJson),
       displayOrder = Value(displayOrder);
  static Insertable<GameQuestion> custom({
    Expression<String>? id,
    Expression<String>? gameId,
    Expression<String>? emotion,
    Expression<String>? schoolStage,
    Expression<String>? prompt,
    Expression<String>? correctAnswer,
    Expression<String>? incorrectAnswersJson,
    Expression<int>? displayOrder,
    Expression<bool>? enabled,
    Expression<String>? explanation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (emotion != null) 'emotion': emotion,
      if (schoolStage != null) 'school_stage': schoolStage,
      if (prompt != null) 'prompt': prompt,
      if (correctAnswer != null) 'correct_answer': correctAnswer,
      if (incorrectAnswersJson != null)
        'incorrect_answers_json': incorrectAnswersJson,
      if (displayOrder != null) 'display_order': displayOrder,
      if (enabled != null) 'enabled': enabled,
      if (explanation != null) 'explanation': explanation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameQuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? gameId,
    Value<String>? emotion,
    Value<String>? schoolStage,
    Value<String>? prompt,
    Value<String>? correctAnswer,
    Value<String>? incorrectAnswersJson,
    Value<int>? displayOrder,
    Value<bool>? enabled,
    Value<String?>? explanation,
    Value<int>? rowid,
  }) {
    return GameQuestionsCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      emotion: emotion ?? this.emotion,
      schoolStage: schoolStage ?? this.schoolStage,
      prompt: prompt ?? this.prompt,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      incorrectAnswersJson: incorrectAnswersJson ?? this.incorrectAnswersJson,
      displayOrder: displayOrder ?? this.displayOrder,
      enabled: enabled ?? this.enabled,
      explanation: explanation ?? this.explanation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (emotion.present) {
      map['emotion'] = Variable<String>(emotion.value);
    }
    if (schoolStage.present) {
      map['school_stage'] = Variable<String>(schoolStage.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (correctAnswer.present) {
      map['correct_answer'] = Variable<String>(correctAnswer.value);
    }
    if (incorrectAnswersJson.present) {
      map['incorrect_answers_json'] = Variable<String>(
        incorrectAnswersJson.value,
      );
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('emotion: $emotion, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('prompt: $prompt, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('incorrectAnswersJson: $incorrectAnswersJson, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('enabled: $enabled, ')
          ..write('explanation: $explanation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProverbsTable extends Proverbs with TableInfo<$ProverbsTable, Proverb> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProverbsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phraseStartMeta = const VerificationMeta(
    'phraseStart',
  );
  @override
  late final GeneratedColumn<String> phraseStart = GeneratedColumn<String>(
    'phrase_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionAMeta = const VerificationMeta(
    'optionA',
  );
  @override
  late final GeneratedColumn<String> optionA = GeneratedColumn<String>(
    'option_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionBMeta = const VerificationMeta(
    'optionB',
  );
  @override
  late final GeneratedColumn<String> optionB = GeneratedColumn<String>(
    'option_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionCMeta = const VerificationMeta(
    'optionC',
  );
  @override
  late final GeneratedColumn<String> optionC = GeneratedColumn<String>(
    'option_c',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionDMeta = const VerificationMeta(
    'optionD',
  );
  @override
  late final GeneratedColumn<String> optionD = GeneratedColumn<String>(
    'option_d',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctOptionMeta = const VerificationMeta(
    'correctOption',
  );
  @override
  late final GeneratedColumn<String> correctOption = GeneratedColumn<String>(
    'correct_option',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schoolStageMeta = const VerificationMeta(
    'schoolStage',
  );
  @override
  late final GeneratedColumn<String> schoolStage = GeneratedColumn<String>(
    'school_stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    phraseStart,
    optionA,
    optionB,
    optionC,
    optionD,
    correctOption,
    schoolStage,
    explanation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proverbs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Proverb> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('phrase_start')) {
      context.handle(
        _phraseStartMeta,
        phraseStart.isAcceptableOrUnknown(
          data['phrase_start']!,
          _phraseStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phraseStartMeta);
    }
    if (data.containsKey('option_a')) {
      context.handle(
        _optionAMeta,
        optionA.isAcceptableOrUnknown(data['option_a']!, _optionAMeta),
      );
    } else if (isInserting) {
      context.missing(_optionAMeta);
    }
    if (data.containsKey('option_b')) {
      context.handle(
        _optionBMeta,
        optionB.isAcceptableOrUnknown(data['option_b']!, _optionBMeta),
      );
    } else if (isInserting) {
      context.missing(_optionBMeta);
    }
    if (data.containsKey('option_c')) {
      context.handle(
        _optionCMeta,
        optionC.isAcceptableOrUnknown(data['option_c']!, _optionCMeta),
      );
    } else if (isInserting) {
      context.missing(_optionCMeta);
    }
    if (data.containsKey('option_d')) {
      context.handle(
        _optionDMeta,
        optionD.isAcceptableOrUnknown(data['option_d']!, _optionDMeta),
      );
    } else if (isInserting) {
      context.missing(_optionDMeta);
    }
    if (data.containsKey('correct_option')) {
      context.handle(
        _correctOptionMeta,
        correctOption.isAcceptableOrUnknown(
          data['correct_option']!,
          _correctOptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctOptionMeta);
    }
    if (data.containsKey('school_stage')) {
      context.handle(
        _schoolStageMeta,
        schoolStage.isAcceptableOrUnknown(
          data['school_stage']!,
          _schoolStageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schoolStageMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Proverb map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Proverb(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      phraseStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrase_start'],
      )!,
      optionA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_a'],
      )!,
      optionB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_b'],
      )!,
      optionC: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_c'],
      )!,
      optionD: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_d'],
      )!,
      correctOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_option'],
      )!,
      schoolStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_stage'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
    );
  }

  @override
  $ProverbsTable createAlias(String alias) {
    return $ProverbsTable(attachedDatabase, alias);
  }
}

class Proverb extends DataClass implements Insertable<Proverb> {
  final String id;
  final String phraseStart;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;
  final String schoolStage;
  final String explanation;
  const Proverb({
    required this.id,
    required this.phraseStart,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
    required this.schoolStage,
    required this.explanation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['phrase_start'] = Variable<String>(phraseStart);
    map['option_a'] = Variable<String>(optionA);
    map['option_b'] = Variable<String>(optionB);
    map['option_c'] = Variable<String>(optionC);
    map['option_d'] = Variable<String>(optionD);
    map['correct_option'] = Variable<String>(correctOption);
    map['school_stage'] = Variable<String>(schoolStage);
    map['explanation'] = Variable<String>(explanation);
    return map;
  }

  ProverbsCompanion toCompanion(bool nullToAbsent) {
    return ProverbsCompanion(
      id: Value(id),
      phraseStart: Value(phraseStart),
      optionA: Value(optionA),
      optionB: Value(optionB),
      optionC: Value(optionC),
      optionD: Value(optionD),
      correctOption: Value(correctOption),
      schoolStage: Value(schoolStage),
      explanation: Value(explanation),
    );
  }

  factory Proverb.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Proverb(
      id: serializer.fromJson<String>(json['id']),
      phraseStart: serializer.fromJson<String>(json['phraseStart']),
      optionA: serializer.fromJson<String>(json['optionA']),
      optionB: serializer.fromJson<String>(json['optionB']),
      optionC: serializer.fromJson<String>(json['optionC']),
      optionD: serializer.fromJson<String>(json['optionD']),
      correctOption: serializer.fromJson<String>(json['correctOption']),
      schoolStage: serializer.fromJson<String>(json['schoolStage']),
      explanation: serializer.fromJson<String>(json['explanation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'phraseStart': serializer.toJson<String>(phraseStart),
      'optionA': serializer.toJson<String>(optionA),
      'optionB': serializer.toJson<String>(optionB),
      'optionC': serializer.toJson<String>(optionC),
      'optionD': serializer.toJson<String>(optionD),
      'correctOption': serializer.toJson<String>(correctOption),
      'schoolStage': serializer.toJson<String>(schoolStage),
      'explanation': serializer.toJson<String>(explanation),
    };
  }

  Proverb copyWith({
    String? id,
    String? phraseStart,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    String? correctOption,
    String? schoolStage,
    String? explanation,
  }) => Proverb(
    id: id ?? this.id,
    phraseStart: phraseStart ?? this.phraseStart,
    optionA: optionA ?? this.optionA,
    optionB: optionB ?? this.optionB,
    optionC: optionC ?? this.optionC,
    optionD: optionD ?? this.optionD,
    correctOption: correctOption ?? this.correctOption,
    schoolStage: schoolStage ?? this.schoolStage,
    explanation: explanation ?? this.explanation,
  );
  Proverb copyWithCompanion(ProverbsCompanion data) {
    return Proverb(
      id: data.id.present ? data.id.value : this.id,
      phraseStart: data.phraseStart.present
          ? data.phraseStart.value
          : this.phraseStart,
      optionA: data.optionA.present ? data.optionA.value : this.optionA,
      optionB: data.optionB.present ? data.optionB.value : this.optionB,
      optionC: data.optionC.present ? data.optionC.value : this.optionC,
      optionD: data.optionD.present ? data.optionD.value : this.optionD,
      correctOption: data.correctOption.present
          ? data.correctOption.value
          : this.correctOption,
      schoolStage: data.schoolStage.present
          ? data.schoolStage.value
          : this.schoolStage,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Proverb(')
          ..write('id: $id, ')
          ..write('phraseStart: $phraseStart, ')
          ..write('optionA: $optionA, ')
          ..write('optionB: $optionB, ')
          ..write('optionC: $optionC, ')
          ..write('optionD: $optionD, ')
          ..write('correctOption: $correctOption, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('explanation: $explanation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    phraseStart,
    optionA,
    optionB,
    optionC,
    optionD,
    correctOption,
    schoolStage,
    explanation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Proverb &&
          other.id == this.id &&
          other.phraseStart == this.phraseStart &&
          other.optionA == this.optionA &&
          other.optionB == this.optionB &&
          other.optionC == this.optionC &&
          other.optionD == this.optionD &&
          other.correctOption == this.correctOption &&
          other.schoolStage == this.schoolStage &&
          other.explanation == this.explanation);
}

class ProverbsCompanion extends UpdateCompanion<Proverb> {
  final Value<String> id;
  final Value<String> phraseStart;
  final Value<String> optionA;
  final Value<String> optionB;
  final Value<String> optionC;
  final Value<String> optionD;
  final Value<String> correctOption;
  final Value<String> schoolStage;
  final Value<String> explanation;
  final Value<int> rowid;
  const ProverbsCompanion({
    this.id = const Value.absent(),
    this.phraseStart = const Value.absent(),
    this.optionA = const Value.absent(),
    this.optionB = const Value.absent(),
    this.optionC = const Value.absent(),
    this.optionD = const Value.absent(),
    this.correctOption = const Value.absent(),
    this.schoolStage = const Value.absent(),
    this.explanation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProverbsCompanion.insert({
    required String id,
    required String phraseStart,
    required String optionA,
    required String optionB,
    required String optionC,
    required String optionD,
    required String correctOption,
    required String schoolStage,
    required String explanation,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       phraseStart = Value(phraseStart),
       optionA = Value(optionA),
       optionB = Value(optionB),
       optionC = Value(optionC),
       optionD = Value(optionD),
       correctOption = Value(correctOption),
       schoolStage = Value(schoolStage),
       explanation = Value(explanation);
  static Insertable<Proverb> custom({
    Expression<String>? id,
    Expression<String>? phraseStart,
    Expression<String>? optionA,
    Expression<String>? optionB,
    Expression<String>? optionC,
    Expression<String>? optionD,
    Expression<String>? correctOption,
    Expression<String>? schoolStage,
    Expression<String>? explanation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (phraseStart != null) 'phrase_start': phraseStart,
      if (optionA != null) 'option_a': optionA,
      if (optionB != null) 'option_b': optionB,
      if (optionC != null) 'option_c': optionC,
      if (optionD != null) 'option_d': optionD,
      if (correctOption != null) 'correct_option': correctOption,
      if (schoolStage != null) 'school_stage': schoolStage,
      if (explanation != null) 'explanation': explanation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProverbsCompanion copyWith({
    Value<String>? id,
    Value<String>? phraseStart,
    Value<String>? optionA,
    Value<String>? optionB,
    Value<String>? optionC,
    Value<String>? optionD,
    Value<String>? correctOption,
    Value<String>? schoolStage,
    Value<String>? explanation,
    Value<int>? rowid,
  }) {
    return ProverbsCompanion(
      id: id ?? this.id,
      phraseStart: phraseStart ?? this.phraseStart,
      optionA: optionA ?? this.optionA,
      optionB: optionB ?? this.optionB,
      optionC: optionC ?? this.optionC,
      optionD: optionD ?? this.optionD,
      correctOption: correctOption ?? this.correctOption,
      schoolStage: schoolStage ?? this.schoolStage,
      explanation: explanation ?? this.explanation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (phraseStart.present) {
      map['phrase_start'] = Variable<String>(phraseStart.value);
    }
    if (optionA.present) {
      map['option_a'] = Variable<String>(optionA.value);
    }
    if (optionB.present) {
      map['option_b'] = Variable<String>(optionB.value);
    }
    if (optionC.present) {
      map['option_c'] = Variable<String>(optionC.value);
    }
    if (optionD.present) {
      map['option_d'] = Variable<String>(optionD.value);
    }
    if (correctOption.present) {
      map['correct_option'] = Variable<String>(correctOption.value);
    }
    if (schoolStage.present) {
      map['school_stage'] = Variable<String>(schoolStage.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProverbsCompanion(')
          ..write('id: $id, ')
          ..write('phraseStart: $phraseStart, ')
          ..write('optionA: $optionA, ')
          ..write('optionB: $optionB, ')
          ..write('optionC: $optionC, ')
          ..write('optionD: $optionD, ')
          ..write('correctOption: $correctOption, ')
          ..write('schoolStage: $schoolStage, ')
          ..write('explanation: $explanation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProverbCatalogMetadataTable extends ProverbCatalogMetadata
    with TableInfo<$ProverbCatalogMetadataTable, ProverbCatalogMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProverbCatalogMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _catalogIdMeta = const VerificationMeta(
    'catalogId',
  );
  @override
  late final GeneratedColumn<String> catalogId = GeneratedColumn<String>(
    'catalog_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [catalogId, version];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proverb_catalog_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProverbCatalogMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('catalog_id')) {
      context.handle(
        _catalogIdMeta,
        catalogId.isAcceptableOrUnknown(data['catalog_id']!, _catalogIdMeta),
      );
    } else if (isInserting) {
      context.missing(_catalogIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {catalogId};
  @override
  ProverbCatalogMetadataData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProverbCatalogMetadataData(
      catalogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $ProverbCatalogMetadataTable createAlias(String alias) {
    return $ProverbCatalogMetadataTable(attachedDatabase, alias);
  }
}

class ProverbCatalogMetadataData extends DataClass
    implements Insertable<ProverbCatalogMetadataData> {
  final String catalogId;
  final int version;
  const ProverbCatalogMetadataData({
    required this.catalogId,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['catalog_id'] = Variable<String>(catalogId);
    map['version'] = Variable<int>(version);
    return map;
  }

  ProverbCatalogMetadataCompanion toCompanion(bool nullToAbsent) {
    return ProverbCatalogMetadataCompanion(
      catalogId: Value(catalogId),
      version: Value(version),
    );
  }

  factory ProverbCatalogMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProverbCatalogMetadataData(
      catalogId: serializer.fromJson<String>(json['catalogId']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'catalogId': serializer.toJson<String>(catalogId),
      'version': serializer.toJson<int>(version),
    };
  }

  ProverbCatalogMetadataData copyWith({String? catalogId, int? version}) =>
      ProverbCatalogMetadataData(
        catalogId: catalogId ?? this.catalogId,
        version: version ?? this.version,
      );
  ProverbCatalogMetadataData copyWithCompanion(
    ProverbCatalogMetadataCompanion data,
  ) {
    return ProverbCatalogMetadataData(
      catalogId: data.catalogId.present ? data.catalogId.value : this.catalogId,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProverbCatalogMetadataData(')
          ..write('catalogId: $catalogId, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(catalogId, version);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProverbCatalogMetadataData &&
          other.catalogId == this.catalogId &&
          other.version == this.version);
}

class ProverbCatalogMetadataCompanion
    extends UpdateCompanion<ProverbCatalogMetadataData> {
  final Value<String> catalogId;
  final Value<int> version;
  final Value<int> rowid;
  const ProverbCatalogMetadataCompanion({
    this.catalogId = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProverbCatalogMetadataCompanion.insert({
    required String catalogId,
    required int version,
    this.rowid = const Value.absent(),
  }) : catalogId = Value(catalogId),
       version = Value(version);
  static Insertable<ProverbCatalogMetadataData> custom({
    Expression<String>? catalogId,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (catalogId != null) 'catalog_id': catalogId,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProverbCatalogMetadataCompanion copyWith({
    Value<String>? catalogId,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return ProverbCatalogMetadataCompanion(
      catalogId: catalogId ?? this.catalogId,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (catalogId.present) {
      map['catalog_id'] = Variable<String>(catalogId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProverbCatalogMetadataCompanion(')
          ..write('catalogId: $catalogId, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StudentsTable students = $StudentsTable(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $StudentPetsTable studentPets = $StudentPetsTable(this);
  late final $EmotionsTable emotions = $EmotionsTable(this);
  late final $EmotionRecordsTable emotionRecords = $EmotionRecordsTable(this);
  late final $EmotionAnswersTable emotionAnswers = $EmotionAnswersTable(this);
  late final $GamesTable games = $GamesTable(this);
  late final $GameResultsTable gameResults = $GameResultsTable(this);
  late final $AccessoriesTable accessories = $AccessoriesTable(this);
  late final $StudentAccessoriesTable studentAccessories =
      $StudentAccessoriesTable(this);
  late final $BackgroundsTable backgrounds = $BackgroundsTable(this);
  late final $StudentBackgroundsTable studentBackgrounds =
      $StudentBackgroundsTable(this);
  late final $StudentSettingsTable studentSettings = $StudentSettingsTable(
    this,
  );
  late final $StudentProgressTable studentProgress = $StudentProgressTable(
    this,
  );
  late final $AppPhrasesTable appPhrases = $AppPhrasesTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  late final $GameQuestionsTable gameQuestions = $GameQuestionsTable(this);
  late final $ProverbsTable proverbs = $ProverbsTable(this);
  late final $ProverbCatalogMetadataTable proverbCatalogMetadata =
      $ProverbCatalogMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    students,
    pets,
    studentPets,
    emotions,
    emotionRecords,
    emotionAnswers,
    games,
    gameResults,
    accessories,
    studentAccessories,
    backgrounds,
    studentBackgrounds,
    studentSettings,
    studentProgress,
    appPhrases,
    syncQueue,
    gameQuestions,
    proverbs,
    proverbCatalogMetadata,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'emotion_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('emotion_answers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$StudentsTableCreateCompanionBuilder = StudentsCompanion Function({
  Value<int> id,
  required String name,
  required String schoolStage,
  Value<String?> teacherEmail,
  Value<String?> remoteStudentId,
  Value<String?> remoteAuthUserId,
  Value<DateTime> createdAt,
});
typedef $$StudentsTableUpdateCompanionBuilder = StudentsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> schoolStage,
  Value<String?> teacherEmail,
  Value<String?> remoteStudentId,
  Value<String?> remoteAuthUserId,
  Value<DateTime> createdAt,
});

final class $$StudentsTableReferences
    extends BaseReferences<_$AppDatabase, $StudentsTable, Student> {
  $$StudentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StudentPetsTable, List<StudentPet>>
  _studentPetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentPets,
    aliasName: 'students__id__student_pets__student_id',
  );

  $$StudentPetsTableProcessedTableManager get studentPetsRefs {
    final manager = $$StudentPetsTableTableManager(
      $_db,
      $_db.studentPets,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_studentPetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EmotionRecordsTable, List<EmotionRecord>>
  _emotionRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emotionRecords,
    aliasName: 'students__id__emotion_records__student_id',
  );

  $$EmotionRecordsTableProcessedTableManager get emotionRecordsRefs {
    final manager = $$EmotionRecordsTableTableManager(
      $_db,
      $_db.emotionRecords,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_emotionRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GameResultsTable, List<GameResult>>
  _gameResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.gameResults,
    aliasName: 'students__id__game_results__student_id',
  );

  $$GameResultsTableProcessedTableManager get gameResultsRefs {
    final manager = $$GameResultsTableTableManager(
      $_db,
      $_db.gameResults,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_gameResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudentAccessoriesTable, List<StudentAccessory>>
  _studentAccessoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.studentAccessories,
        aliasName: 'students__id__student_accessories__student_id',
      );

  $$StudentAccessoriesTableProcessedTableManager get studentAccessoriesRefs {
    final manager = $$StudentAccessoriesTableTableManager(
      $_db,
      $_db.studentAccessories,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studentAccessoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudentBackgroundsTable, List<StudentBackground>>
  _studentBackgroundsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.studentBackgrounds,
        aliasName: 'students__id__student_backgrounds__student_id',
      );

  $$StudentBackgroundsTableProcessedTableManager get studentBackgroundsRefs {
    final manager = $$StudentBackgroundsTableTableManager(
      $_db,
      $_db.studentBackgrounds,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studentBackgroundsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudentSettingsTable, List<StudentSetting>>
  _studentSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentSettings,
    aliasName: 'students__id__student_settings__student_id',
  );

  $$StudentSettingsTableProcessedTableManager get studentSettingsRefs {
    final manager = $$StudentSettingsTableTableManager(
      $_db,
      $_db.studentSettings,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studentSettingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudentProgressTable, List<StudentProgressData>>
  _studentProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentProgress,
    aliasName: 'students__id__student_progress__student_id',
  );

  $$StudentProgressTableProcessedTableManager get studentProgressRefs {
    final manager = $$StudentProgressTableTableManager(
      $_db,
      $_db.studentProgress,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studentProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SyncQueueTable, List<SyncQueueData>>
  _syncQueueRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.syncQueue,
    aliasName: 'students__id__sync_queue__local_student_id',
  );

  $$SyncQueueTableProcessedTableManager get syncQueueRefs {
    final manager = $$SyncQueueTableTableManager(
      $_db,
      $_db.syncQueue,
    ).filter((f) => f.localStudentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_syncQueueRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StudentsTableFilterComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teacherEmail => $composableBuilder(
    column: $table.teacherEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteStudentId => $composableBuilder(
    column: $table.remoteStudentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteAuthUserId => $composableBuilder(
    column: $table.remoteAuthUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> studentPetsRefs(
    Expression<bool> Function($$StudentPetsTableFilterComposer f) f,
  ) {
    final $$StudentPetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentPets,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentPetsTableFilterComposer(
            $db: $db,
            $table: $db.studentPets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> emotionRecordsRefs(
    Expression<bool> Function($$EmotionRecordsTableFilterComposer f) f,
  ) {
    final $$EmotionRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableFilterComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gameResultsRefs(
    Expression<bool> Function($$GameResultsTableFilterComposer f) f,
  ) {
    final $$GameResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gameResults,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameResultsTableFilterComposer(
            $db: $db,
            $table: $db.gameResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studentAccessoriesRefs(
    Expression<bool> Function($$StudentAccessoriesTableFilterComposer f) f,
  ) {
    final $$StudentAccessoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentAccessories,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentAccessoriesTableFilterComposer(
            $db: $db,
            $table: $db.studentAccessories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studentBackgroundsRefs(
    Expression<bool> Function($$StudentBackgroundsTableFilterComposer f) f,
  ) {
    final $$StudentBackgroundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentBackgrounds,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentBackgroundsTableFilterComposer(
            $db: $db,
            $table: $db.studentBackgrounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studentSettingsRefs(
    Expression<bool> Function($$StudentSettingsTableFilterComposer f) f,
  ) {
    final $$StudentSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentSettings,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentSettingsTableFilterComposer(
            $db: $db,
            $table: $db.studentSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studentProgressRefs(
    Expression<bool> Function($$StudentProgressTableFilterComposer f) f,
  ) {
    final $$StudentProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentProgress,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentProgressTableFilterComposer(
            $db: $db,
            $table: $db.studentProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> syncQueueRefs(
    Expression<bool> Function($$SyncQueueTableFilterComposer f) f,
  ) {
    final $$SyncQueueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncQueue,
      getReferencedColumn: (t) => t.localStudentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncQueueTableFilterComposer(
            $db: $db,
            $table: $db.syncQueue,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StudentsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teacherEmail => $composableBuilder(
    column: $table.teacherEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteStudentId => $composableBuilder(
    column: $table.remoteStudentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteAuthUserId => $composableBuilder(
    column: $table.remoteAuthUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get teacherEmail => $composableBuilder(
    column: $table.teacherEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteStudentId => $composableBuilder(
    column: $table.remoteStudentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteAuthUserId => $composableBuilder(
    column: $table.remoteAuthUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> studentPetsRefs<T extends Object>(
    Expression<T> Function($$StudentPetsTableAnnotationComposer a) f,
  ) {
    final $$StudentPetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentPets,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentPetsTableAnnotationComposer(
            $db: $db,
            $table: $db.studentPets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> emotionRecordsRefs<T extends Object>(
    Expression<T> Function($$EmotionRecordsTableAnnotationComposer a) f,
  ) {
    final $$EmotionRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gameResultsRefs<T extends Object>(
    Expression<T> Function($$GameResultsTableAnnotationComposer a) f,
  ) {
    final $$GameResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gameResults,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.gameResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> studentAccessoriesRefs<T extends Object>(
    Expression<T> Function($$StudentAccessoriesTableAnnotationComposer a) f,
  ) {
    final $$StudentAccessoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentAccessories,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentAccessoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.studentAccessories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> studentBackgroundsRefs<T extends Object>(
    Expression<T> Function($$StudentBackgroundsTableAnnotationComposer a) f,
  ) {
    final $$StudentBackgroundsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentBackgrounds,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentBackgroundsTableAnnotationComposer(
                $db: $db,
                $table: $db.studentBackgrounds,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> studentSettingsRefs<T extends Object>(
    Expression<T> Function($$StudentSettingsTableAnnotationComposer a) f,
  ) {
    final $$StudentSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentSettings,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.studentSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> studentProgressRefs<T extends Object>(
    Expression<T> Function($$StudentProgressTableAnnotationComposer a) f,
  ) {
    final $$StudentProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentProgress,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.studentProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> syncQueueRefs<T extends Object>(
    Expression<T> Function($$SyncQueueTableAnnotationComposer a) f,
  ) {
    final $$SyncQueueTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncQueue,
      getReferencedColumn: (t) => t.localStudentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncQueueTableAnnotationComposer(
            $db: $db,
            $table: $db.syncQueue,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StudentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentsTable,
          Student,
          $$StudentsTableFilterComposer,
          $$StudentsTableOrderingComposer,
          $$StudentsTableAnnotationComposer,
          $$StudentsTableCreateCompanionBuilder,
          $$StudentsTableUpdateCompanionBuilder,
          (Student, $$StudentsTableReferences),
          Student,
          PrefetchHooks Function({
            bool studentPetsRefs,
            bool emotionRecordsRefs,
            bool gameResultsRefs,
            bool studentAccessoriesRefs,
            bool studentBackgroundsRefs,
            bool studentSettingsRefs,
            bool studentProgressRefs,
            bool syncQueueRefs,
          })
        > {
  $$StudentsTableTableManager(_$AppDatabase db, $StudentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> schoolStage = const Value.absent(),
                Value<String?> teacherEmail = const Value.absent(),
                Value<String?> remoteStudentId = const Value.absent(),
                Value<String?> remoteAuthUserId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StudentsCompanion(
                id: id,
                name: name,
                schoolStage: schoolStage,
                teacherEmail: teacherEmail,
                remoteStudentId: remoteStudentId,
                remoteAuthUserId: remoteAuthUserId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String schoolStage,
                Value<String?> teacherEmail = const Value.absent(),
                Value<String?> remoteStudentId = const Value.absent(),
                Value<String?> remoteAuthUserId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StudentsCompanion.insert(
                id: id,
                name: name,
                schoolStage: schoolStage,
                teacherEmail: teacherEmail,
                remoteStudentId: remoteStudentId,
                remoteAuthUserId: remoteAuthUserId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentsTable, Student>(table),
                  $$StudentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                studentPetsRefs = false,
                emotionRecordsRefs = false,
                gameResultsRefs = false,
                studentAccessoriesRefs = false,
                studentBackgroundsRefs = false,
                studentSettingsRefs = false,
                studentProgressRefs = false,
                syncQueueRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (studentPetsRefs) db.studentPets,
                    if (emotionRecordsRefs) db.emotionRecords,
                    if (gameResultsRefs) db.gameResults,
                    if (studentAccessoriesRefs) db.studentAccessories,
                    if (studentBackgroundsRefs) db.studentBackgrounds,
                    if (studentSettingsRefs) db.studentSettings,
                    if (studentProgressRefs) db.studentProgress,
                    if (syncQueueRefs) db.syncQueue,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (studentPetsRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          StudentPet,
                          $StudentPetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._studentPetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).studentPetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (emotionRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          EmotionRecord,
                          $EmotionRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._emotionRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).emotionRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (gameResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          GameResult,
                          $GameResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._gameResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).gameResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (studentAccessoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          StudentAccessory,
                          $StudentAccessoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._studentAccessoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).studentAccessoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (studentBackgroundsRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          StudentBackground,
                          $StudentBackgroundsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._studentBackgroundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).studentBackgroundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (studentSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          StudentSetting,
                          $StudentSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._studentSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).studentSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (studentProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          StudentProgressData,
                          $StudentProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._studentProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).studentProgressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (syncQueueRefs)
                        await $_getPrefetchedDataByColumns<
                          Student,
                          $StudentsTable,
                          SyncQueueData,
                          $SyncQueueTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableReferences
                              ._syncQueueRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableReferences(
                                db,
                                table,
                                p0,
                              ).syncQueueRefs,
                          currentColumn: 'id',
                          referencedColumn: 'local_student_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StudentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentsTable,
      Student,
      $$StudentsTableFilterComposer,
      $$StudentsTableOrderingComposer,
      $$StudentsTableAnnotationComposer,
      $$StudentsTableCreateCompanionBuilder,
      $$StudentsTableUpdateCompanionBuilder,
      (Student, $$StudentsTableReferences),
      Student,
      PrefetchHooks Function({
        bool studentPetsRefs,
        bool emotionRecordsRefs,
        bool gameResultsRefs,
        bool studentAccessoriesRefs,
        bool studentBackgroundsRefs,
        bool studentSettingsRefs,
        bool studentProgressRefs,
        bool syncQueueRefs,
      })
    >;
typedef $$PetsTableCreateCompanionBuilder = PetsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> description,
  Value<String?> sadImage,
  Value<String?> normalImage,
  Value<String?> happyImage,
  Value<String?> selectionImage,
  Value<bool> isAvailable,
});
typedef $$PetsTableUpdateCompanionBuilder = PetsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String?> sadImage,
  Value<String?> normalImage,
  Value<String?> happyImage,
  Value<String?> selectionImage,
  Value<bool> isAvailable,
});

final class $$PetsTableReferences
    extends BaseReferences<_$AppDatabase, $PetsTable, Pet> {
  $$PetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StudentPetsTable, List<StudentPet>>
  _studentPetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentPets,
    aliasName: 'pets__id__student_pets__pet_id',
  );

  $$StudentPetsTableProcessedTableManager get studentPetsRefs {
    final manager = $$StudentPetsTableTableManager(
      $_db,
      $_db.studentPets,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_studentPetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PetsTableFilterComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sadImage => $composableBuilder(
    column: $table.sadImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalImage => $composableBuilder(
    column: $table.normalImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get happyImage => $composableBuilder(
    column: $table.happyImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectionImage => $composableBuilder(
    column: $table.selectionImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> studentPetsRefs(
    Expression<bool> Function($$StudentPetsTableFilterComposer f) f,
  ) {
    final $$StudentPetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentPets,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentPetsTableFilterComposer(
            $db: $db,
            $table: $db.studentPets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetsTableOrderingComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sadImage => $composableBuilder(
    column: $table.sadImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalImage => $composableBuilder(
    column: $table.normalImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get happyImage => $composableBuilder(
    column: $table.happyImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectionImage => $composableBuilder(
    column: $table.selectionImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sadImage =>
      $composableBuilder(column: $table.sadImage, builder: (column) => column);

  GeneratedColumn<String> get normalImage => $composableBuilder(
    column: $table.normalImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get happyImage => $composableBuilder(
    column: $table.happyImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectionImage => $composableBuilder(
    column: $table.selectionImage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  Expression<T> studentPetsRefs<T extends Object>(
    Expression<T> Function($$StudentPetsTableAnnotationComposer a) f,
  ) {
    final $$StudentPetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentPets,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentPetsTableAnnotationComposer(
            $db: $db,
            $table: $db.studentPets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetsTable,
          Pet,
          $$PetsTableFilterComposer,
          $$PetsTableOrderingComposer,
          $$PetsTableAnnotationComposer,
          $$PetsTableCreateCompanionBuilder,
          $$PetsTableUpdateCompanionBuilder,
          (Pet, $$PetsTableReferences),
          Pet,
          PrefetchHooks Function({bool studentPetsRefs})
        > {
  $$PetsTableTableManager(_$AppDatabase db, $PetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> sadImage = const Value.absent(),
                Value<String?> normalImage = const Value.absent(),
                Value<String?> happyImage = const Value.absent(),
                Value<String?> selectionImage = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => PetsCompanion(
                id: id,
                name: name,
                description: description,
                sadImage: sadImage,
                normalImage: normalImage,
                happyImage: happyImage,
                selectionImage: selectionImage,
                isAvailable: isAvailable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> sadImage = const Value.absent(),
                Value<String?> normalImage = const Value.absent(),
                Value<String?> happyImage = const Value.absent(),
                Value<String?> selectionImage = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => PetsCompanion.insert(
                id: id,
                name: name,
                description: description,
                sadImage: sadImage,
                normalImage: normalImage,
                happyImage: happyImage,
                selectionImage: selectionImage,
                isAvailable: isAvailable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PetsTable, Pet>(table),
                  $$PetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentPetsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (studentPetsRefs) db.studentPets],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (studentPetsRefs)
                    await $_getPrefetchedDataByColumns<
                      Pet,
                      $PetsTable,
                      StudentPet,
                      $StudentPetsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PetsTableReferences
                          ._studentPetsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PetsTableReferences(db, table, p0).studentPetsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'pet_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetsTable,
      Pet,
      $$PetsTableFilterComposer,
      $$PetsTableOrderingComposer,
      $$PetsTableAnnotationComposer,
      $$PetsTableCreateCompanionBuilder,
      $$PetsTableUpdateCompanionBuilder,
      (Pet, $$PetsTableReferences),
      Pet,
      PrefetchHooks Function({bool studentPetsRefs})
    >;
typedef $$StudentPetsTableCreateCompanionBuilder =
    StudentPetsCompanion Function({
      Value<int> id,
      required int studentId,
      required int petId,
      Value<String?> customName,
      Value<int> level,
      Value<int> experience,
      Value<String> mood,
      Value<bool> isSelected,
      Value<DateTime> acquiredAt,
    });
typedef $$StudentPetsTableUpdateCompanionBuilder =
    StudentPetsCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<int> petId,
      Value<String?> customName,
      Value<int> level,
      Value<int> experience,
      Value<String> mood,
      Value<bool> isSelected,
      Value<DateTime> acquiredAt,
    });

final class $$StudentPetsTableReferences
    extends BaseReferences<_$AppDatabase, $StudentPetsTable, StudentPet> {
  $$StudentPetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('student_pets__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('student_pets__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentPetsTableFilterComposer
    extends Composer<_$AppDatabase, $StudentPetsTable> {
  $$StudentPetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentPetsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentPetsTable> {
  $$StudentPetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentPetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentPetsTable> {
  $$StudentPetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentPetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentPetsTable,
          StudentPet,
          $$StudentPetsTableFilterComposer,
          $$StudentPetsTableOrderingComposer,
          $$StudentPetsTableAnnotationComposer,
          $$StudentPetsTableCreateCompanionBuilder,
          $$StudentPetsTableUpdateCompanionBuilder,
          (StudentPet, $$StudentPetsTableReferences),
          StudentPet,
          PrefetchHooks Function({bool studentId, bool petId})
        > {
  $$StudentPetsTableTableManager(_$AppDatabase db, $StudentPetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentPetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentPetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentPetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> experience = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<bool> isSelected = const Value.absent(),
                Value<DateTime> acquiredAt = const Value.absent(),
              }) => StudentPetsCompanion(
                id: id,
                studentId: studentId,
                petId: petId,
                customName: customName,
                level: level,
                experience: experience,
                mood: mood,
                isSelected: isSelected,
                acquiredAt: acquiredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required int petId,
                Value<String?> customName = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> experience = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<bool> isSelected = const Value.absent(),
                Value<DateTime> acquiredAt = const Value.absent(),
              }) => StudentPetsCompanion.insert(
                id: id,
                studentId: studentId,
                petId: petId,
                customName: customName,
                level: level,
                experience: experience,
                mood: mood,
                isSelected: isSelected,
                acquiredAt: acquiredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentPetsTable, StudentPet>(table),
                  $$StudentPetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false, petId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$StudentPetsTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$StudentPetsTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$StudentPetsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$StudentPetsTableReferences
                            ._petIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudentPetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentPetsTable,
      StudentPet,
      $$StudentPetsTableFilterComposer,
      $$StudentPetsTableOrderingComposer,
      $$StudentPetsTableAnnotationComposer,
      $$StudentPetsTableCreateCompanionBuilder,
      $$StudentPetsTableUpdateCompanionBuilder,
      (StudentPet, $$StudentPetsTableReferences),
      StudentPet,
      PrefetchHooks Function({bool studentId, bool petId})
    >;
typedef $$EmotionsTableCreateCompanionBuilder = EmotionsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> description,
  Value<String?> imagePath,
  Value<String?> color,
  required int displayOrder,
});
typedef $$EmotionsTableUpdateCompanionBuilder = EmotionsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String?> imagePath,
  Value<String?> color,
  Value<int> displayOrder,
});

final class $$EmotionsTableReferences
    extends BaseReferences<_$AppDatabase, $EmotionsTable, Emotion> {
  $$EmotionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EmotionRecordsTable, List<EmotionRecord>>
  _emotionRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emotionRecords,
    aliasName: 'emotions__id__emotion_records__emotion_id',
  );

  $$EmotionRecordsTableProcessedTableManager get emotionRecordsRefs {
    final manager = $$EmotionRecordsTableTableManager(
      $_db,
      $_db.emotionRecords,
    ).filter((f) => f.emotionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_emotionRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppPhrasesTable, List<AppPhrase>>
  _appPhrasesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appPhrases,
    aliasName: 'emotions__id__app_phrases__emotion_id',
  );

  $$AppPhrasesTableProcessedTableManager get appPhrasesRefs {
    final manager = $$AppPhrasesTableTableManager(
      $_db,
      $_db.appPhrases,
    ).filter((f) => f.emotionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_appPhrasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EmotionsTableFilterComposer
    extends Composer<_$AppDatabase, $EmotionsTable> {
  $$EmotionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> emotionRecordsRefs(
    Expression<bool> Function($$EmotionRecordsTableFilterComposer f) f,
  ) {
    final $$EmotionRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.emotionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableFilterComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appPhrasesRefs(
    Expression<bool> Function($$AppPhrasesTableFilterComposer f) f,
  ) {
    final $$AppPhrasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appPhrases,
      getReferencedColumn: (t) => t.emotionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppPhrasesTableFilterComposer(
            $db: $db,
            $table: $db.appPhrases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EmotionsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmotionsTable> {
  $$EmotionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmotionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmotionsTable> {
  $$EmotionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  Expression<T> emotionRecordsRefs<T extends Object>(
    Expression<T> Function($$EmotionRecordsTableAnnotationComposer a) f,
  ) {
    final $$EmotionRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.emotionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appPhrasesRefs<T extends Object>(
    Expression<T> Function($$AppPhrasesTableAnnotationComposer a) f,
  ) {
    final $$AppPhrasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appPhrases,
      getReferencedColumn: (t) => t.emotionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppPhrasesTableAnnotationComposer(
            $db: $db,
            $table: $db.appPhrases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EmotionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmotionsTable,
          Emotion,
          $$EmotionsTableFilterComposer,
          $$EmotionsTableOrderingComposer,
          $$EmotionsTableAnnotationComposer,
          $$EmotionsTableCreateCompanionBuilder,
          $$EmotionsTableUpdateCompanionBuilder,
          (Emotion, $$EmotionsTableReferences),
          Emotion,
          PrefetchHooks Function({bool emotionRecordsRefs, bool appPhrasesRefs})
        > {
  $$EmotionsTableTableManager(_$AppDatabase db, $EmotionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmotionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmotionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmotionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => EmotionsCompanion(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                color: color,
                displayOrder: displayOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> color = const Value.absent(),
                required int displayOrder,
              }) => EmotionsCompanion.insert(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                color: color,
                displayOrder: displayOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmotionsTable, Emotion>(table),
                  $$EmotionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({emotionRecordsRefs = false, appPhrasesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (emotionRecordsRefs) db.emotionRecords,
                    if (appPhrasesRefs) db.appPhrases,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (emotionRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Emotion,
                          $EmotionsTable,
                          EmotionRecord,
                          $EmotionRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EmotionsTableReferences
                              ._emotionRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EmotionsTableReferences(
                                db,
                                table,
                                p0,
                              ).emotionRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'emotion_id',
                          typedResults: items,
                        ),
                      if (appPhrasesRefs)
                        await $_getPrefetchedDataByColumns<
                          Emotion,
                          $EmotionsTable,
                          AppPhrase,
                          $AppPhrasesTable
                        >(
                          currentTable: table,
                          referencedTable: $$EmotionsTableReferences
                              ._appPhrasesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EmotionsTableReferences(
                                db,
                                table,
                                p0,
                              ).appPhrasesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'emotion_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EmotionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmotionsTable,
      Emotion,
      $$EmotionsTableFilterComposer,
      $$EmotionsTableOrderingComposer,
      $$EmotionsTableAnnotationComposer,
      $$EmotionsTableCreateCompanionBuilder,
      $$EmotionsTableUpdateCompanionBuilder,
      (Emotion, $$EmotionsTableReferences),
      Emotion,
      PrefetchHooks Function({bool emotionRecordsRefs, bool appPhrasesRefs})
    >;
typedef $$EmotionRecordsTableCreateCompanionBuilder =
    EmotionRecordsCompanion Function({
      Value<int> id,
      required int studentId,
      required int emotionId,
      Value<DateTime> recordDate,
      Value<String?> notes,
      Value<String> stickers,
    });
typedef $$EmotionRecordsTableUpdateCompanionBuilder =
    EmotionRecordsCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<int> emotionId,
      Value<DateTime> recordDate,
      Value<String?> notes,
      Value<String> stickers,
    });

final class $$EmotionRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $EmotionRecordsTable, EmotionRecord> {
  $$EmotionRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('emotion_records__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EmotionsTable _emotionIdTable(_$AppDatabase db) =>
      db.emotions.createAlias('emotion_records__emotion_id__emotions__id');

  $$EmotionsTableProcessedTableManager get emotionId {
    final $_column = $_itemColumn<int>('emotion_id')!;

    final manager = $$EmotionsTableTableManager(
      $_db,
      $_db.emotions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_emotionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EmotionAnswersTable, List<EmotionAnswer>>
  _emotionAnswersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emotionAnswers,
    aliasName: 'emotion_records__id__emotion_answers__emotion_record_id',
  );

  $$EmotionAnswersTableProcessedTableManager get emotionAnswersRefs {
    final manager = $$EmotionAnswersTableTableManager(
      $_db,
      $_db.emotionAnswers,
    ).filter((f) => f.emotionRecordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_emotionAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EmotionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $EmotionRecordsTable> {
  $$EmotionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordDate => $composableBuilder(
    column: $table.recordDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stickers => $composableBuilder(
    column: $table.stickers,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EmotionsTableFilterComposer get emotionId {
    final $$EmotionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionId,
      referencedTable: $db.emotions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionsTableFilterComposer(
            $db: $db,
            $table: $db.emotions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> emotionAnswersRefs(
    Expression<bool> Function($$EmotionAnswersTableFilterComposer f) f,
  ) {
    final $$EmotionAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emotionAnswers,
      getReferencedColumn: (t) => t.emotionRecordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionAnswersTableFilterComposer(
            $db: $db,
            $table: $db.emotionAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EmotionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmotionRecordsTable> {
  $$EmotionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordDate => $composableBuilder(
    column: $table.recordDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stickers => $composableBuilder(
    column: $table.stickers,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EmotionsTableOrderingComposer get emotionId {
    final $$EmotionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionId,
      referencedTable: $db.emotions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionsTableOrderingComposer(
            $db: $db,
            $table: $db.emotions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmotionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmotionRecordsTable> {
  $$EmotionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordDate => $composableBuilder(
    column: $table.recordDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get stickers =>
      $composableBuilder(column: $table.stickers, builder: (column) => column);

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EmotionsTableAnnotationComposer get emotionId {
    final $$EmotionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionId,
      referencedTable: $db.emotions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionsTableAnnotationComposer(
            $db: $db,
            $table: $db.emotions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> emotionAnswersRefs<T extends Object>(
    Expression<T> Function($$EmotionAnswersTableAnnotationComposer a) f,
  ) {
    final $$EmotionAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emotionAnswers,
      getReferencedColumn: (t) => t.emotionRecordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.emotionAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EmotionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmotionRecordsTable,
          EmotionRecord,
          $$EmotionRecordsTableFilterComposer,
          $$EmotionRecordsTableOrderingComposer,
          $$EmotionRecordsTableAnnotationComposer,
          $$EmotionRecordsTableCreateCompanionBuilder,
          $$EmotionRecordsTableUpdateCompanionBuilder,
          (EmotionRecord, $$EmotionRecordsTableReferences),
          EmotionRecord,
          PrefetchHooks Function({
            bool studentId,
            bool emotionId,
            bool emotionAnswersRefs,
          })
        > {
  $$EmotionRecordsTableTableManager(
    _$AppDatabase db,
    $EmotionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmotionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmotionRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmotionRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> emotionId = const Value.absent(),
                Value<DateTime> recordDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> stickers = const Value.absent(),
              }) => EmotionRecordsCompanion(
                id: id,
                studentId: studentId,
                emotionId: emotionId,
                recordDate: recordDate,
                notes: notes,
                stickers: stickers,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required int emotionId,
                Value<DateTime> recordDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> stickers = const Value.absent(),
              }) => EmotionRecordsCompanion.insert(
                id: id,
                studentId: studentId,
                emotionId: emotionId,
                recordDate: recordDate,
                notes: notes,
                stickers: stickers,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmotionRecordsTable, EmotionRecord>(table),
                  $$EmotionRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                studentId = false,
                emotionId = false,
                emotionAnswersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (emotionAnswersRefs) db.emotionAnswers,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (studentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.studentId,
                            referencedTable: $$EmotionRecordsTableReferences
                                ._studentIdTable(db),
                            referencedColumn: $$EmotionRecordsTableReferences
                                ._studentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (emotionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.emotionId,
                            referencedTable: $$EmotionRecordsTableReferences
                                ._emotionIdTable(db),
                            referencedColumn: $$EmotionRecordsTableReferences
                                ._emotionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (emotionAnswersRefs)
                        await $_getPrefetchedDataByColumns<
                          EmotionRecord,
                          $EmotionRecordsTable,
                          EmotionAnswer,
                          $EmotionAnswersTable
                        >(
                          currentTable: table,
                          referencedTable: $$EmotionRecordsTableReferences
                              ._emotionAnswersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EmotionRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).emotionAnswersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'emotion_record_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EmotionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmotionRecordsTable,
      EmotionRecord,
      $$EmotionRecordsTableFilterComposer,
      $$EmotionRecordsTableOrderingComposer,
      $$EmotionRecordsTableAnnotationComposer,
      $$EmotionRecordsTableCreateCompanionBuilder,
      $$EmotionRecordsTableUpdateCompanionBuilder,
      (EmotionRecord, $$EmotionRecordsTableReferences),
      EmotionRecord,
      PrefetchHooks Function({
        bool studentId,
        bool emotionId,
        bool emotionAnswersRefs,
      })
    >;
typedef $$EmotionAnswersTableCreateCompanionBuilder =
    EmotionAnswersCompanion Function({
      Value<int> id,
      required int emotionRecordId,
      required String question,
      required String answer,
      required int answerOrder,
    });
typedef $$EmotionAnswersTableUpdateCompanionBuilder =
    EmotionAnswersCompanion Function({
      Value<int> id,
      Value<int> emotionRecordId,
      Value<String> question,
      Value<String> answer,
      Value<int> answerOrder,
    });

final class $$EmotionAnswersTableReferences
    extends BaseReferences<_$AppDatabase, $EmotionAnswersTable, EmotionAnswer> {
  $$EmotionAnswersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EmotionRecordsTable _emotionRecordIdTable(_$AppDatabase db) => db
      .emotionRecords
      .createAlias('emotion_answers__emotion_record_id__emotion_records__id');

  $$EmotionRecordsTableProcessedTableManager get emotionRecordId {
    final $_column = $_itemColumn<int>('emotion_record_id')!;

    final manager = $$EmotionRecordsTableTableManager(
      $_db,
      $_db.emotionRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_emotionRecordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EmotionAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $EmotionAnswersTable> {
  $$EmotionAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answerOrder => $composableBuilder(
    column: $table.answerOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$EmotionRecordsTableFilterComposer get emotionRecordId {
    final $$EmotionRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionRecordId,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableFilterComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmotionAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $EmotionAnswersTable> {
  $$EmotionAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answerOrder => $composableBuilder(
    column: $table.answerOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$EmotionRecordsTableOrderingComposer get emotionRecordId {
    final $$EmotionRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionRecordId,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmotionAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmotionAnswersTable> {
  $$EmotionAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<int> get answerOrder => $composableBuilder(
    column: $table.answerOrder,
    builder: (column) => column,
  );

  $$EmotionRecordsTableAnnotationComposer get emotionRecordId {
    final $$EmotionRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionRecordId,
      referencedTable: $db.emotionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.emotionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmotionAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmotionAnswersTable,
          EmotionAnswer,
          $$EmotionAnswersTableFilterComposer,
          $$EmotionAnswersTableOrderingComposer,
          $$EmotionAnswersTableAnnotationComposer,
          $$EmotionAnswersTableCreateCompanionBuilder,
          $$EmotionAnswersTableUpdateCompanionBuilder,
          (EmotionAnswer, $$EmotionAnswersTableReferences),
          EmotionAnswer,
          PrefetchHooks Function({bool emotionRecordId})
        > {
  $$EmotionAnswersTableTableManager(
    _$AppDatabase db,
    $EmotionAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmotionAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmotionAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmotionAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> emotionRecordId = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<int> answerOrder = const Value.absent(),
              }) => EmotionAnswersCompanion(
                id: id,
                emotionRecordId: emotionRecordId,
                question: question,
                answer: answer,
                answerOrder: answerOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int emotionRecordId,
                required String question,
                required String answer,
                required int answerOrder,
              }) => EmotionAnswersCompanion.insert(
                id: id,
                emotionRecordId: emotionRecordId,
                question: question,
                answer: answer,
                answerOrder: answerOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmotionAnswersTable, EmotionAnswer>(table),
                  $$EmotionAnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({emotionRecordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (emotionRecordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.emotionRecordId,
                        referencedTable: $$EmotionAnswersTableReferences
                            ._emotionRecordIdTable(db),
                        referencedColumn: $$EmotionAnswersTableReferences
                            ._emotionRecordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EmotionAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmotionAnswersTable,
      EmotionAnswer,
      $$EmotionAnswersTableFilterComposer,
      $$EmotionAnswersTableOrderingComposer,
      $$EmotionAnswersTableAnnotationComposer,
      $$EmotionAnswersTableCreateCompanionBuilder,
      $$EmotionAnswersTableUpdateCompanionBuilder,
      (EmotionAnswer, $$EmotionAnswersTableReferences),
      EmotionAnswer,
      PrefetchHooks Function({bool emotionRecordId})
    >;
typedef $$GamesTableCreateCompanionBuilder = GamesCompanion Function({
  Value<int> id,
  required String name,
  Value<String> description,
  Value<String?> imagePath,
  Value<bool> isAvailable,
});
typedef $$GamesTableUpdateCompanionBuilder = GamesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String?> imagePath,
  Value<bool> isAvailable,
});

final class $$GamesTableReferences
    extends BaseReferences<_$AppDatabase, $GamesTable, Game> {
  $$GamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GameResultsTable, List<GameResult>>
  _gameResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.gameResults,
    aliasName: 'games__id__game_results__game_id',
  );

  $$GameResultsTableProcessedTableManager get gameResultsRefs {
    final manager = $$GameResultsTableTableManager(
      $_db,
      $_db.gameResults,
    ).filter((f) => f.gameId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_gameResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GamesTableFilterComposer extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> gameResultsRefs(
    Expression<bool> Function($$GameResultsTableFilterComposer f) f,
  ) {
    final $$GameResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gameResults,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameResultsTableFilterComposer(
            $db: $db,
            $table: $db.gameResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableOrderingComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  Expression<T> gameResultsRefs<T extends Object>(
    Expression<T> Function($$GameResultsTableAnnotationComposer a) f,
  ) {
    final $$GameResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gameResults,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GameResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.gameResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GamesTable,
          Game,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (Game, $$GamesTableReferences),
          Game,
          PrefetchHooks Function({bool gameResultsRefs})
        > {
  $$GamesTableTableManager(_$AppDatabase db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => GamesCompanion(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                isAvailable: isAvailable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => GamesCompanion.insert(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                isAvailable: isAvailable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GamesTable, Game>(table),
                  $$GamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameResultsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (gameResultsRefs) db.gameResults],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (gameResultsRefs)
                    await $_getPrefetchedDataByColumns<
                      Game,
                      $GamesTable,
                      GameResult,
                      $GameResultsTable
                    >(
                      currentTable: table,
                      referencedTable: $$GamesTableReferences
                          ._gameResultsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$GamesTableReferences(db, table, p0).gameResultsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'game_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GamesTable,
      Game,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (Game, $$GamesTableReferences),
      Game,
      PrefetchHooks Function({bool gameResultsRefs})
    >;
typedef $$GameResultsTableCreateCompanionBuilder =
    GameResultsCompanion Function({
      Value<int> id,
      required int studentId,
      required int gameId,
      Value<int?> score,
      Value<String?> resultData,
      Value<int> starsEarned,
      Value<int> experienceEarned,
      Value<DateTime> completedAt,
    });
typedef $$GameResultsTableUpdateCompanionBuilder =
    GameResultsCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<int> gameId,
      Value<int?> score,
      Value<String?> resultData,
      Value<int> starsEarned,
      Value<int> experienceEarned,
      Value<DateTime> completedAt,
    });

final class $$GameResultsTableReferences
    extends BaseReferences<_$AppDatabase, $GameResultsTable, GameResult> {
  $$GameResultsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('game_results__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GamesTable _gameIdTable(_$AppDatabase db) =>
      db.games.createAlias('game_results__game_id__games__id');

  $$GamesTableProcessedTableManager get gameId {
    final $_column = $_itemColumn<int>('game_id')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GameResultsTableFilterComposer
    extends Composer<_$AppDatabase, $GameResultsTable> {
  $$GameResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultData => $composableBuilder(
    column: $table.resultData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get experienceEarned => $composableBuilder(
    column: $table.experienceEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GamesTableFilterComposer get gameId {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GameResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameResultsTable> {
  $$GameResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultData => $composableBuilder(
    column: $table.resultData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get experienceEarned => $composableBuilder(
    column: $table.experienceEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GamesTableOrderingComposer get gameId {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GameResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameResultsTable> {
  $$GameResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get resultData => $composableBuilder(
    column: $table.resultData,
    builder: (column) => column,
  );

  GeneratedColumn<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get experienceEarned => $composableBuilder(
    column: $table.experienceEarned,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GamesTableAnnotationComposer get gameId {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GameResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameResultsTable,
          GameResult,
          $$GameResultsTableFilterComposer,
          $$GameResultsTableOrderingComposer,
          $$GameResultsTableAnnotationComposer,
          $$GameResultsTableCreateCompanionBuilder,
          $$GameResultsTableUpdateCompanionBuilder,
          (GameResult, $$GameResultsTableReferences),
          GameResult,
          PrefetchHooks Function({bool studentId, bool gameId})
        > {
  $$GameResultsTableTableManager(_$AppDatabase db, $GameResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> gameId = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<String?> resultData = const Value.absent(),
                Value<int> starsEarned = const Value.absent(),
                Value<int> experienceEarned = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
              }) => GameResultsCompanion(
                id: id,
                studentId: studentId,
                gameId: gameId,
                score: score,
                resultData: resultData,
                starsEarned: starsEarned,
                experienceEarned: experienceEarned,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required int gameId,
                Value<int?> score = const Value.absent(),
                Value<String?> resultData = const Value.absent(),
                Value<int> starsEarned = const Value.absent(),
                Value<int> experienceEarned = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
              }) => GameResultsCompanion.insert(
                id: id,
                studentId: studentId,
                gameId: gameId,
                score: score,
                resultData: resultData,
                starsEarned: starsEarned,
                experienceEarned: experienceEarned,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameResultsTable, GameResult>(table),
                  $$GameResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false, gameId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$GameResultsTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$GameResultsTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (gameId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameId,
                        referencedTable: $$GameResultsTableReferences
                            ._gameIdTable(db),
                        referencedColumn: $$GameResultsTableReferences
                            ._gameIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GameResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameResultsTable,
      GameResult,
      $$GameResultsTableFilterComposer,
      $$GameResultsTableOrderingComposer,
      $$GameResultsTableAnnotationComposer,
      $$GameResultsTableCreateCompanionBuilder,
      $$GameResultsTableUpdateCompanionBuilder,
      (GameResult, $$GameResultsTableReferences),
      GameResult,
      PrefetchHooks Function({bool studentId, bool gameId})
    >;
typedef $$AccessoriesTableCreateCompanionBuilder =
    AccessoriesCompanion Function({
      Value<int> id,
      required String name,
      Value<String> description,
      Value<String?> imagePath,
      required String category,
      Value<int> price,
      Value<bool> isAvailable,
    });
typedef $$AccessoriesTableUpdateCompanionBuilder =
    AccessoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String?> imagePath,
      Value<String> category,
      Value<int> price,
      Value<bool> isAvailable,
    });

final class $$AccessoriesTableReferences
    extends BaseReferences<_$AppDatabase, $AccessoriesTable, Accessory> {
  $$AccessoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StudentAccessoriesTable, List<StudentAccessory>>
  _studentAccessoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.studentAccessories,
        aliasName: 'accessories__id__student_accessories__accessory_id',
      );

  $$StudentAccessoriesTableProcessedTableManager get studentAccessoriesRefs {
    final manager = $$StudentAccessoriesTableTableManager(
      $_db,
      $_db.studentAccessories,
    ).filter((f) => f.accessoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studentAccessoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccessoriesTableFilterComposer
    extends Composer<_$AppDatabase, $AccessoriesTable> {
  $$AccessoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> studentAccessoriesRefs(
    Expression<bool> Function($$StudentAccessoriesTableFilterComposer f) f,
  ) {
    final $$StudentAccessoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentAccessories,
      getReferencedColumn: (t) => t.accessoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentAccessoriesTableFilterComposer(
            $db: $db,
            $table: $db.studentAccessories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccessoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AccessoriesTable> {
  $$AccessoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccessoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccessoriesTable> {
  $$AccessoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  Expression<T> studentAccessoriesRefs<T extends Object>(
    Expression<T> Function($$StudentAccessoriesTableAnnotationComposer a) f,
  ) {
    final $$StudentAccessoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentAccessories,
          getReferencedColumn: (t) => t.accessoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentAccessoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.studentAccessories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccessoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccessoriesTable,
          Accessory,
          $$AccessoriesTableFilterComposer,
          $$AccessoriesTableOrderingComposer,
          $$AccessoriesTableAnnotationComposer,
          $$AccessoriesTableCreateCompanionBuilder,
          $$AccessoriesTableUpdateCompanionBuilder,
          (Accessory, $$AccessoriesTableReferences),
          Accessory,
          PrefetchHooks Function({bool studentAccessoriesRefs})
        > {
  $$AccessoriesTableTableManager(_$AppDatabase db, $AccessoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccessoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccessoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccessoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => AccessoriesCompanion(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                category: category,
                price: price,
                isAvailable: isAvailable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                required String category,
                Value<int> price = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => AccessoriesCompanion.insert(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                category: category,
                price: price,
                isAvailable: isAvailable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccessoriesTable, Accessory>(table),
                  $$AccessoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentAccessoriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (studentAccessoriesRefs) db.studentAccessories,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (studentAccessoriesRefs)
                    await $_getPrefetchedDataByColumns<
                      Accessory,
                      $AccessoriesTable,
                      StudentAccessory,
                      $StudentAccessoriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$AccessoriesTableReferences
                          ._studentAccessoriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AccessoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).studentAccessoriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'accessory_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AccessoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccessoriesTable,
      Accessory,
      $$AccessoriesTableFilterComposer,
      $$AccessoriesTableOrderingComposer,
      $$AccessoriesTableAnnotationComposer,
      $$AccessoriesTableCreateCompanionBuilder,
      $$AccessoriesTableUpdateCompanionBuilder,
      (Accessory, $$AccessoriesTableReferences),
      Accessory,
      PrefetchHooks Function({bool studentAccessoriesRefs})
    >;
typedef $$StudentAccessoriesTableCreateCompanionBuilder =
    StudentAccessoriesCompanion Function({
      Value<int> id,
      required int studentId,
      required int accessoryId,
      Value<bool> isEquipped,
      Value<DateTime> purchasedAt,
    });
typedef $$StudentAccessoriesTableUpdateCompanionBuilder =
    StudentAccessoriesCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<int> accessoryId,
      Value<bool> isEquipped,
      Value<DateTime> purchasedAt,
    });

final class $$StudentAccessoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StudentAccessoriesTable,
          StudentAccessory
        > {
  $$StudentAccessoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('student_accessories__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccessoriesTable _accessoryIdTable(_$AppDatabase db) => db.accessories
      .createAlias('student_accessories__accessory_id__accessories__id');

  $$AccessoriesTableProcessedTableManager get accessoryId {
    final $_column = $_itemColumn<int>('accessory_id')!;

    final manager = $$AccessoriesTableTableManager(
      $_db,
      $_db.accessories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accessoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentAccessoriesTableFilterComposer
    extends Composer<_$AppDatabase, $StudentAccessoriesTable> {
  $$StudentAccessoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEquipped => $composableBuilder(
    column: $table.isEquipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccessoriesTableFilterComposer get accessoryId {
    final $$AccessoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accessoryId,
      referencedTable: $db.accessories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccessoriesTableFilterComposer(
            $db: $db,
            $table: $db.accessories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentAccessoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentAccessoriesTable> {
  $$StudentAccessoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEquipped => $composableBuilder(
    column: $table.isEquipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccessoriesTableOrderingComposer get accessoryId {
    final $$AccessoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accessoryId,
      referencedTable: $db.accessories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccessoriesTableOrderingComposer(
            $db: $db,
            $table: $db.accessories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentAccessoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentAccessoriesTable> {
  $$StudentAccessoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isEquipped => $composableBuilder(
    column: $table.isEquipped,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccessoriesTableAnnotationComposer get accessoryId {
    final $$AccessoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accessoryId,
      referencedTable: $db.accessories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccessoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.accessories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentAccessoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentAccessoriesTable,
          StudentAccessory,
          $$StudentAccessoriesTableFilterComposer,
          $$StudentAccessoriesTableOrderingComposer,
          $$StudentAccessoriesTableAnnotationComposer,
          $$StudentAccessoriesTableCreateCompanionBuilder,
          $$StudentAccessoriesTableUpdateCompanionBuilder,
          (StudentAccessory, $$StudentAccessoriesTableReferences),
          StudentAccessory,
          PrefetchHooks Function({bool studentId, bool accessoryId})
        > {
  $$StudentAccessoriesTableTableManager(
    _$AppDatabase db,
    $StudentAccessoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentAccessoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentAccessoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentAccessoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> accessoryId = const Value.absent(),
                Value<bool> isEquipped = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
              }) => StudentAccessoriesCompanion(
                id: id,
                studentId: studentId,
                accessoryId: accessoryId,
                isEquipped: isEquipped,
                purchasedAt: purchasedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required int accessoryId,
                Value<bool> isEquipped = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
              }) => StudentAccessoriesCompanion.insert(
                id: id,
                studentId: studentId,
                accessoryId: accessoryId,
                isEquipped: isEquipped,
                purchasedAt: purchasedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentAccessoriesTable, StudentAccessory>(
                    table,
                  ),
                  $$StudentAccessoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false, accessoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$StudentAccessoriesTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$StudentAccessoriesTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (accessoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accessoryId,
                        referencedTable: $$StudentAccessoriesTableReferences
                            ._accessoryIdTable(db),
                        referencedColumn: $$StudentAccessoriesTableReferences
                            ._accessoryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudentAccessoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentAccessoriesTable,
      StudentAccessory,
      $$StudentAccessoriesTableFilterComposer,
      $$StudentAccessoriesTableOrderingComposer,
      $$StudentAccessoriesTableAnnotationComposer,
      $$StudentAccessoriesTableCreateCompanionBuilder,
      $$StudentAccessoriesTableUpdateCompanionBuilder,
      (StudentAccessory, $$StudentAccessoriesTableReferences),
      StudentAccessory,
      PrefetchHooks Function({bool studentId, bool accessoryId})
    >;
typedef $$BackgroundsTableCreateCompanionBuilder =
    BackgroundsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> description,
      Value<String?> imagePath,
      Value<int> price,
      Value<bool> isAvailable,
    });
typedef $$BackgroundsTableUpdateCompanionBuilder =
    BackgroundsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String?> imagePath,
      Value<int> price,
      Value<bool> isAvailable,
    });

final class $$BackgroundsTableReferences
    extends BaseReferences<_$AppDatabase, $BackgroundsTable, Background> {
  $$BackgroundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StudentBackgroundsTable, List<StudentBackground>>
  _studentBackgroundsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.studentBackgrounds,
        aliasName: 'backgrounds__id__student_backgrounds__background_id',
      );

  $$StudentBackgroundsTableProcessedTableManager get studentBackgroundsRefs {
    final manager = $$StudentBackgroundsTableTableManager(
      $_db,
      $_db.studentBackgrounds,
    ).filter((f) => f.backgroundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studentBackgroundsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BackgroundsTableFilterComposer
    extends Composer<_$AppDatabase, $BackgroundsTable> {
  $$BackgroundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> studentBackgroundsRefs(
    Expression<bool> Function($$StudentBackgroundsTableFilterComposer f) f,
  ) {
    final $$StudentBackgroundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentBackgrounds,
      getReferencedColumn: (t) => t.backgroundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentBackgroundsTableFilterComposer(
            $db: $db,
            $table: $db.studentBackgrounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BackgroundsTableOrderingComposer
    extends Composer<_$AppDatabase, $BackgroundsTable> {
  $$BackgroundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BackgroundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BackgroundsTable> {
  $$BackgroundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  Expression<T> studentBackgroundsRefs<T extends Object>(
    Expression<T> Function($$StudentBackgroundsTableAnnotationComposer a) f,
  ) {
    final $$StudentBackgroundsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentBackgrounds,
          getReferencedColumn: (t) => t.backgroundId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentBackgroundsTableAnnotationComposer(
                $db: $db,
                $table: $db.studentBackgrounds,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BackgroundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BackgroundsTable,
          Background,
          $$BackgroundsTableFilterComposer,
          $$BackgroundsTableOrderingComposer,
          $$BackgroundsTableAnnotationComposer,
          $$BackgroundsTableCreateCompanionBuilder,
          $$BackgroundsTableUpdateCompanionBuilder,
          (Background, $$BackgroundsTableReferences),
          Background,
          PrefetchHooks Function({bool studentBackgroundsRefs})
        > {
  $$BackgroundsTableTableManager(_$AppDatabase db, $BackgroundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BackgroundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BackgroundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BackgroundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => BackgroundsCompanion(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                price: price,
                isAvailable: isAvailable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
              }) => BackgroundsCompanion.insert(
                id: id,
                name: name,
                description: description,
                imagePath: imagePath,
                price: price,
                isAvailable: isAvailable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BackgroundsTable, Background>(table),
                  $$BackgroundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentBackgroundsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (studentBackgroundsRefs) db.studentBackgrounds,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (studentBackgroundsRefs)
                    await $_getPrefetchedDataByColumns<
                      Background,
                      $BackgroundsTable,
                      StudentBackground,
                      $StudentBackgroundsTable
                    >(
                      currentTable: table,
                      referencedTable: $$BackgroundsTableReferences
                          ._studentBackgroundsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BackgroundsTableReferences(
                            db,
                            table,
                            p0,
                          ).studentBackgroundsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'background_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BackgroundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BackgroundsTable,
      Background,
      $$BackgroundsTableFilterComposer,
      $$BackgroundsTableOrderingComposer,
      $$BackgroundsTableAnnotationComposer,
      $$BackgroundsTableCreateCompanionBuilder,
      $$BackgroundsTableUpdateCompanionBuilder,
      (Background, $$BackgroundsTableReferences),
      Background,
      PrefetchHooks Function({bool studentBackgroundsRefs})
    >;
typedef $$StudentBackgroundsTableCreateCompanionBuilder =
    StudentBackgroundsCompanion Function({
      Value<int> id,
      required int studentId,
      required int backgroundId,
      Value<bool> isSelected,
      Value<DateTime> purchasedAt,
    });
typedef $$StudentBackgroundsTableUpdateCompanionBuilder =
    StudentBackgroundsCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<int> backgroundId,
      Value<bool> isSelected,
      Value<DateTime> purchasedAt,
    });

final class $$StudentBackgroundsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StudentBackgroundsTable,
          StudentBackground
        > {
  $$StudentBackgroundsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('student_backgrounds__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BackgroundsTable _backgroundIdTable(_$AppDatabase db) => db
      .backgrounds
      .createAlias('student_backgrounds__background_id__backgrounds__id');

  $$BackgroundsTableProcessedTableManager get backgroundId {
    final $_column = $_itemColumn<int>('background_id')!;

    final manager = $$BackgroundsTableTableManager(
      $_db,
      $_db.backgrounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_backgroundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentBackgroundsTableFilterComposer
    extends Composer<_$AppDatabase, $StudentBackgroundsTable> {
  $$StudentBackgroundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BackgroundsTableFilterComposer get backgroundId {
    final $$BackgroundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.backgroundId,
      referencedTable: $db.backgrounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BackgroundsTableFilterComposer(
            $db: $db,
            $table: $db.backgrounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentBackgroundsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentBackgroundsTable> {
  $$StudentBackgroundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BackgroundsTableOrderingComposer get backgroundId {
    final $$BackgroundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.backgroundId,
      referencedTable: $db.backgrounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BackgroundsTableOrderingComposer(
            $db: $db,
            $table: $db.backgrounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentBackgroundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentBackgroundsTable> {
  $$StudentBackgroundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BackgroundsTableAnnotationComposer get backgroundId {
    final $$BackgroundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.backgroundId,
      referencedTable: $db.backgrounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BackgroundsTableAnnotationComposer(
            $db: $db,
            $table: $db.backgrounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentBackgroundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentBackgroundsTable,
          StudentBackground,
          $$StudentBackgroundsTableFilterComposer,
          $$StudentBackgroundsTableOrderingComposer,
          $$StudentBackgroundsTableAnnotationComposer,
          $$StudentBackgroundsTableCreateCompanionBuilder,
          $$StudentBackgroundsTableUpdateCompanionBuilder,
          (StudentBackground, $$StudentBackgroundsTableReferences),
          StudentBackground,
          PrefetchHooks Function({bool studentId, bool backgroundId})
        > {
  $$StudentBackgroundsTableTableManager(
    _$AppDatabase db,
    $StudentBackgroundsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentBackgroundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentBackgroundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentBackgroundsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> backgroundId = const Value.absent(),
                Value<bool> isSelected = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
              }) => StudentBackgroundsCompanion(
                id: id,
                studentId: studentId,
                backgroundId: backgroundId,
                isSelected: isSelected,
                purchasedAt: purchasedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required int backgroundId,
                Value<bool> isSelected = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
              }) => StudentBackgroundsCompanion.insert(
                id: id,
                studentId: studentId,
                backgroundId: backgroundId,
                isSelected: isSelected,
                purchasedAt: purchasedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentBackgroundsTable, StudentBackground>(
                    table,
                  ),
                  $$StudentBackgroundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false, backgroundId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$StudentBackgroundsTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$StudentBackgroundsTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (backgroundId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.backgroundId,
                        referencedTable: $$StudentBackgroundsTableReferences
                            ._backgroundIdTable(db),
                        referencedColumn: $$StudentBackgroundsTableReferences
                            ._backgroundIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudentBackgroundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentBackgroundsTable,
      StudentBackground,
      $$StudentBackgroundsTableFilterComposer,
      $$StudentBackgroundsTableOrderingComposer,
      $$StudentBackgroundsTableAnnotationComposer,
      $$StudentBackgroundsTableCreateCompanionBuilder,
      $$StudentBackgroundsTableUpdateCompanionBuilder,
      (StudentBackground, $$StudentBackgroundsTableReferences),
      StudentBackground,
      PrefetchHooks Function({bool studentId, bool backgroundId})
    >;
typedef $$StudentSettingsTableCreateCompanionBuilder =
    StudentSettingsCompanion Function({
      Value<int> id,
      required int studentId,
      Value<bool> soundEnabled,
      Value<bool> musicEnabled,
      Value<int> textSize,
      Value<bool> animationsEnabled,
      Value<bool> highContrast,
    });
typedef $$StudentSettingsTableUpdateCompanionBuilder =
    StudentSettingsCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<bool> soundEnabled,
      Value<bool> musicEnabled,
      Value<int> textSize,
      Value<bool> animationsEnabled,
      Value<bool> highContrast,
    });

final class $$StudentSettingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $StudentSettingsTable, StudentSetting> {
  $$StudentSettingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('student_settings__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $StudentSettingsTable> {
  $$StudentSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get musicEnabled => $composableBuilder(
    column: $table.musicEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get textSize => $composableBuilder(
    column: $table.textSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get animationsEnabled => $composableBuilder(
    column: $table.animationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentSettingsTable> {
  $$StudentSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get musicEnabled => $composableBuilder(
    column: $table.musicEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get textSize => $composableBuilder(
    column: $table.textSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get animationsEnabled => $composableBuilder(
    column: $table.animationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentSettingsTable> {
  $$StudentSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get musicEnabled => $composableBuilder(
    column: $table.musicEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get textSize =>
      $composableBuilder(column: $table.textSize, builder: (column) => column);

  GeneratedColumn<bool> get animationsEnabled => $composableBuilder(
    column: $table.animationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentSettingsTable,
          StudentSetting,
          $$StudentSettingsTableFilterComposer,
          $$StudentSettingsTableOrderingComposer,
          $$StudentSettingsTableAnnotationComposer,
          $$StudentSettingsTableCreateCompanionBuilder,
          $$StudentSettingsTableUpdateCompanionBuilder,
          (StudentSetting, $$StudentSettingsTableReferences),
          StudentSetting,
          PrefetchHooks Function({bool studentId})
        > {
  $$StudentSettingsTableTableManager(
    _$AppDatabase db,
    $StudentSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<bool> soundEnabled = const Value.absent(),
                Value<bool> musicEnabled = const Value.absent(),
                Value<int> textSize = const Value.absent(),
                Value<bool> animationsEnabled = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
              }) => StudentSettingsCompanion(
                id: id,
                studentId: studentId,
                soundEnabled: soundEnabled,
                musicEnabled: musicEnabled,
                textSize: textSize,
                animationsEnabled: animationsEnabled,
                highContrast: highContrast,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                Value<bool> soundEnabled = const Value.absent(),
                Value<bool> musicEnabled = const Value.absent(),
                Value<int> textSize = const Value.absent(),
                Value<bool> animationsEnabled = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
              }) => StudentSettingsCompanion.insert(
                id: id,
                studentId: studentId,
                soundEnabled: soundEnabled,
                musicEnabled: musicEnabled,
                textSize: textSize,
                animationsEnabled: animationsEnabled,
                highContrast: highContrast,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentSettingsTable, StudentSetting>(table),
                  $$StudentSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$StudentSettingsTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$StudentSettingsTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudentSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentSettingsTable,
      StudentSetting,
      $$StudentSettingsTableFilterComposer,
      $$StudentSettingsTableOrderingComposer,
      $$StudentSettingsTableAnnotationComposer,
      $$StudentSettingsTableCreateCompanionBuilder,
      $$StudentSettingsTableUpdateCompanionBuilder,
      (StudentSetting, $$StudentSettingsTableReferences),
      StudentSetting,
      PrefetchHooks Function({bool studentId})
    >;
typedef $$StudentProgressTableCreateCompanionBuilder =
    StudentProgressCompanion Function({
      Value<int> id,
      required int studentId,
      Value<int> stars,
      Value<int> totalExperience,
      Value<DateTime> updatedAt,
      Value<int> lifetimeStars,
      Value<int> wellbeing,
      Value<int?> currentEmotionIndex,
      Value<String> mascotMood,
      Value<String?> rouletteDate,
      Value<String> completedGameIds,
      Value<String> unlockedEmotionIndices,
    });
typedef $$StudentProgressTableUpdateCompanionBuilder =
    StudentProgressCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<int> stars,
      Value<int> totalExperience,
      Value<DateTime> updatedAt,
      Value<int> lifetimeStars,
      Value<int> wellbeing,
      Value<int?> currentEmotionIndex,
      Value<String> mascotMood,
      Value<String?> rouletteDate,
      Value<String> completedGameIds,
      Value<String> unlockedEmotionIndices,
    });

final class $$StudentProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StudentProgressTable,
          StudentProgressData
        > {
  $$StudentProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTable _studentIdTable(_$AppDatabase db) =>
      db.students.createAlias('student_progress__student_id__students__id');

  $$StudentsTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentProgressTableFilterComposer
    extends Composer<_$AppDatabase, $StudentProgressTable> {
  $$StudentProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalExperience => $composableBuilder(
    column: $table.totalExperience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lifetimeStars => $composableBuilder(
    column: $table.lifetimeStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wellbeing => $composableBuilder(
    column: $table.wellbeing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentEmotionIndex => $composableBuilder(
    column: $table.currentEmotionIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mascotMood => $composableBuilder(
    column: $table.mascotMood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rouletteDate => $composableBuilder(
    column: $table.rouletteDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedGameIds => $composableBuilder(
    column: $table.completedGameIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unlockedEmotionIndices => $composableBuilder(
    column: $table.unlockedEmotionIndices,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get studentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentProgressTable> {
  $$StudentProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalExperience => $composableBuilder(
    column: $table.totalExperience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lifetimeStars => $composableBuilder(
    column: $table.lifetimeStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wellbeing => $composableBuilder(
    column: $table.wellbeing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentEmotionIndex => $composableBuilder(
    column: $table.currentEmotionIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mascotMood => $composableBuilder(
    column: $table.mascotMood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rouletteDate => $composableBuilder(
    column: $table.rouletteDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedGameIds => $composableBuilder(
    column: $table.completedGameIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unlockedEmotionIndices => $composableBuilder(
    column: $table.unlockedEmotionIndices,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get studentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentProgressTable> {
  $$StudentProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<int> get totalExperience => $composableBuilder(
    column: $table.totalExperience,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get lifetimeStars => $composableBuilder(
    column: $table.lifetimeStars,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wellbeing =>
      $composableBuilder(column: $table.wellbeing, builder: (column) => column);

  GeneratedColumn<int> get currentEmotionIndex => $composableBuilder(
    column: $table.currentEmotionIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mascotMood => $composableBuilder(
    column: $table.mascotMood,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rouletteDate => $composableBuilder(
    column: $table.rouletteDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedGameIds => $composableBuilder(
    column: $table.completedGameIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unlockedEmotionIndices => $composableBuilder(
    column: $table.unlockedEmotionIndices,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get studentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentProgressTable,
          StudentProgressData,
          $$StudentProgressTableFilterComposer,
          $$StudentProgressTableOrderingComposer,
          $$StudentProgressTableAnnotationComposer,
          $$StudentProgressTableCreateCompanionBuilder,
          $$StudentProgressTableUpdateCompanionBuilder,
          (StudentProgressData, $$StudentProgressTableReferences),
          StudentProgressData,
          PrefetchHooks Function({bool studentId})
        > {
  $$StudentProgressTableTableManager(
    _$AppDatabase db,
    $StudentProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<int> totalExperience = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> lifetimeStars = const Value.absent(),
                Value<int> wellbeing = const Value.absent(),
                Value<int?> currentEmotionIndex = const Value.absent(),
                Value<String> mascotMood = const Value.absent(),
                Value<String?> rouletteDate = const Value.absent(),
                Value<String> completedGameIds = const Value.absent(),
                Value<String> unlockedEmotionIndices = const Value.absent(),
              }) => StudentProgressCompanion(
                id: id,
                studentId: studentId,
                stars: stars,
                totalExperience: totalExperience,
                updatedAt: updatedAt,
                lifetimeStars: lifetimeStars,
                wellbeing: wellbeing,
                currentEmotionIndex: currentEmotionIndex,
                mascotMood: mascotMood,
                rouletteDate: rouletteDate,
                completedGameIds: completedGameIds,
                unlockedEmotionIndices: unlockedEmotionIndices,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                Value<int> stars = const Value.absent(),
                Value<int> totalExperience = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> lifetimeStars = const Value.absent(),
                Value<int> wellbeing = const Value.absent(),
                Value<int?> currentEmotionIndex = const Value.absent(),
                Value<String> mascotMood = const Value.absent(),
                Value<String?> rouletteDate = const Value.absent(),
                Value<String> completedGameIds = const Value.absent(),
                Value<String> unlockedEmotionIndices = const Value.absent(),
              }) => StudentProgressCompanion.insert(
                id: id,
                studentId: studentId,
                stars: stars,
                totalExperience: totalExperience,
                updatedAt: updatedAt,
                lifetimeStars: lifetimeStars,
                wellbeing: wellbeing,
                currentEmotionIndex: currentEmotionIndex,
                mascotMood: mascotMood,
                rouletteDate: rouletteDate,
                completedGameIds: completedGameIds,
                unlockedEmotionIndices: unlockedEmotionIndices,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentProgressTable, StudentProgressData>(
                    table,
                  ),
                  $$StudentProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$StudentProgressTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$StudentProgressTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudentProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentProgressTable,
      StudentProgressData,
      $$StudentProgressTableFilterComposer,
      $$StudentProgressTableOrderingComposer,
      $$StudentProgressTableAnnotationComposer,
      $$StudentProgressTableCreateCompanionBuilder,
      $$StudentProgressTableUpdateCompanionBuilder,
      (StudentProgressData, $$StudentProgressTableReferences),
      StudentProgressData,
      PrefetchHooks Function({bool studentId})
    >;
typedef $$AppPhrasesTableCreateCompanionBuilder = AppPhrasesCompanion Function({
  Value<int> id,
  required String phraseText,
  required String category,
  Value<int?> emotionId,
  Value<String?> schoolStage,
  Value<String> language,
  Value<bool> isActive,
  Value<int> displayOrder,
});
typedef $$AppPhrasesTableUpdateCompanionBuilder = AppPhrasesCompanion Function({
  Value<int> id,
  Value<String> phraseText,
  Value<String> category,
  Value<int?> emotionId,
  Value<String?> schoolStage,
  Value<String> language,
  Value<bool> isActive,
  Value<int> displayOrder,
});

final class $$AppPhrasesTableReferences
    extends BaseReferences<_$AppDatabase, $AppPhrasesTable, AppPhrase> {
  $$AppPhrasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EmotionsTable _emotionIdTable(_$AppDatabase db) =>
      db.emotions.createAlias('app_phrases__emotion_id__emotions__id');

  $$EmotionsTableProcessedTableManager? get emotionId {
    final $_column = $_itemColumn<int>('emotion_id');
    if ($_column == null) return null;
    final manager = $$EmotionsTableTableManager(
      $_db,
      $_db.emotions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_emotionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppPhrasesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPhrasesTable> {
  $$AppPhrasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phraseText => $composableBuilder(
    column: $table.phraseText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$EmotionsTableFilterComposer get emotionId {
    final $$EmotionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionId,
      referencedTable: $db.emotions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionsTableFilterComposer(
            $db: $db,
            $table: $db.emotions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppPhrasesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPhrasesTable> {
  $$AppPhrasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phraseText => $composableBuilder(
    column: $table.phraseText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$EmotionsTableOrderingComposer get emotionId {
    final $$EmotionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionId,
      referencedTable: $db.emotions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionsTableOrderingComposer(
            $db: $db,
            $table: $db.emotions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppPhrasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPhrasesTable> {
  $$AppPhrasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phraseText => $composableBuilder(
    column: $table.phraseText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  $$EmotionsTableAnnotationComposer get emotionId {
    final $$EmotionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.emotionId,
      referencedTable: $db.emotions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmotionsTableAnnotationComposer(
            $db: $db,
            $table: $db.emotions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppPhrasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPhrasesTable,
          AppPhrase,
          $$AppPhrasesTableFilterComposer,
          $$AppPhrasesTableOrderingComposer,
          $$AppPhrasesTableAnnotationComposer,
          $$AppPhrasesTableCreateCompanionBuilder,
          $$AppPhrasesTableUpdateCompanionBuilder,
          (AppPhrase, $$AppPhrasesTableReferences),
          AppPhrase,
          PrefetchHooks Function({bool emotionId})
        > {
  $$AppPhrasesTableTableManager(_$AppDatabase db, $AppPhrasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPhrasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPhrasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPhrasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> phraseText = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int?> emotionId = const Value.absent(),
                Value<String?> schoolStage = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => AppPhrasesCompanion(
                id: id,
                phraseText: phraseText,
                category: category,
                emotionId: emotionId,
                schoolStage: schoolStage,
                language: language,
                isActive: isActive,
                displayOrder: displayOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String phraseText,
                required String category,
                Value<int?> emotionId = const Value.absent(),
                Value<String?> schoolStage = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => AppPhrasesCompanion.insert(
                id: id,
                phraseText: phraseText,
                category: category,
                emotionId: emotionId,
                schoolStage: schoolStage,
                language: language,
                isActive: isActive,
                displayOrder: displayOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPhrasesTable, AppPhrase>(table),
                  $$AppPhrasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({emotionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (emotionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.emotionId,
                        referencedTable: $$AppPhrasesTableReferences
                            ._emotionIdTable(db),
                        referencedColumn: $$AppPhrasesTableReferences
                            ._emotionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppPhrasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPhrasesTable,
      AppPhrase,
      $$AppPhrasesTableFilterComposer,
      $$AppPhrasesTableOrderingComposer,
      $$AppPhrasesTableAnnotationComposer,
      $$AppPhrasesTableCreateCompanionBuilder,
      $$AppPhrasesTableUpdateCompanionBuilder,
      (AppPhrase, $$AppPhrasesTableReferences),
      AppPhrase,
      PrefetchHooks Function({bool emotionId})
    >;
typedef $$SyncQueueTableCreateCompanionBuilder = SyncQueueCompanion Function({
  required String eventId,
  required int localStudentId,
  required String eventType,
  required int sourceRecordId,
  Value<DateTime> enqueuedAt,
  Value<int> attemptCount,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastErrorCode,
  Value<int> rowid,
});
typedef $$SyncQueueTableUpdateCompanionBuilder = SyncQueueCompanion Function({
  Value<String> eventId,
  Value<int> localStudentId,
  Value<String> eventType,
  Value<int> sourceRecordId,
  Value<DateTime> enqueuedAt,
  Value<int> attemptCount,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastErrorCode,
  Value<int> rowid,
});

final class $$SyncQueueTableReferences
    extends BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData> {
  $$SyncQueueTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StudentsTable _localStudentIdTable(_$AppDatabase db) =>
      db.students.createAlias('sync_queue__local_student_id__students__id');

  $$StudentsTableProcessedTableManager get localStudentId {
    final $_column = $_itemColumn<int>('local_student_id')!;

    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_localStudentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enqueuedAt => $composableBuilder(
    column: $table.enqueuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableFilterComposer get localStudentId {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localStudentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enqueuedAt => $composableBuilder(
    column: $table.enqueuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableOrderingComposer get localStudentId {
    final $$StudentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localStudentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableOrderingComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get enqueuedAt => $composableBuilder(
    column: $table.enqueuedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  $$StudentsTableAnnotationComposer get localStudentId {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localStudentId,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueTable,
          SyncQueueData,
          $$SyncQueueTableFilterComposer,
          $$SyncQueueTableOrderingComposer,
          $$SyncQueueTableAnnotationComposer,
          $$SyncQueueTableCreateCompanionBuilder,
          $$SyncQueueTableUpdateCompanionBuilder,
          (SyncQueueData, $$SyncQueueTableReferences),
          SyncQueueData,
          PrefetchHooks Function({bool localStudentId})
        > {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<int> localStudentId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<int> sourceRecordId = const Value.absent(),
                Value<DateTime> enqueuedAt = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncQueueCompanion(
                eventId: eventId,
                localStudentId: localStudentId,
                eventType: eventType,
                sourceRecordId: sourceRecordId,
                enqueuedAt: enqueuedAt,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required int localStudentId,
                required String eventType,
                required int sourceRecordId,
                Value<DateTime> enqueuedAt = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncQueueCompanion.insert(
                eventId: eventId,
                localStudentId: localStudentId,
                eventType: eventType,
                sourceRecordId: sourceRecordId,
                enqueuedAt: enqueuedAt,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncQueueTable, SyncQueueData>(table),
                  $$SyncQueueTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localStudentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (localStudentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.localStudentId,
                        referencedTable: $$SyncQueueTableReferences
                            ._localStudentIdTable(db),
                        referencedColumn: $$SyncQueueTableReferences
                            ._localStudentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SyncQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueTable,
      SyncQueueData,
      $$SyncQueueTableFilterComposer,
      $$SyncQueueTableOrderingComposer,
      $$SyncQueueTableAnnotationComposer,
      $$SyncQueueTableCreateCompanionBuilder,
      $$SyncQueueTableUpdateCompanionBuilder,
      (SyncQueueData, $$SyncQueueTableReferences),
      SyncQueueData,
      PrefetchHooks Function({bool localStudentId})
    >;
typedef $$GameQuestionsTableCreateCompanionBuilder =
    GameQuestionsCompanion Function({
      required String id,
      required String gameId,
      required String emotion,
      required String schoolStage,
      required String prompt,
      required String correctAnswer,
      required String incorrectAnswersJson,
      required int displayOrder,
      Value<bool> enabled,
      Value<String?> explanation,
      Value<int> rowid,
    });
typedef $$GameQuestionsTableUpdateCompanionBuilder =
    GameQuestionsCompanion Function({
      Value<String> id,
      Value<String> gameId,
      Value<String> emotion,
      Value<String> schoolStage,
      Value<String> prompt,
      Value<String> correctAnswer,
      Value<String> incorrectAnswersJson,
      Value<int> displayOrder,
      Value<bool> enabled,
      Value<String?> explanation,
      Value<int> rowid,
    });

class $$GameQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $GameQuestionsTable> {
  $$GameQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emotion => $composableBuilder(
    column: $table.emotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incorrectAnswersJson => $composableBuilder(
    column: $table.incorrectAnswersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameQuestionsTable> {
  $$GameQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emotion => $composableBuilder(
    column: $table.emotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incorrectAnswersJson => $composableBuilder(
    column: $table.incorrectAnswersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameQuestionsTable> {
  $$GameQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get emotion =>
      $composableBuilder(column: $table.emotion, builder: (column) => column);

  GeneratedColumn<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incorrectAnswersJson => $composableBuilder(
    column: $table.incorrectAnswersJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );
}

class $$GameQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameQuestionsTable,
          GameQuestion,
          $$GameQuestionsTableFilterComposer,
          $$GameQuestionsTableOrderingComposer,
          $$GameQuestionsTableAnnotationComposer,
          $$GameQuestionsTableCreateCompanionBuilder,
          $$GameQuestionsTableUpdateCompanionBuilder,
          (
            GameQuestion,
            BaseReferences<_$AppDatabase, $GameQuestionsTable, GameQuestion>,
          ),
          GameQuestion,
          PrefetchHooks Function()
        > {
  $$GameQuestionsTableTableManager(_$AppDatabase db, $GameQuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> gameId = const Value.absent(),
                Value<String> emotion = const Value.absent(),
                Value<String> schoolStage = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String> correctAnswer = const Value.absent(),
                Value<String> incorrectAnswersJson = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameQuestionsCompanion(
                id: id,
                gameId: gameId,
                emotion: emotion,
                schoolStage: schoolStage,
                prompt: prompt,
                correctAnswer: correctAnswer,
                incorrectAnswersJson: incorrectAnswersJson,
                displayOrder: displayOrder,
                enabled: enabled,
                explanation: explanation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String gameId,
                required String emotion,
                required String schoolStage,
                required String prompt,
                required String correctAnswer,
                required String incorrectAnswersJson,
                required int displayOrder,
                Value<bool> enabled = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameQuestionsCompanion.insert(
                id: id,
                gameId: gameId,
                emotion: emotion,
                schoolStage: schoolStage,
                prompt: prompt,
                correctAnswer: correctAnswer,
                incorrectAnswersJson: incorrectAnswersJson,
                displayOrder: displayOrder,
                enabled: enabled,
                explanation: explanation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameQuestionsTable, GameQuestion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GameQuestionsTable,
                    GameQuestion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameQuestionsTable,
      GameQuestion,
      $$GameQuestionsTableFilterComposer,
      $$GameQuestionsTableOrderingComposer,
      $$GameQuestionsTableAnnotationComposer,
      $$GameQuestionsTableCreateCompanionBuilder,
      $$GameQuestionsTableUpdateCompanionBuilder,
      (
        GameQuestion,
        BaseReferences<_$AppDatabase, $GameQuestionsTable, GameQuestion>,
      ),
      GameQuestion,
      PrefetchHooks Function()
    >;
typedef $$ProverbsTableCreateCompanionBuilder = ProverbsCompanion Function({
  required String id,
  required String phraseStart,
  required String optionA,
  required String optionB,
  required String optionC,
  required String optionD,
  required String correctOption,
  required String schoolStage,
  required String explanation,
  Value<int> rowid,
});
typedef $$ProverbsTableUpdateCompanionBuilder = ProverbsCompanion Function({
  Value<String> id,
  Value<String> phraseStart,
  Value<String> optionA,
  Value<String> optionB,
  Value<String> optionC,
  Value<String> optionD,
  Value<String> correctOption,
  Value<String> schoolStage,
  Value<String> explanation,
  Value<int> rowid,
});

class $$ProverbsTableFilterComposer
    extends Composer<_$AppDatabase, $ProverbsTable> {
  $$ProverbsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phraseStart => $composableBuilder(
    column: $table.phraseStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionA => $composableBuilder(
    column: $table.optionA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionB => $composableBuilder(
    column: $table.optionB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionC => $composableBuilder(
    column: $table.optionC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionD => $composableBuilder(
    column: $table.optionD,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProverbsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProverbsTable> {
  $$ProverbsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phraseStart => $composableBuilder(
    column: $table.phraseStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionA => $composableBuilder(
    column: $table.optionA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionB => $composableBuilder(
    column: $table.optionB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionC => $composableBuilder(
    column: $table.optionC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionD => $composableBuilder(
    column: $table.optionD,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProverbsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProverbsTable> {
  $$ProverbsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phraseStart => $composableBuilder(
    column: $table.phraseStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionA =>
      $composableBuilder(column: $table.optionA, builder: (column) => column);

  GeneratedColumn<String> get optionB =>
      $composableBuilder(column: $table.optionB, builder: (column) => column);

  GeneratedColumn<String> get optionC =>
      $composableBuilder(column: $table.optionC, builder: (column) => column);

  GeneratedColumn<String> get optionD =>
      $composableBuilder(column: $table.optionD, builder: (column) => column);

  GeneratedColumn<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schoolStage => $composableBuilder(
    column: $table.schoolStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );
}

class $$ProverbsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProverbsTable,
          Proverb,
          $$ProverbsTableFilterComposer,
          $$ProverbsTableOrderingComposer,
          $$ProverbsTableAnnotationComposer,
          $$ProverbsTableCreateCompanionBuilder,
          $$ProverbsTableUpdateCompanionBuilder,
          (Proverb, BaseReferences<_$AppDatabase, $ProverbsTable, Proverb>),
          Proverb,
          PrefetchHooks Function()
        > {
  $$ProverbsTableTableManager(_$AppDatabase db, $ProverbsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProverbsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProverbsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProverbsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> phraseStart = const Value.absent(),
                Value<String> optionA = const Value.absent(),
                Value<String> optionB = const Value.absent(),
                Value<String> optionC = const Value.absent(),
                Value<String> optionD = const Value.absent(),
                Value<String> correctOption = const Value.absent(),
                Value<String> schoolStage = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProverbsCompanion(
                id: id,
                phraseStart: phraseStart,
                optionA: optionA,
                optionB: optionB,
                optionC: optionC,
                optionD: optionD,
                correctOption: correctOption,
                schoolStage: schoolStage,
                explanation: explanation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String phraseStart,
                required String optionA,
                required String optionB,
                required String optionC,
                required String optionD,
                required String correctOption,
                required String schoolStage,
                required String explanation,
                Value<int> rowid = const Value.absent(),
              }) => ProverbsCompanion.insert(
                id: id,
                phraseStart: phraseStart,
                optionA: optionA,
                optionB: optionB,
                optionC: optionC,
                optionD: optionD,
                correctOption: correctOption,
                schoolStage: schoolStage,
                explanation: explanation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProverbsTable, Proverb>(table),
                  BaseReferences<_$AppDatabase, $ProverbsTable, Proverb>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProverbsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProverbsTable,
      Proverb,
      $$ProverbsTableFilterComposer,
      $$ProverbsTableOrderingComposer,
      $$ProverbsTableAnnotationComposer,
      $$ProverbsTableCreateCompanionBuilder,
      $$ProverbsTableUpdateCompanionBuilder,
      (Proverb, BaseReferences<_$AppDatabase, $ProverbsTable, Proverb>),
      Proverb,
      PrefetchHooks Function()
    >;
typedef $$ProverbCatalogMetadataTableCreateCompanionBuilder =
    ProverbCatalogMetadataCompanion Function({
      required String catalogId,
      required int version,
      Value<int> rowid,
    });
typedef $$ProverbCatalogMetadataTableUpdateCompanionBuilder =
    ProverbCatalogMetadataCompanion Function({
      Value<String> catalogId,
      Value<int> version,
      Value<int> rowid,
    });

class $$ProverbCatalogMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $ProverbCatalogMetadataTable> {
  $$ProverbCatalogMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get catalogId => $composableBuilder(
    column: $table.catalogId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProverbCatalogMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $ProverbCatalogMetadataTable> {
  $$ProverbCatalogMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get catalogId => $composableBuilder(
    column: $table.catalogId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProverbCatalogMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProverbCatalogMetadataTable> {
  $$ProverbCatalogMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get catalogId =>
      $composableBuilder(column: $table.catalogId, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$ProverbCatalogMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProverbCatalogMetadataTable,
          ProverbCatalogMetadataData,
          $$ProverbCatalogMetadataTableFilterComposer,
          $$ProverbCatalogMetadataTableOrderingComposer,
          $$ProverbCatalogMetadataTableAnnotationComposer,
          $$ProverbCatalogMetadataTableCreateCompanionBuilder,
          $$ProverbCatalogMetadataTableUpdateCompanionBuilder,
          (
            ProverbCatalogMetadataData,
            BaseReferences<
              _$AppDatabase,
              $ProverbCatalogMetadataTable,
              ProverbCatalogMetadataData
            >,
          ),
          ProverbCatalogMetadataData,
          PrefetchHooks Function()
        > {
  $$ProverbCatalogMetadataTableTableManager(
    _$AppDatabase db,
    $ProverbCatalogMetadataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProverbCatalogMetadataTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProverbCatalogMetadataTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProverbCatalogMetadataTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> catalogId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProverbCatalogMetadataCompanion(
                catalogId: catalogId,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String catalogId,
                required int version,
                Value<int> rowid = const Value.absent(),
              }) => ProverbCatalogMetadataCompanion.insert(
                catalogId: catalogId,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ProverbCatalogMetadataTable,
                    ProverbCatalogMetadataData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProverbCatalogMetadataTable,
                    ProverbCatalogMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProverbCatalogMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProverbCatalogMetadataTable,
      ProverbCatalogMetadataData,
      $$ProverbCatalogMetadataTableFilterComposer,
      $$ProverbCatalogMetadataTableOrderingComposer,
      $$ProverbCatalogMetadataTableAnnotationComposer,
      $$ProverbCatalogMetadataTableCreateCompanionBuilder,
      $$ProverbCatalogMetadataTableUpdateCompanionBuilder,
      (
        ProverbCatalogMetadataData,
        BaseReferences<
          _$AppDatabase,
          $ProverbCatalogMetadataTable,
          ProverbCatalogMetadataData
        >,
      ),
      ProverbCatalogMetadataData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StudentsTableTableManager get students =>
      $$StudentsTableTableManager(_db, _db.students);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$StudentPetsTableTableManager get studentPets =>
      $$StudentPetsTableTableManager(_db, _db.studentPets);
  $$EmotionsTableTableManager get emotions =>
      $$EmotionsTableTableManager(_db, _db.emotions);
  $$EmotionRecordsTableTableManager get emotionRecords =>
      $$EmotionRecordsTableTableManager(_db, _db.emotionRecords);
  $$EmotionAnswersTableTableManager get emotionAnswers =>
      $$EmotionAnswersTableTableManager(_db, _db.emotionAnswers);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$GameResultsTableTableManager get gameResults =>
      $$GameResultsTableTableManager(_db, _db.gameResults);
  $$AccessoriesTableTableManager get accessories =>
      $$AccessoriesTableTableManager(_db, _db.accessories);
  $$StudentAccessoriesTableTableManager get studentAccessories =>
      $$StudentAccessoriesTableTableManager(_db, _db.studentAccessories);
  $$BackgroundsTableTableManager get backgrounds =>
      $$BackgroundsTableTableManager(_db, _db.backgrounds);
  $$StudentBackgroundsTableTableManager get studentBackgrounds =>
      $$StudentBackgroundsTableTableManager(_db, _db.studentBackgrounds);
  $$StudentSettingsTableTableManager get studentSettings =>
      $$StudentSettingsTableTableManager(_db, _db.studentSettings);
  $$StudentProgressTableTableManager get studentProgress =>
      $$StudentProgressTableTableManager(_db, _db.studentProgress);
  $$AppPhrasesTableTableManager get appPhrases =>
      $$AppPhrasesTableTableManager(_db, _db.appPhrases);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
  $$GameQuestionsTableTableManager get gameQuestions =>
      $$GameQuestionsTableTableManager(_db, _db.gameQuestions);
  $$ProverbsTableTableManager get proverbs =>
      $$ProverbsTableTableManager(_db, _db.proverbs);
  $$ProverbCatalogMetadataTableTableManager get proverbCatalogMetadata =>
      $$ProverbCatalogMetadataTableTableManager(
        _db,
        _db.proverbCatalogMetadata,
      );
}
