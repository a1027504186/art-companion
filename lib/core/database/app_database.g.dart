// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(""),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant("active"),
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
    'total_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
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
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverImagePathMeta = const VerificationMeta(
    'coverImagePath',
  );
  @override
  late final GeneratedColumn<String> coverImagePath = GeneratedColumn<String>(
    'cover_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    goal,
    status,
    totalCost,
    createdAt,
    closedAt,
    coverImagePath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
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
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('cover_image_path')) {
      context.handle(
        _coverImagePathMeta,
        coverImagePath.isAcceptableOrUnknown(
          data['cover_image_path']!,
          _coverImagePathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      totalCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cost'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      coverImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_path'],
      ),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final int id;
  final String name;
  final String goal;
  final String status;
  final double totalCost;
  final DateTime createdAt;
  final DateTime? closedAt;
  final String? coverImagePath;
  const Project({
    required this.id,
    required this.name,
    required this.goal,
    required this.status,
    required this.totalCost,
    required this.createdAt,
    this.closedAt,
    this.coverImagePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['goal'] = Variable<String>(goal);
    map['status'] = Variable<String>(status);
    map['total_cost'] = Variable<double>(totalCost);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    if (!nullToAbsent || coverImagePath != null) {
      map['cover_image_path'] = Variable<String>(coverImagePath);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      name: Value(name),
      goal: Value(goal),
      status: Value(status),
      totalCost: Value(totalCost),
      createdAt: Value(createdAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      coverImagePath: coverImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImagePath),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      goal: serializer.fromJson<String>(json['goal']),
      status: serializer.fromJson<String>(json['status']),
      totalCost: serializer.fromJson<double>(json['totalCost']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      coverImagePath: serializer.fromJson<String?>(json['coverImagePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'goal': serializer.toJson<String>(goal),
      'status': serializer.toJson<String>(status),
      'totalCost': serializer.toJson<double>(totalCost),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'coverImagePath': serializer.toJson<String?>(coverImagePath),
    };
  }

  Project copyWith({
    int? id,
    String? name,
    String? goal,
    String? status,
    double? totalCost,
    DateTime? createdAt,
    Value<DateTime?> closedAt = const Value.absent(),
    Value<String?> coverImagePath = const Value.absent(),
  }) => Project(
    id: id ?? this.id,
    name: name ?? this.name,
    goal: goal ?? this.goal,
    status: status ?? this.status,
    totalCost: totalCost ?? this.totalCost,
    createdAt: createdAt ?? this.createdAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    coverImagePath: coverImagePath.present
        ? coverImagePath.value
        : this.coverImagePath,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      goal: data.goal.present ? data.goal.value : this.goal,
      status: data.status.present ? data.status.value : this.status,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      coverImagePath: data.coverImagePath.present
          ? data.coverImagePath.value
          : this.coverImagePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('goal: $goal, ')
          ..write('status: $status, ')
          ..write('totalCost: $totalCost, ')
          ..write('createdAt: $createdAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('coverImagePath: $coverImagePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    goal,
    status,
    totalCost,
    createdAt,
    closedAt,
    coverImagePath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.name == this.name &&
          other.goal == this.goal &&
          other.status == this.status &&
          other.totalCost == this.totalCost &&
          other.createdAt == this.createdAt &&
          other.closedAt == this.closedAt &&
          other.coverImagePath == this.coverImagePath);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> goal;
  final Value<String> status;
  final Value<double> totalCost;
  final Value<DateTime> createdAt;
  final Value<DateTime?> closedAt;
  final Value<String?> coverImagePath;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.goal = const Value.absent(),
    this.status = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.coverImagePath = const Value.absent(),
  });
  ProjectsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.goal = const Value.absent(),
    this.status = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.coverImagePath = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Project> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? goal,
    Expression<String>? status,
    Expression<double>? totalCost,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? closedAt,
    Expression<String>? coverImagePath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (goal != null) 'goal': goal,
      if (status != null) 'status': status,
      if (totalCost != null) 'total_cost': totalCost,
      if (createdAt != null) 'created_at': createdAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (coverImagePath != null) 'cover_image_path': coverImagePath,
    });
  }

  ProjectsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? goal,
    Value<String>? status,
    Value<double>? totalCost,
    Value<DateTime>? createdAt,
    Value<DateTime?>? closedAt,
    Value<String?>? coverImagePath,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      goal: goal ?? this.goal,
      status: status ?? this.status,
      totalCost: totalCost ?? this.totalCost,
      createdAt: createdAt ?? this.createdAt,
      closedAt: closedAt ?? this.closedAt,
      coverImagePath: coverImagePath ?? this.coverImagePath,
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
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (coverImagePath.present) {
      map['cover_image_path'] = Variable<String>(coverImagePath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('goal: $goal, ')
          ..write('status: $status, ')
          ..write('totalCost: $totalCost, ')
          ..write('createdAt: $createdAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('coverImagePath: $coverImagePath')
          ..write(')'))
        .toString();
  }
}

class $InspirationsTable extends Inspirations
    with TableInfo<$InspirationsTable, Inspiration> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspirationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawContentMeta = const VerificationMeta(
    'rawContent',
  );
  @override
  late final GeneratedColumn<String> rawContent = GeneratedColumn<String>(
    'raw_content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(""),
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant("[]"),
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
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
  static const VerificationMeta _projectIdsJsonMeta = const VerificationMeta(
    'projectIdsJson',
  );
  @override
  late final GeneratedColumn<String> projectIdsJson = GeneratedColumn<String>(
    'project_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant("[]"),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    url,
    rawContent,
    tagsJson,
    thumbnailPath,
    createdAt,
    projectIdsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspirations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Inspiration> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('raw_content')) {
      context.handle(
        _rawContentMeta,
        rawContent.isAcceptableOrUnknown(data['raw_content']!, _rawContentMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('project_ids_json')) {
      context.handle(
        _projectIdsJsonMeta,
        projectIdsJson.isAcceptableOrUnknown(
          data['project_ids_json']!,
          _projectIdsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Inspiration map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Inspiration(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      rawContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_content'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      projectIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_ids_json'],
      )!,
    );
  }

  @override
  $InspirationsTable createAlias(String alias) {
    return $InspirationsTable(attachedDatabase, alias);
  }
}

class Inspiration extends DataClass implements Insertable<Inspiration> {
  final int id;
  final String type;
  final String title;
  final String? url;
  final String rawContent;
  final String tagsJson;
  final String? thumbnailPath;
  final DateTime createdAt;
  final String projectIdsJson;
  const Inspiration({
    required this.id,
    required this.type,
    required this.title,
    this.url,
    required this.rawContent,
    required this.tagsJson,
    this.thumbnailPath,
    required this.createdAt,
    required this.projectIdsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['raw_content'] = Variable<String>(rawContent);
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['project_ids_json'] = Variable<String>(projectIdsJson);
    return map;
  }

  InspirationsCompanion toCompanion(bool nullToAbsent) {
    return InspirationsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      rawContent: Value(rawContent),
      tagsJson: Value(tagsJson),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      createdAt: Value(createdAt),
      projectIdsJson: Value(projectIdsJson),
    );
  }

  factory Inspiration.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Inspiration(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String?>(json['url']),
      rawContent: serializer.fromJson<String>(json['rawContent']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      projectIdsJson: serializer.fromJson<String>(json['projectIdsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String?>(url),
      'rawContent': serializer.toJson<String>(rawContent),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'projectIdsJson': serializer.toJson<String>(projectIdsJson),
    };
  }

  Inspiration copyWith({
    int? id,
    String? type,
    String? title,
    Value<String?> url = const Value.absent(),
    String? rawContent,
    String? tagsJson,
    Value<String?> thumbnailPath = const Value.absent(),
    DateTime? createdAt,
    String? projectIdsJson,
  }) => Inspiration(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    url: url.present ? url.value : this.url,
    rawContent: rawContent ?? this.rawContent,
    tagsJson: tagsJson ?? this.tagsJson,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    createdAt: createdAt ?? this.createdAt,
    projectIdsJson: projectIdsJson ?? this.projectIdsJson,
  );
  Inspiration copyWithCompanion(InspirationsCompanion data) {
    return Inspiration(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      rawContent: data.rawContent.present
          ? data.rawContent.value
          : this.rawContent,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      projectIdsJson: data.projectIdsJson.present
          ? data.projectIdsJson.value
          : this.projectIdsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Inspiration(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('rawContent: $rawContent, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('projectIdsJson: $projectIdsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    url,
    rawContent,
    tagsJson,
    thumbnailPath,
    createdAt,
    projectIdsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Inspiration &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.url == this.url &&
          other.rawContent == this.rawContent &&
          other.tagsJson == this.tagsJson &&
          other.thumbnailPath == this.thumbnailPath &&
          other.createdAt == this.createdAt &&
          other.projectIdsJson == this.projectIdsJson);
}

class InspirationsCompanion extends UpdateCompanion<Inspiration> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String?> url;
  final Value<String> rawContent;
  final Value<String> tagsJson;
  final Value<String?> thumbnailPath;
  final Value<DateTime> createdAt;
  final Value<String> projectIdsJson;
  const InspirationsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.rawContent = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.projectIdsJson = const Value.absent(),
  });
  InspirationsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String title,
    this.url = const Value.absent(),
    this.rawContent = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.projectIdsJson = const Value.absent(),
  }) : type = Value(type),
       title = Value(title);
  static Insertable<Inspiration> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? url,
    Expression<String>? rawContent,
    Expression<String>? tagsJson,
    Expression<String>? thumbnailPath,
    Expression<DateTime>? createdAt,
    Expression<String>? projectIdsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (rawContent != null) 'raw_content': rawContent,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (createdAt != null) 'created_at': createdAt,
      if (projectIdsJson != null) 'project_ids_json': projectIdsJson,
    });
  }

  InspirationsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String?>? url,
    Value<String>? rawContent,
    Value<String>? tagsJson,
    Value<String?>? thumbnailPath,
    Value<DateTime>? createdAt,
    Value<String>? projectIdsJson,
  }) {
    return InspirationsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      url: url ?? this.url,
      rawContent: rawContent ?? this.rawContent,
      tagsJson: tagsJson ?? this.tagsJson,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      projectIdsJson: projectIdsJson ?? this.projectIdsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (rawContent.present) {
      map['raw_content'] = Variable<String>(rawContent.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (projectIdsJson.present) {
      map['project_ids_json'] = Variable<String>(projectIdsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspirationsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('rawContent: $rawContent, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('projectIdsJson: $projectIdsJson')
          ..write(')'))
        .toString();
  }
}

class $PromptChipsTable extends PromptChips
    with TableInfo<$PromptChipsTable, PromptChip> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromptChipsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namespaceMeta = const VerificationMeta(
    'namespace',
  );
  @override
  late final GeneratedColumn<String> namespace = GeneratedColumn<String>(
    'namespace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inspirationIdMeta = const VerificationMeta(
    'inspirationId',
  );
  @override
  late final GeneratedColumn<int> inspirationId = GeneratedColumn<int>(
    'inspiration_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    content,
    namespace,
    inspirationId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prompt_chips';
  @override
  VerificationContext validateIntegrity(
    Insertable<PromptChip> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('namespace')) {
      context.handle(
        _namespaceMeta,
        namespace.isAcceptableOrUnknown(data['namespace']!, _namespaceMeta),
      );
    } else if (isInserting) {
      context.missing(_namespaceMeta);
    }
    if (data.containsKey('inspiration_id')) {
      context.handle(
        _inspirationIdMeta,
        inspirationId.isAcceptableOrUnknown(
          data['inspiration_id']!,
          _inspirationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inspirationIdMeta);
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
  PromptChip map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PromptChip(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      namespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}namespace'],
      )!,
      inspirationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inspiration_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PromptChipsTable createAlias(String alias) {
    return $PromptChipsTable(attachedDatabase, alias);
  }
}

class PromptChip extends DataClass implements Insertable<PromptChip> {
  final int id;
  final String content;
  final String namespace;
  final int inspirationId;
  final DateTime createdAt;
  const PromptChip({
    required this.id,
    required this.content,
    required this.namespace,
    required this.inspirationId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content'] = Variable<String>(content);
    map['namespace'] = Variable<String>(namespace);
    map['inspiration_id'] = Variable<int>(inspirationId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PromptChipsCompanion toCompanion(bool nullToAbsent) {
    return PromptChipsCompanion(
      id: Value(id),
      content: Value(content),
      namespace: Value(namespace),
      inspirationId: Value(inspirationId),
      createdAt: Value(createdAt),
    );
  }

  factory PromptChip.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PromptChip(
      id: serializer.fromJson<int>(json['id']),
      content: serializer.fromJson<String>(json['content']),
      namespace: serializer.fromJson<String>(json['namespace']),
      inspirationId: serializer.fromJson<int>(json['inspirationId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'content': serializer.toJson<String>(content),
      'namespace': serializer.toJson<String>(namespace),
      'inspirationId': serializer.toJson<int>(inspirationId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PromptChip copyWith({
    int? id,
    String? content,
    String? namespace,
    int? inspirationId,
    DateTime? createdAt,
  }) => PromptChip(
    id: id ?? this.id,
    content: content ?? this.content,
    namespace: namespace ?? this.namespace,
    inspirationId: inspirationId ?? this.inspirationId,
    createdAt: createdAt ?? this.createdAt,
  );
  PromptChip copyWithCompanion(PromptChipsCompanion data) {
    return PromptChip(
      id: data.id.present ? data.id.value : this.id,
      content: data.content.present ? data.content.value : this.content,
      namespace: data.namespace.present ? data.namespace.value : this.namespace,
      inspirationId: data.inspirationId.present
          ? data.inspirationId.value
          : this.inspirationId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PromptChip(')
          ..write('id: $id, ')
          ..write('content: $content, ')
          ..write('namespace: $namespace, ')
          ..write('inspirationId: $inspirationId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, content, namespace, inspirationId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PromptChip &&
          other.id == this.id &&
          other.content == this.content &&
          other.namespace == this.namespace &&
          other.inspirationId == this.inspirationId &&
          other.createdAt == this.createdAt);
}

class PromptChipsCompanion extends UpdateCompanion<PromptChip> {
  final Value<int> id;
  final Value<String> content;
  final Value<String> namespace;
  final Value<int> inspirationId;
  final Value<DateTime> createdAt;
  const PromptChipsCompanion({
    this.id = const Value.absent(),
    this.content = const Value.absent(),
    this.namespace = const Value.absent(),
    this.inspirationId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PromptChipsCompanion.insert({
    this.id = const Value.absent(),
    required String content,
    required String namespace,
    required int inspirationId,
    this.createdAt = const Value.absent(),
  }) : content = Value(content),
       namespace = Value(namespace),
       inspirationId = Value(inspirationId);
  static Insertable<PromptChip> custom({
    Expression<int>? id,
    Expression<String>? content,
    Expression<String>? namespace,
    Expression<int>? inspirationId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (content != null) 'content': content,
      if (namespace != null) 'namespace': namespace,
      if (inspirationId != null) 'inspiration_id': inspirationId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PromptChipsCompanion copyWith({
    Value<int>? id,
    Value<String>? content,
    Value<String>? namespace,
    Value<int>? inspirationId,
    Value<DateTime>? createdAt,
  }) {
    return PromptChipsCompanion(
      id: id ?? this.id,
      content: content ?? this.content,
      namespace: namespace ?? this.namespace,
      inspirationId: inspirationId ?? this.inspirationId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (namespace.present) {
      map['namespace'] = Variable<String>(namespace.value);
    }
    if (inspirationId.present) {
      map['inspiration_id'] = Variable<int>(inspirationId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromptChipsCompanion(')
          ..write('id: $id, ')
          ..write('content: $content, ')
          ..write('namespace: $namespace, ')
          ..write('inspirationId: $inspirationId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $GeneratedImagesTable extends GeneratedImages
    with TableInfo<$GeneratedImagesTable, GeneratedImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeneratedImagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceImagePathMeta =
      const VerificationMeta('referenceImagePath');
  @override
  late final GeneratedColumn<String> referenceImagePath =
      GeneratedColumn<String>(
        'reference_image_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _starRatingMeta = const VerificationMeta(
    'starRating',
  );
  @override
  late final GeneratedColumn<int> starRating = GeneratedColumn<int>(
    'star_rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _defectTagsJsonMeta = const VerificationMeta(
    'defectTagsJson',
  );
  @override
  late final GeneratedColumn<String> defectTagsJson = GeneratedColumn<String>(
    'defect_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant("[]"),
  );
  static const VerificationMeta _thinkingLogMeta = const VerificationMeta(
    'thinkingLog',
  );
  @override
  late final GeneratedColumn<String> thinkingLog = GeneratedColumn<String>(
    'thinking_log',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(""),
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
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
    projectId,
    prompt,
    imagePath,
    referenceImagePath,
    starRating,
    defectTagsJson,
    thinkingLog,
    cost,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'generated_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeneratedImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('reference_image_path')) {
      context.handle(
        _referenceImagePathMeta,
        referenceImagePath.isAcceptableOrUnknown(
          data['reference_image_path']!,
          _referenceImagePathMeta,
        ),
      );
    }
    if (data.containsKey('star_rating')) {
      context.handle(
        _starRatingMeta,
        starRating.isAcceptableOrUnknown(data['star_rating']!, _starRatingMeta),
      );
    }
    if (data.containsKey('defect_tags_json')) {
      context.handle(
        _defectTagsJsonMeta,
        defectTagsJson.isAcceptableOrUnknown(
          data['defect_tags_json']!,
          _defectTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('thinking_log')) {
      context.handle(
        _thinkingLogMeta,
        thinkingLog.isAcceptableOrUnknown(
          data['thinking_log']!,
          _thinkingLogMeta,
        ),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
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
  GeneratedImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeneratedImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}project_id'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      referenceImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_image_path'],
      ),
      starRating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}star_rating'],
      )!,
      defectTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defect_tags_json'],
      )!,
      thinkingLog: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thinking_log'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GeneratedImagesTable createAlias(String alias) {
    return $GeneratedImagesTable(attachedDatabase, alias);
  }
}

class GeneratedImage extends DataClass implements Insertable<GeneratedImage> {
  final int id;
  final int projectId;
  final String prompt;
  final String imagePath;
  final String? referenceImagePath;
  final int starRating;
  final String defectTagsJson;
  final String thinkingLog;
  final double cost;
  final DateTime createdAt;
  const GeneratedImage({
    required this.id,
    required this.projectId,
    required this.prompt,
    required this.imagePath,
    this.referenceImagePath,
    required this.starRating,
    required this.defectTagsJson,
    required this.thinkingLog,
    required this.cost,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['prompt'] = Variable<String>(prompt);
    map['image_path'] = Variable<String>(imagePath);
    if (!nullToAbsent || referenceImagePath != null) {
      map['reference_image_path'] = Variable<String>(referenceImagePath);
    }
    map['star_rating'] = Variable<int>(starRating);
    map['defect_tags_json'] = Variable<String>(defectTagsJson);
    map['thinking_log'] = Variable<String>(thinkingLog);
    map['cost'] = Variable<double>(cost);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GeneratedImagesCompanion toCompanion(bool nullToAbsent) {
    return GeneratedImagesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      prompt: Value(prompt),
      imagePath: Value(imagePath),
      referenceImagePath: referenceImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceImagePath),
      starRating: Value(starRating),
      defectTagsJson: Value(defectTagsJson),
      thinkingLog: Value(thinkingLog),
      cost: Value(cost),
      createdAt: Value(createdAt),
    );
  }

  factory GeneratedImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeneratedImage(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      prompt: serializer.fromJson<String>(json['prompt']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      referenceImagePath: serializer.fromJson<String?>(
        json['referenceImagePath'],
      ),
      starRating: serializer.fromJson<int>(json['starRating']),
      defectTagsJson: serializer.fromJson<String>(json['defectTagsJson']),
      thinkingLog: serializer.fromJson<String>(json['thinkingLog']),
      cost: serializer.fromJson<double>(json['cost']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'prompt': serializer.toJson<String>(prompt),
      'imagePath': serializer.toJson<String>(imagePath),
      'referenceImagePath': serializer.toJson<String?>(referenceImagePath),
      'starRating': serializer.toJson<int>(starRating),
      'defectTagsJson': serializer.toJson<String>(defectTagsJson),
      'thinkingLog': serializer.toJson<String>(thinkingLog),
      'cost': serializer.toJson<double>(cost),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GeneratedImage copyWith({
    int? id,
    int? projectId,
    String? prompt,
    String? imagePath,
    Value<String?> referenceImagePath = const Value.absent(),
    int? starRating,
    String? defectTagsJson,
    String? thinkingLog,
    double? cost,
    DateTime? createdAt,
  }) => GeneratedImage(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    prompt: prompt ?? this.prompt,
    imagePath: imagePath ?? this.imagePath,
    referenceImagePath: referenceImagePath.present
        ? referenceImagePath.value
        : this.referenceImagePath,
    starRating: starRating ?? this.starRating,
    defectTagsJson: defectTagsJson ?? this.defectTagsJson,
    thinkingLog: thinkingLog ?? this.thinkingLog,
    cost: cost ?? this.cost,
    createdAt: createdAt ?? this.createdAt,
  );
  GeneratedImage copyWithCompanion(GeneratedImagesCompanion data) {
    return GeneratedImage(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      referenceImagePath: data.referenceImagePath.present
          ? data.referenceImagePath.value
          : this.referenceImagePath,
      starRating: data.starRating.present
          ? data.starRating.value
          : this.starRating,
      defectTagsJson: data.defectTagsJson.present
          ? data.defectTagsJson.value
          : this.defectTagsJson,
      thinkingLog: data.thinkingLog.present
          ? data.thinkingLog.value
          : this.thinkingLog,
      cost: data.cost.present ? data.cost.value : this.cost,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeneratedImage(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('prompt: $prompt, ')
          ..write('imagePath: $imagePath, ')
          ..write('referenceImagePath: $referenceImagePath, ')
          ..write('starRating: $starRating, ')
          ..write('defectTagsJson: $defectTagsJson, ')
          ..write('thinkingLog: $thinkingLog, ')
          ..write('cost: $cost, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    prompt,
    imagePath,
    referenceImagePath,
    starRating,
    defectTagsJson,
    thinkingLog,
    cost,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeneratedImage &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.prompt == this.prompt &&
          other.imagePath == this.imagePath &&
          other.referenceImagePath == this.referenceImagePath &&
          other.starRating == this.starRating &&
          other.defectTagsJson == this.defectTagsJson &&
          other.thinkingLog == this.thinkingLog &&
          other.cost == this.cost &&
          other.createdAt == this.createdAt);
}

class GeneratedImagesCompanion extends UpdateCompanion<GeneratedImage> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<String> prompt;
  final Value<String> imagePath;
  final Value<String?> referenceImagePath;
  final Value<int> starRating;
  final Value<String> defectTagsJson;
  final Value<String> thinkingLog;
  final Value<double> cost;
  final Value<DateTime> createdAt;
  const GeneratedImagesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.prompt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.referenceImagePath = const Value.absent(),
    this.starRating = const Value.absent(),
    this.defectTagsJson = const Value.absent(),
    this.thinkingLog = const Value.absent(),
    this.cost = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GeneratedImagesCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required String prompt,
    required String imagePath,
    this.referenceImagePath = const Value.absent(),
    this.starRating = const Value.absent(),
    this.defectTagsJson = const Value.absent(),
    this.thinkingLog = const Value.absent(),
    this.cost = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : projectId = Value(projectId),
       prompt = Value(prompt),
       imagePath = Value(imagePath);
  static Insertable<GeneratedImage> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<String>? prompt,
    Expression<String>? imagePath,
    Expression<String>? referenceImagePath,
    Expression<int>? starRating,
    Expression<String>? defectTagsJson,
    Expression<String>? thinkingLog,
    Expression<double>? cost,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (prompt != null) 'prompt': prompt,
      if (imagePath != null) 'image_path': imagePath,
      if (referenceImagePath != null)
        'reference_image_path': referenceImagePath,
      if (starRating != null) 'star_rating': starRating,
      if (defectTagsJson != null) 'defect_tags_json': defectTagsJson,
      if (thinkingLog != null) 'thinking_log': thinkingLog,
      if (cost != null) 'cost': cost,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GeneratedImagesCompanion copyWith({
    Value<int>? id,
    Value<int>? projectId,
    Value<String>? prompt,
    Value<String>? imagePath,
    Value<String?>? referenceImagePath,
    Value<int>? starRating,
    Value<String>? defectTagsJson,
    Value<String>? thinkingLog,
    Value<double>? cost,
    Value<DateTime>? createdAt,
  }) {
    return GeneratedImagesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      prompt: prompt ?? this.prompt,
      imagePath: imagePath ?? this.imagePath,
      referenceImagePath: referenceImagePath ?? this.referenceImagePath,
      starRating: starRating ?? this.starRating,
      defectTagsJson: defectTagsJson ?? this.defectTagsJson,
      thinkingLog: thinkingLog ?? this.thinkingLog,
      cost: cost ?? this.cost,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (referenceImagePath.present) {
      map['reference_image_path'] = Variable<String>(referenceImagePath.value);
    }
    if (starRating.present) {
      map['star_rating'] = Variable<int>(starRating.value);
    }
    if (defectTagsJson.present) {
      map['defect_tags_json'] = Variable<String>(defectTagsJson.value);
    }
    if (thinkingLog.present) {
      map['thinking_log'] = Variable<String>(thinkingLog.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeneratedImagesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('prompt: $prompt, ')
          ..write('imagePath: $imagePath, ')
          ..write('referenceImagePath: $referenceImagePath, ')
          ..write('starRating: $starRating, ')
          ..write('defectTagsJson: $defectTagsJson, ')
          ..write('thinkingLog: $thinkingLog, ')
          ..write('cost: $cost, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $InspirationsTable inspirations = $InspirationsTable(this);
  late final $PromptChipsTable promptChips = $PromptChipsTable(this);
  late final $GeneratedImagesTable generatedImages = $GeneratedImagesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    projects,
    inspirations,
    promptChips,
    generatedImages,
  ];
}

typedef $$ProjectsTableCreateCompanionBuilder =
    ProjectsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> goal,
      Value<String> status,
      Value<double> totalCost,
      Value<DateTime> createdAt,
      Value<DateTime?> closedAt,
      Value<String?> coverImagePath,
    });
typedef $$ProjectsTableUpdateCompanionBuilder =
    ProjectsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> goal,
      Value<String> status,
      Value<double> totalCost,
      Value<DateTime> createdAt,
      Value<DateTime?> closedAt,
      Value<String?> coverImagePath,
    });

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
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

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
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

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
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

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => column,
  );
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          Project,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
          Project,
          PrefetchHooks Function()
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> totalCost = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                name: name,
                goal: goal,
                status: status,
                totalCost: totalCost,
                createdAt: createdAt,
                closedAt: closedAt,
                coverImagePath: coverImagePath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> goal = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> totalCost = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                name: name,
                goal: goal,
                status: status,
                totalCost: totalCost,
                createdAt: createdAt,
                closedAt: closedAt,
                coverImagePath: coverImagePath,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      Project,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
      Project,
      PrefetchHooks Function()
    >;
typedef $$InspirationsTableCreateCompanionBuilder =
    InspirationsCompanion Function({
      Value<int> id,
      required String type,
      required String title,
      Value<String?> url,
      Value<String> rawContent,
      Value<String> tagsJson,
      Value<String?> thumbnailPath,
      Value<DateTime> createdAt,
      Value<String> projectIdsJson,
    });
typedef $$InspirationsTableUpdateCompanionBuilder =
    InspirationsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> title,
      Value<String?> url,
      Value<String> rawContent,
      Value<String> tagsJson,
      Value<String?> thumbnailPath,
      Value<DateTime> createdAt,
      Value<String> projectIdsJson,
    });

class $$InspirationsTableFilterComposer
    extends Composer<_$AppDatabase, $InspirationsTable> {
  $$InspirationsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawContent => $composableBuilder(
    column: $table.rawContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectIdsJson => $composableBuilder(
    column: $table.projectIdsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InspirationsTableOrderingComposer
    extends Composer<_$AppDatabase, $InspirationsTable> {
  $$InspirationsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawContent => $composableBuilder(
    column: $table.rawContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectIdsJson => $composableBuilder(
    column: $table.projectIdsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InspirationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspirationsTable> {
  $$InspirationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get rawContent => $composableBuilder(
    column: $table.rawContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get projectIdsJson => $composableBuilder(
    column: $table.projectIdsJson,
    builder: (column) => column,
  );
}

class $$InspirationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspirationsTable,
          Inspiration,
          $$InspirationsTableFilterComposer,
          $$InspirationsTableOrderingComposer,
          $$InspirationsTableAnnotationComposer,
          $$InspirationsTableCreateCompanionBuilder,
          $$InspirationsTableUpdateCompanionBuilder,
          (
            Inspiration,
            BaseReferences<_$AppDatabase, $InspirationsTable, Inspiration>,
          ),
          Inspiration,
          PrefetchHooks Function()
        > {
  $$InspirationsTableTableManager(_$AppDatabase db, $InspirationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspirationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspirationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspirationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String> rawContent = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> projectIdsJson = const Value.absent(),
              }) => InspirationsCompanion(
                id: id,
                type: type,
                title: title,
                url: url,
                rawContent: rawContent,
                tagsJson: tagsJson,
                thumbnailPath: thumbnailPath,
                createdAt: createdAt,
                projectIdsJson: projectIdsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String title,
                Value<String?> url = const Value.absent(),
                Value<String> rawContent = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> projectIdsJson = const Value.absent(),
              }) => InspirationsCompanion.insert(
                id: id,
                type: type,
                title: title,
                url: url,
                rawContent: rawContent,
                tagsJson: tagsJson,
                thumbnailPath: thumbnailPath,
                createdAt: createdAt,
                projectIdsJson: projectIdsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InspirationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspirationsTable,
      Inspiration,
      $$InspirationsTableFilterComposer,
      $$InspirationsTableOrderingComposer,
      $$InspirationsTableAnnotationComposer,
      $$InspirationsTableCreateCompanionBuilder,
      $$InspirationsTableUpdateCompanionBuilder,
      (
        Inspiration,
        BaseReferences<_$AppDatabase, $InspirationsTable, Inspiration>,
      ),
      Inspiration,
      PrefetchHooks Function()
    >;
typedef $$PromptChipsTableCreateCompanionBuilder =
    PromptChipsCompanion Function({
      Value<int> id,
      required String content,
      required String namespace,
      required int inspirationId,
      Value<DateTime> createdAt,
    });
typedef $$PromptChipsTableUpdateCompanionBuilder =
    PromptChipsCompanion Function({
      Value<int> id,
      Value<String> content,
      Value<String> namespace,
      Value<int> inspirationId,
      Value<DateTime> createdAt,
    });

class $$PromptChipsTableFilterComposer
    extends Composer<_$AppDatabase, $PromptChipsTable> {
  $$PromptChipsTableFilterComposer({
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

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inspirationId => $composableBuilder(
    column: $table.inspirationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromptChipsTableOrderingComposer
    extends Composer<_$AppDatabase, $PromptChipsTable> {
  $$PromptChipsTableOrderingComposer({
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

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inspirationId => $composableBuilder(
    column: $table.inspirationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromptChipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PromptChipsTable> {
  $$PromptChipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get namespace =>
      $composableBuilder(column: $table.namespace, builder: (column) => column);

  GeneratedColumn<int> get inspirationId => $composableBuilder(
    column: $table.inspirationId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PromptChipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PromptChipsTable,
          PromptChip,
          $$PromptChipsTableFilterComposer,
          $$PromptChipsTableOrderingComposer,
          $$PromptChipsTableAnnotationComposer,
          $$PromptChipsTableCreateCompanionBuilder,
          $$PromptChipsTableUpdateCompanionBuilder,
          (
            PromptChip,
            BaseReferences<_$AppDatabase, $PromptChipsTable, PromptChip>,
          ),
          PromptChip,
          PrefetchHooks Function()
        > {
  $$PromptChipsTableTableManager(_$AppDatabase db, $PromptChipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromptChipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromptChipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromptChipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> namespace = const Value.absent(),
                Value<int> inspirationId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PromptChipsCompanion(
                id: id,
                content: content,
                namespace: namespace,
                inspirationId: inspirationId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String content,
                required String namespace,
                required int inspirationId,
                Value<DateTime> createdAt = const Value.absent(),
              }) => PromptChipsCompanion.insert(
                id: id,
                content: content,
                namespace: namespace,
                inspirationId: inspirationId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromptChipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PromptChipsTable,
      PromptChip,
      $$PromptChipsTableFilterComposer,
      $$PromptChipsTableOrderingComposer,
      $$PromptChipsTableAnnotationComposer,
      $$PromptChipsTableCreateCompanionBuilder,
      $$PromptChipsTableUpdateCompanionBuilder,
      (
        PromptChip,
        BaseReferences<_$AppDatabase, $PromptChipsTable, PromptChip>,
      ),
      PromptChip,
      PrefetchHooks Function()
    >;
typedef $$GeneratedImagesTableCreateCompanionBuilder =
    GeneratedImagesCompanion Function({
      Value<int> id,
      required int projectId,
      required String prompt,
      required String imagePath,
      Value<String?> referenceImagePath,
      Value<int> starRating,
      Value<String> defectTagsJson,
      Value<String> thinkingLog,
      Value<double> cost,
      Value<DateTime> createdAt,
    });
typedef $$GeneratedImagesTableUpdateCompanionBuilder =
    GeneratedImagesCompanion Function({
      Value<int> id,
      Value<int> projectId,
      Value<String> prompt,
      Value<String> imagePath,
      Value<String?> referenceImagePath,
      Value<int> starRating,
      Value<String> defectTagsJson,
      Value<String> thinkingLog,
      Value<double> cost,
      Value<DateTime> createdAt,
    });

class $$GeneratedImagesTableFilterComposer
    extends Composer<_$AppDatabase, $GeneratedImagesTable> {
  $$GeneratedImagesTableFilterComposer({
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

  ColumnFilters<int> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceImagePath => $composableBuilder(
    column: $table.referenceImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get starRating => $composableBuilder(
    column: $table.starRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defectTagsJson => $composableBuilder(
    column: $table.defectTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thinkingLog => $composableBuilder(
    column: $table.thinkingLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GeneratedImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $GeneratedImagesTable> {
  $$GeneratedImagesTableOrderingComposer({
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

  ColumnOrderings<int> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceImagePath => $composableBuilder(
    column: $table.referenceImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get starRating => $composableBuilder(
    column: $table.starRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defectTagsJson => $composableBuilder(
    column: $table.defectTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thinkingLog => $composableBuilder(
    column: $table.thinkingLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GeneratedImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeneratedImagesTable> {
  $$GeneratedImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get referenceImagePath => $composableBuilder(
    column: $table.referenceImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get starRating => $composableBuilder(
    column: $table.starRating,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defectTagsJson => $composableBuilder(
    column: $table.defectTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thinkingLog => $composableBuilder(
    column: $table.thinkingLog,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GeneratedImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeneratedImagesTable,
          GeneratedImage,
          $$GeneratedImagesTableFilterComposer,
          $$GeneratedImagesTableOrderingComposer,
          $$GeneratedImagesTableAnnotationComposer,
          $$GeneratedImagesTableCreateCompanionBuilder,
          $$GeneratedImagesTableUpdateCompanionBuilder,
          (
            GeneratedImage,
            BaseReferences<
              _$AppDatabase,
              $GeneratedImagesTable,
              GeneratedImage
            >,
          ),
          GeneratedImage,
          PrefetchHooks Function()
        > {
  $$GeneratedImagesTableTableManager(
    _$AppDatabase db,
    $GeneratedImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GeneratedImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GeneratedImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GeneratedImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> projectId = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<String?> referenceImagePath = const Value.absent(),
                Value<int> starRating = const Value.absent(),
                Value<String> defectTagsJson = const Value.absent(),
                Value<String> thinkingLog = const Value.absent(),
                Value<double> cost = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GeneratedImagesCompanion(
                id: id,
                projectId: projectId,
                prompt: prompt,
                imagePath: imagePath,
                referenceImagePath: referenceImagePath,
                starRating: starRating,
                defectTagsJson: defectTagsJson,
                thinkingLog: thinkingLog,
                cost: cost,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int projectId,
                required String prompt,
                required String imagePath,
                Value<String?> referenceImagePath = const Value.absent(),
                Value<int> starRating = const Value.absent(),
                Value<String> defectTagsJson = const Value.absent(),
                Value<String> thinkingLog = const Value.absent(),
                Value<double> cost = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GeneratedImagesCompanion.insert(
                id: id,
                projectId: projectId,
                prompt: prompt,
                imagePath: imagePath,
                referenceImagePath: referenceImagePath,
                starRating: starRating,
                defectTagsJson: defectTagsJson,
                thinkingLog: thinkingLog,
                cost: cost,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GeneratedImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeneratedImagesTable,
      GeneratedImage,
      $$GeneratedImagesTableFilterComposer,
      $$GeneratedImagesTableOrderingComposer,
      $$GeneratedImagesTableAnnotationComposer,
      $$GeneratedImagesTableCreateCompanionBuilder,
      $$GeneratedImagesTableUpdateCompanionBuilder,
      (
        GeneratedImage,
        BaseReferences<_$AppDatabase, $GeneratedImagesTable, GeneratedImage>,
      ),
      GeneratedImage,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$InspirationsTableTableManager get inspirations =>
      $$InspirationsTableTableManager(_db, _db.inspirations);
  $$PromptChipsTableTableManager get promptChips =>
      $$PromptChipsTableTableManager(_db, _db.promptChips);
  $$GeneratedImagesTableTableManager get generatedImages =>
      $$GeneratedImagesTableTableManager(_db, _db.generatedImages);
}
