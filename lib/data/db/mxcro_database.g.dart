// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mxcro_database.dart';

// ignore_for_file: type=lint
mixin _$NotesDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $NotesTable get notes => attachedDatabase.notes;
  NotesDaoManager get managers => NotesDaoManager(this);
}

class NotesDaoManager {
  final _$NotesDaoMixin _db;
  NotesDaoManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db.attachedDatabase, _db.notes);
}

mixin _$TasksDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $TasksTable get tasks => attachedDatabase.tasks;
  TasksDaoManager get managers => TasksDaoManager(this);
}

class TasksDaoManager {
  final _$TasksDaoMixin _db;
  TasksDaoManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
}

mixin _$AlarmsDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $AlarmsTable get alarms => attachedDatabase.alarms;
  AlarmsDaoManager get managers => AlarmsDaoManager(this);
}

class AlarmsDaoManager {
  final _$AlarmsDaoMixin _db;
  AlarmsDaoManager(this._db);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db.attachedDatabase, _db.alarms);
}

mixin _$WidgetPositionsDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $WidgetPositionsTable get widgetPositions => attachedDatabase.widgetPositions;
  WidgetPositionsDaoManager get managers => WidgetPositionsDaoManager(this);
}

class WidgetPositionsDaoManager {
  final _$WidgetPositionsDaoMixin _db;
  WidgetPositionsDaoManager(this._db);
  $$WidgetPositionsTableTableManager get widgetPositions =>
      $$WidgetPositionsTableTableManager(
        _db.attachedDatabase,
        _db.widgetPositions,
      );
}

mixin _$ClipboardDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $ClipboardEntriesTable get clipboardEntries =>
      attachedDatabase.clipboardEntries;
  ClipboardDaoManager get managers => ClipboardDaoManager(this);
}

class ClipboardDaoManager {
  final _$ClipboardDaoMixin _db;
  ClipboardDaoManager(this._db);
  $$ClipboardEntriesTableTableManager get clipboardEntries =>
      $$ClipboardEntriesTableTableManager(
        _db.attachedDatabase,
        _db.clipboardEntries,
      );
}

mixin _$VibeCoderDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $PromptTemplatesTable get promptTemplates => attachedDatabase.promptTemplates;
  $TextSnippetsTable get textSnippets => attachedDatabase.textSnippets;
  $VaultSecretsTable get vaultSecrets => attachedDatabase.vaultSecrets;
  VibeCoderDaoManager get managers => VibeCoderDaoManager(this);
}

class VibeCoderDaoManager {
  final _$VibeCoderDaoMixin _db;
  VibeCoderDaoManager(this._db);
  $$PromptTemplatesTableTableManager get promptTemplates =>
      $$PromptTemplatesTableTableManager(
        _db.attachedDatabase,
        _db.promptTemplates,
      );
  $$TextSnippetsTableTableManager get textSnippets =>
      $$TextSnippetsTableTableManager(_db.attachedDatabase, _db.textSnippets);
  $$VaultSecretsTableTableManager get vaultSecrets =>
      $$VaultSecretsTableTableManager(_db.attachedDatabase, _db.vaultSecrets);
}

mixin _$SyncOutboxDaoMixin on DatabaseAccessor<MxcroDatabase> {
  $SyncOutboxTable get syncOutbox => attachedDatabase.syncOutbox;
  SyncOutboxDaoManager get managers => SyncOutboxDaoManager(this);
}

class SyncOutboxDaoManager {
  final _$SyncOutboxDaoMixin _db;
  SyncOutboxDaoManager(this._db);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db.attachedDatabase, _db.syncOutbox);
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _blocksJsonMeta = const VerificationMeta(
    'blocksJson',
  );
  @override
  late final GeneratedColumn<String> blocksJson = GeneratedColumn<String>(
    'blocks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _accentColorMeta = const VerificationMeta(
    'accentColor',
  );
  @override
  late final GeneratedColumn<String> accentColor = GeneratedColumn<String>(
    'accent_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isTrashedMeta = const VerificationMeta(
    'isTrashed',
  );
  @override
  late final GeneratedColumn<bool> isTrashed = GeneratedColumn<bool>(
    'is_trashed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_trashed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trashedAtMeta = const VerificationMeta(
    'trashedAt',
  );
  @override
  late final GeneratedColumn<DateTime> trashedAt = GeneratedColumn<DateTime>(
    'trashed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selfDestructAtMeta = const VerificationMeta(
    'selfDestructAt',
  );
  @override
  late final GeneratedColumn<int> selfDestructAt = GeneratedColumn<int>(
    'self_destruct_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderPathMeta = const VerificationMeta(
    'folderPath',
  );
  @override
  late final GeneratedColumn<String> folderPath = GeneratedColumn<String>(
    'folder_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _wikiLinksJsonMeta = const VerificationMeta(
    'wikiLinksJson',
  );
  @override
  late final GeneratedColumn<String> wikiLinksJson = GeneratedColumn<String>(
    'wiki_links_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _versionHistoryJsonMeta =
      const VerificationMeta('versionHistoryJson');
  @override
  late final GeneratedColumn<String> versionHistoryJson =
      GeneratedColumn<String>(
        'version_history_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    blocksJson,
    rawText,
    tagsJson,
    accentColor,
    isPinned,
    isArchived,
    isTrashed,
    trashedAt,
    selfDestructAt,
    folderPath,
    wikiLinksJson,
    versionHistoryJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('blocks_json')) {
      context.handle(
        _blocksJsonMeta,
        blocksJson.isAcceptableOrUnknown(data['blocks_json']!, _blocksJsonMeta),
      );
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('accent_color')) {
      context.handle(
        _accentColorMeta,
        accentColor.isAcceptableOrUnknown(
          data['accent_color']!,
          _accentColorMeta,
        ),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_trashed')) {
      context.handle(
        _isTrashedMeta,
        isTrashed.isAcceptableOrUnknown(data['is_trashed']!, _isTrashedMeta),
      );
    }
    if (data.containsKey('trashed_at')) {
      context.handle(
        _trashedAtMeta,
        trashedAt.isAcceptableOrUnknown(data['trashed_at']!, _trashedAtMeta),
      );
    }
    if (data.containsKey('self_destruct_at')) {
      context.handle(
        _selfDestructAtMeta,
        selfDestructAt.isAcceptableOrUnknown(
          data['self_destruct_at']!,
          _selfDestructAtMeta,
        ),
      );
    }
    if (data.containsKey('folder_path')) {
      context.handle(
        _folderPathMeta,
        folderPath.isAcceptableOrUnknown(data['folder_path']!, _folderPathMeta),
      );
    }
    if (data.containsKey('wiki_links_json')) {
      context.handle(
        _wikiLinksJsonMeta,
        wikiLinksJson.isAcceptableOrUnknown(
          data['wiki_links_json']!,
          _wikiLinksJsonMeta,
        ),
      );
    }
    if (data.containsKey('version_history_json')) {
      context.handle(
        _versionHistoryJsonMeta,
        versionHistoryJson.isAcceptableOrUnknown(
          data['version_history_json']!,
          _versionHistoryJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      blocksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocks_json'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      accentColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_color'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isTrashed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_trashed'],
      )!,
      trashedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trashed_at'],
      ),
      selfDestructAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}self_destruct_at'],
      ),
      folderPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_path'],
      )!,
      wikiLinksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wiki_links_json'],
      )!,
      versionHistoryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_history_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final String id;
  final String title;
  final String blocksJson;
  final String rawText;
  final String tagsJson;
  final String? accentColor;
  final bool isPinned;
  final bool isArchived;
  final bool isTrashed;
  final DateTime? trashedAt;
  final int? selfDestructAt;
  final String folderPath;
  final String wikiLinksJson;
  final String versionHistoryJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Note({
    required this.id,
    required this.title,
    required this.blocksJson,
    required this.rawText,
    required this.tagsJson,
    this.accentColor,
    required this.isPinned,
    required this.isArchived,
    required this.isTrashed,
    this.trashedAt,
    this.selfDestructAt,
    required this.folderPath,
    required this.wikiLinksJson,
    required this.versionHistoryJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['blocks_json'] = Variable<String>(blocksJson);
    map['raw_text'] = Variable<String>(rawText);
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || accentColor != null) {
      map['accent_color'] = Variable<String>(accentColor);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_trashed'] = Variable<bool>(isTrashed);
    if (!nullToAbsent || trashedAt != null) {
      map['trashed_at'] = Variable<DateTime>(trashedAt);
    }
    if (!nullToAbsent || selfDestructAt != null) {
      map['self_destruct_at'] = Variable<int>(selfDestructAt);
    }
    map['folder_path'] = Variable<String>(folderPath);
    map['wiki_links_json'] = Variable<String>(wikiLinksJson);
    map['version_history_json'] = Variable<String>(versionHistoryJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      title: Value(title),
      blocksJson: Value(blocksJson),
      rawText: Value(rawText),
      tagsJson: Value(tagsJson),
      accentColor: accentColor == null && nullToAbsent
          ? const Value.absent()
          : Value(accentColor),
      isPinned: Value(isPinned),
      isArchived: Value(isArchived),
      isTrashed: Value(isTrashed),
      trashedAt: trashedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(trashedAt),
      selfDestructAt: selfDestructAt == null && nullToAbsent
          ? const Value.absent()
          : Value(selfDestructAt),
      folderPath: Value(folderPath),
      wikiLinksJson: Value(wikiLinksJson),
      versionHistoryJson: Value(versionHistoryJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      blocksJson: serializer.fromJson<String>(json['blocksJson']),
      rawText: serializer.fromJson<String>(json['rawText']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      accentColor: serializer.fromJson<String?>(json['accentColor']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isTrashed: serializer.fromJson<bool>(json['isTrashed']),
      trashedAt: serializer.fromJson<DateTime?>(json['trashedAt']),
      selfDestructAt: serializer.fromJson<int?>(json['selfDestructAt']),
      folderPath: serializer.fromJson<String>(json['folderPath']),
      wikiLinksJson: serializer.fromJson<String>(json['wikiLinksJson']),
      versionHistoryJson: serializer.fromJson<String>(
        json['versionHistoryJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'blocksJson': serializer.toJson<String>(blocksJson),
      'rawText': serializer.toJson<String>(rawText),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'accentColor': serializer.toJson<String?>(accentColor),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isTrashed': serializer.toJson<bool>(isTrashed),
      'trashedAt': serializer.toJson<DateTime?>(trashedAt),
      'selfDestructAt': serializer.toJson<int?>(selfDestructAt),
      'folderPath': serializer.toJson<String>(folderPath),
      'wikiLinksJson': serializer.toJson<String>(wikiLinksJson),
      'versionHistoryJson': serializer.toJson<String>(versionHistoryJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Note copyWith({
    String? id,
    String? title,
    String? blocksJson,
    String? rawText,
    String? tagsJson,
    Value<String?> accentColor = const Value.absent(),
    bool? isPinned,
    bool? isArchived,
    bool? isTrashed,
    Value<DateTime?> trashedAt = const Value.absent(),
    Value<int?> selfDestructAt = const Value.absent(),
    String? folderPath,
    String? wikiLinksJson,
    String? versionHistoryJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    blocksJson: blocksJson ?? this.blocksJson,
    rawText: rawText ?? this.rawText,
    tagsJson: tagsJson ?? this.tagsJson,
    accentColor: accentColor.present ? accentColor.value : this.accentColor,
    isPinned: isPinned ?? this.isPinned,
    isArchived: isArchived ?? this.isArchived,
    isTrashed: isTrashed ?? this.isTrashed,
    trashedAt: trashedAt.present ? trashedAt.value : this.trashedAt,
    selfDestructAt: selfDestructAt.present
        ? selfDestructAt.value
        : this.selfDestructAt,
    folderPath: folderPath ?? this.folderPath,
    wikiLinksJson: wikiLinksJson ?? this.wikiLinksJson,
    versionHistoryJson: versionHistoryJson ?? this.versionHistoryJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      blocksJson: data.blocksJson.present
          ? data.blocksJson.value
          : this.blocksJson,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      accentColor: data.accentColor.present
          ? data.accentColor.value
          : this.accentColor,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isTrashed: data.isTrashed.present ? data.isTrashed.value : this.isTrashed,
      trashedAt: data.trashedAt.present ? data.trashedAt.value : this.trashedAt,
      selfDestructAt: data.selfDestructAt.present
          ? data.selfDestructAt.value
          : this.selfDestructAt,
      folderPath: data.folderPath.present
          ? data.folderPath.value
          : this.folderPath,
      wikiLinksJson: data.wikiLinksJson.present
          ? data.wikiLinksJson.value
          : this.wikiLinksJson,
      versionHistoryJson: data.versionHistoryJson.present
          ? data.versionHistoryJson.value
          : this.versionHistoryJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('rawText: $rawText, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('accentColor: $accentColor, ')
          ..write('isPinned: $isPinned, ')
          ..write('isArchived: $isArchived, ')
          ..write('isTrashed: $isTrashed, ')
          ..write('trashedAt: $trashedAt, ')
          ..write('selfDestructAt: $selfDestructAt, ')
          ..write('folderPath: $folderPath, ')
          ..write('wikiLinksJson: $wikiLinksJson, ')
          ..write('versionHistoryJson: $versionHistoryJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    blocksJson,
    rawText,
    tagsJson,
    accentColor,
    isPinned,
    isArchived,
    isTrashed,
    trashedAt,
    selfDestructAt,
    folderPath,
    wikiLinksJson,
    versionHistoryJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.title == this.title &&
          other.blocksJson == this.blocksJson &&
          other.rawText == this.rawText &&
          other.tagsJson == this.tagsJson &&
          other.accentColor == this.accentColor &&
          other.isPinned == this.isPinned &&
          other.isArchived == this.isArchived &&
          other.isTrashed == this.isTrashed &&
          other.trashedAt == this.trashedAt &&
          other.selfDestructAt == this.selfDestructAt &&
          other.folderPath == this.folderPath &&
          other.wikiLinksJson == this.wikiLinksJson &&
          other.versionHistoryJson == this.versionHistoryJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> blocksJson;
  final Value<String> rawText;
  final Value<String> tagsJson;
  final Value<String?> accentColor;
  final Value<bool> isPinned;
  final Value<bool> isArchived;
  final Value<bool> isTrashed;
  final Value<DateTime?> trashedAt;
  final Value<int?> selfDestructAt;
  final Value<String> folderPath;
  final Value<String> wikiLinksJson;
  final Value<String> versionHistoryJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.blocksJson = const Value.absent(),
    this.rawText = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.accentColor = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isTrashed = const Value.absent(),
    this.trashedAt = const Value.absent(),
    this.selfDestructAt = const Value.absent(),
    this.folderPath = const Value.absent(),
    this.wikiLinksJson = const Value.absent(),
    this.versionHistoryJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    this.blocksJson = const Value.absent(),
    this.rawText = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.accentColor = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isTrashed = const Value.absent(),
    this.trashedAt = const Value.absent(),
    this.selfDestructAt = const Value.absent(),
    this.folderPath = const Value.absent(),
    this.wikiLinksJson = const Value.absent(),
    this.versionHistoryJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Note> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? blocksJson,
    Expression<String>? rawText,
    Expression<String>? tagsJson,
    Expression<String>? accentColor,
    Expression<bool>? isPinned,
    Expression<bool>? isArchived,
    Expression<bool>? isTrashed,
    Expression<DateTime>? trashedAt,
    Expression<int>? selfDestructAt,
    Expression<String>? folderPath,
    Expression<String>? wikiLinksJson,
    Expression<String>? versionHistoryJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (blocksJson != null) 'blocks_json': blocksJson,
      if (rawText != null) 'raw_text': rawText,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (accentColor != null) 'accent_color': accentColor,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isArchived != null) 'is_archived': isArchived,
      if (isTrashed != null) 'is_trashed': isTrashed,
      if (trashedAt != null) 'trashed_at': trashedAt,
      if (selfDestructAt != null) 'self_destruct_at': selfDestructAt,
      if (folderPath != null) 'folder_path': folderPath,
      if (wikiLinksJson != null) 'wiki_links_json': wikiLinksJson,
      if (versionHistoryJson != null)
        'version_history_json': versionHistoryJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? blocksJson,
    Value<String>? rawText,
    Value<String>? tagsJson,
    Value<String?>? accentColor,
    Value<bool>? isPinned,
    Value<bool>? isArchived,
    Value<bool>? isTrashed,
    Value<DateTime?>? trashedAt,
    Value<int?>? selfDestructAt,
    Value<String>? folderPath,
    Value<String>? wikiLinksJson,
    Value<String>? versionHistoryJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      blocksJson: blocksJson ?? this.blocksJson,
      rawText: rawText ?? this.rawText,
      tagsJson: tagsJson ?? this.tagsJson,
      accentColor: accentColor ?? this.accentColor,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isTrashed: isTrashed ?? this.isTrashed,
      trashedAt: trashedAt ?? this.trashedAt,
      selfDestructAt: selfDestructAt ?? this.selfDestructAt,
      folderPath: folderPath ?? this.folderPath,
      wikiLinksJson: wikiLinksJson ?? this.wikiLinksJson,
      versionHistoryJson: versionHistoryJson ?? this.versionHistoryJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (blocksJson.present) {
      map['blocks_json'] = Variable<String>(blocksJson.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (accentColor.present) {
      map['accent_color'] = Variable<String>(accentColor.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isTrashed.present) {
      map['is_trashed'] = Variable<bool>(isTrashed.value);
    }
    if (trashedAt.present) {
      map['trashed_at'] = Variable<DateTime>(trashedAt.value);
    }
    if (selfDestructAt.present) {
      map['self_destruct_at'] = Variable<int>(selfDestructAt.value);
    }
    if (folderPath.present) {
      map['folder_path'] = Variable<String>(folderPath.value);
    }
    if (wikiLinksJson.present) {
      map['wiki_links_json'] = Variable<String>(wikiLinksJson.value);
    }
    if (versionHistoryJson.present) {
      map['version_history_json'] = Variable<String>(versionHistoryJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('rawText: $rawText, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('accentColor: $accentColor, ')
          ..write('isPinned: $isPinned, ')
          ..write('isArchived: $isArchived, ')
          ..write('isTrashed: $isTrashed, ')
          ..write('trashedAt: $trashedAt, ')
          ..write('selfDestructAt: $selfDestructAt, ')
          ..write('folderPath: $folderPath, ')
          ..write('wikiLinksJson: $wikiLinksJson, ')
          ..write('versionHistoryJson: $versionHistoryJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rruleMeta = const VerificationMeta('rrule');
  @override
  late final GeneratedColumn<String> rrule = GeneratedColumn<String>(
    'rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _folderPathMeta = const VerificationMeta(
    'folderPath',
  );
  @override
  late final GeneratedColumn<String> folderPath = GeneratedColumn<String>(
    'folder_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentId,
    title,
    notes,
    tagsJson,
    priority,
    isCompleted,
    completedAt,
    dueDate,
    rrule,
    sortOrder,
    folderPath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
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
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('rrule')) {
      context.handle(
        _rruleMeta,
        rrule.isAcceptableOrUnknown(data['rrule']!, _rruleMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('folder_path')) {
      context.handle(
        _folderPathMeta,
        folderPath.isAcceptableOrUnknown(data['folder_path']!, _folderPathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      rrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rrule'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      folderPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_path'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final String? parentId;
  final String title;
  final String notes;
  final String tagsJson;
  final int priority;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? dueDate;
  final String? rrule;
  final int sortOrder;
  final String folderPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Task({
    required this.id,
    this.parentId,
    required this.title,
    required this.notes,
    required this.tagsJson,
    required this.priority,
    required this.isCompleted,
    this.completedAt,
    this.dueDate,
    this.rrule,
    required this.sortOrder,
    required this.folderPath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['title'] = Variable<String>(title);
    map['notes'] = Variable<String>(notes);
    map['tags_json'] = Variable<String>(tagsJson);
    map['priority'] = Variable<int>(priority);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || rrule != null) {
      map['rrule'] = Variable<String>(rrule);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['folder_path'] = Variable<String>(folderPath);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      title: Value(title),
      notes: Value(notes),
      tagsJson: Value(tagsJson),
      priority: Value(priority),
      isCompleted: Value(isCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      rrule: rrule == null && nullToAbsent
          ? const Value.absent()
          : Value(rrule),
      sortOrder: Value(sortOrder),
      folderPath: Value(folderPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String>(json['notes']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      priority: serializer.fromJson<int>(json['priority']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      folderPath: serializer.fromJson<String>(json['folderPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'parentId': serializer.toJson<String?>(parentId),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String>(notes),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'priority': serializer.toJson<int>(priority),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'dueDate': serializer.toJson<String?>(dueDate),
      'rrule': serializer.toJson<String?>(rrule),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'folderPath': serializer.toJson<String>(folderPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Task copyWith({
    String? id,
    Value<String?> parentId = const Value.absent(),
    String? title,
    String? notes,
    String? tagsJson,
    int? priority,
    bool? isCompleted,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> dueDate = const Value.absent(),
    Value<String?> rrule = const Value.absent(),
    int? sortOrder,
    String? folderPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Task(
    id: id ?? this.id,
    parentId: parentId.present ? parentId.value : this.parentId,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    tagsJson: tagsJson ?? this.tagsJson,
    priority: priority ?? this.priority,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    rrule: rrule.present ? rrule.value : this.rrule,
    sortOrder: sortOrder ?? this.sortOrder,
    folderPath: folderPath ?? this.folderPath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      priority: data.priority.present ? data.priority.value : this.priority,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      rrule: data.rrule.present ? data.rrule.value : this.rrule,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      folderPath: data.folderPath.present
          ? data.folderPath.value
          : this.folderPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('priority: $priority, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('dueDate: $dueDate, ')
          ..write('rrule: $rrule, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('folderPath: $folderPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentId,
    title,
    notes,
    tagsJson,
    priority,
    isCompleted,
    completedAt,
    dueDate,
    rrule,
    sortOrder,
    folderPath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.tagsJson == this.tagsJson &&
          other.priority == this.priority &&
          other.isCompleted == this.isCompleted &&
          other.completedAt == this.completedAt &&
          other.dueDate == this.dueDate &&
          other.rrule == this.rrule &&
          other.sortOrder == this.sortOrder &&
          other.folderPath == this.folderPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<String?> parentId;
  final Value<String> title;
  final Value<String> notes;
  final Value<String> tagsJson;
  final Value<int> priority;
  final Value<bool> isCompleted;
  final Value<DateTime?> completedAt;
  final Value<String?> dueDate;
  final Value<String?> rrule;
  final Value<int> sortOrder;
  final Value<String> folderPath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.rrule = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.folderPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    this.parentId = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.rrule = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.folderPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<String>? parentId,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? tagsJson,
    Expression<int>? priority,
    Expression<bool>? isCompleted,
    Expression<DateTime>? completedAt,
    Expression<String>? dueDate,
    Expression<String>? rrule,
    Expression<int>? sortOrder,
    Expression<String>? folderPath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (priority != null) 'priority': priority,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (dueDate != null) 'due_date': dueDate,
      if (rrule != null) 'rrule': rrule,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (folderPath != null) 'folder_path': folderPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String?>? parentId,
    Value<String>? title,
    Value<String>? notes,
    Value<String>? tagsJson,
    Value<int>? priority,
    Value<bool>? isCompleted,
    Value<DateTime?>? completedAt,
    Value<String?>? dueDate,
    Value<String?>? rrule,
    Value<int>? sortOrder,
    Value<String>? folderPath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      tagsJson: tagsJson ?? this.tagsJson,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      dueDate: dueDate ?? this.dueDate,
      rrule: rrule ?? this.rrule,
      sortOrder: sortOrder ?? this.sortOrder,
      folderPath: folderPath ?? this.folderPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (rrule.present) {
      map['rrule'] = Variable<String>(rrule.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (folderPath.present) {
      map['folder_path'] = Variable<String>(folderPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('priority: $priority, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('dueDate: $dueDate, ')
          ..write('rrule: $rrule, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('folderPath: $folderPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlarmsTable extends Alarms with TableInfo<$AlarmsTable, Alarm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedTaskIdMeta = const VerificationMeta(
    'linkedTaskId',
  );
  @override
  late final GeneratedColumn<String> linkedTaskId = GeneratedColumn<String>(
    'linked_task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedNoteIdMeta = const VerificationMeta(
    'linkedNoteId',
  );
  @override
  late final GeneratedColumn<String> linkedNoteId = GeneratedColumn<String>(
    'linked_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fireAtMsMeta = const VerificationMeta(
    'fireAtMs',
  );
  @override
  late final GeneratedColumn<int> fireAtMs = GeneratedColumn<int>(
    'fire_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rruleMeta = const VerificationMeta('rrule');
  @override
  late final GeneratedColumn<String> rrule = GeneratedColumn<String>(
    'rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertModeMeta = const VerificationMeta(
    'alertMode',
  );
  @override
  late final GeneratedColumn<String> alertMode = GeneratedColumn<String>(
    'alert_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gentle_ping'),
  );
  static const VerificationMeta _ringtonePathMeta = const VerificationMeta(
    'ringtonePath',
  );
  @override
  late final GeneratedColumn<String> ringtonePath = GeneratedColumn<String>(
    'ringtone_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('aurora_chime.wav'),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<int> state = GeneratedColumn<int>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _challengeMeta = const VerificationMeta(
    'challenge',
  );
  @override
  late final GeneratedColumn<String> challenge = GeneratedColumn<String>(
    'challenge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _platformHandleMeta = const VerificationMeta(
    'platformHandle',
  );
  @override
  late final GeneratedColumn<int> platformHandle = GeneratedColumn<int>(
    'platform_handle',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    linkedTaskId,
    linkedNoteId,
    title,
    body,
    fireAtMs,
    rrule,
    alertMode,
    ringtonePath,
    state,
    challenge,
    platformHandle,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarms';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alarm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('linked_task_id')) {
      context.handle(
        _linkedTaskIdMeta,
        linkedTaskId.isAcceptableOrUnknown(
          data['linked_task_id']!,
          _linkedTaskIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_note_id')) {
      context.handle(
        _linkedNoteIdMeta,
        linkedNoteId.isAcceptableOrUnknown(
          data['linked_note_id']!,
          _linkedNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('fire_at_ms')) {
      context.handle(
        _fireAtMsMeta,
        fireAtMs.isAcceptableOrUnknown(data['fire_at_ms']!, _fireAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_fireAtMsMeta);
    }
    if (data.containsKey('rrule')) {
      context.handle(
        _rruleMeta,
        rrule.isAcceptableOrUnknown(data['rrule']!, _rruleMeta),
      );
    }
    if (data.containsKey('alert_mode')) {
      context.handle(
        _alertModeMeta,
        alertMode.isAcceptableOrUnknown(data['alert_mode']!, _alertModeMeta),
      );
    }
    if (data.containsKey('ringtone_path')) {
      context.handle(
        _ringtonePathMeta,
        ringtonePath.isAcceptableOrUnknown(
          data['ringtone_path']!,
          _ringtonePathMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('challenge')) {
      context.handle(
        _challengeMeta,
        challenge.isAcceptableOrUnknown(data['challenge']!, _challengeMeta),
      );
    }
    if (data.containsKey('platform_handle')) {
      context.handle(
        _platformHandleMeta,
        platformHandle.isAcceptableOrUnknown(
          data['platform_handle']!,
          _platformHandleMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Alarm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alarm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      linkedTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_task_id'],
      ),
      linkedNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_note_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      fireAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fire_at_ms'],
      )!,
      rrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rrule'],
      ),
      alertMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_mode'],
      )!,
      ringtonePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ringtone_path'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state'],
      )!,
      challenge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge'],
      )!,
      platformHandle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}platform_handle'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AlarmsTable createAlias(String alias) {
    return $AlarmsTable(attachedDatabase, alias);
  }
}

class Alarm extends DataClass implements Insertable<Alarm> {
  final String id;
  final String? linkedTaskId;
  final String? linkedNoteId;
  final String title;
  final String body;
  final int fireAtMs;
  final String? rrule;
  final String alertMode;
  final String ringtonePath;
  final int state;
  final String challenge;
  final int? platformHandle;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Alarm({
    required this.id,
    this.linkedTaskId,
    this.linkedNoteId,
    required this.title,
    required this.body,
    required this.fireAtMs,
    this.rrule,
    required this.alertMode,
    required this.ringtonePath,
    required this.state,
    required this.challenge,
    this.platformHandle,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || linkedTaskId != null) {
      map['linked_task_id'] = Variable<String>(linkedTaskId);
    }
    if (!nullToAbsent || linkedNoteId != null) {
      map['linked_note_id'] = Variable<String>(linkedNoteId);
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['fire_at_ms'] = Variable<int>(fireAtMs);
    if (!nullToAbsent || rrule != null) {
      map['rrule'] = Variable<String>(rrule);
    }
    map['alert_mode'] = Variable<String>(alertMode);
    map['ringtone_path'] = Variable<String>(ringtonePath);
    map['state'] = Variable<int>(state);
    map['challenge'] = Variable<String>(challenge);
    if (!nullToAbsent || platformHandle != null) {
      map['platform_handle'] = Variable<int>(platformHandle);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AlarmsCompanion toCompanion(bool nullToAbsent) {
    return AlarmsCompanion(
      id: Value(id),
      linkedTaskId: linkedTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedTaskId),
      linkedNoteId: linkedNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedNoteId),
      title: Value(title),
      body: Value(body),
      fireAtMs: Value(fireAtMs),
      rrule: rrule == null && nullToAbsent
          ? const Value.absent()
          : Value(rrule),
      alertMode: Value(alertMode),
      ringtonePath: Value(ringtonePath),
      state: Value(state),
      challenge: Value(challenge),
      platformHandle: platformHandle == null && nullToAbsent
          ? const Value.absent()
          : Value(platformHandle),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Alarm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alarm(
      id: serializer.fromJson<String>(json['id']),
      linkedTaskId: serializer.fromJson<String?>(json['linkedTaskId']),
      linkedNoteId: serializer.fromJson<String?>(json['linkedNoteId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      fireAtMs: serializer.fromJson<int>(json['fireAtMs']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      alertMode: serializer.fromJson<String>(json['alertMode']),
      ringtonePath: serializer.fromJson<String>(json['ringtonePath']),
      state: serializer.fromJson<int>(json['state']),
      challenge: serializer.fromJson<String>(json['challenge']),
      platformHandle: serializer.fromJson<int?>(json['platformHandle']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'linkedTaskId': serializer.toJson<String?>(linkedTaskId),
      'linkedNoteId': serializer.toJson<String?>(linkedNoteId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'fireAtMs': serializer.toJson<int>(fireAtMs),
      'rrule': serializer.toJson<String?>(rrule),
      'alertMode': serializer.toJson<String>(alertMode),
      'ringtonePath': serializer.toJson<String>(ringtonePath),
      'state': serializer.toJson<int>(state),
      'challenge': serializer.toJson<String>(challenge),
      'platformHandle': serializer.toJson<int?>(platformHandle),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Alarm copyWith({
    String? id,
    Value<String?> linkedTaskId = const Value.absent(),
    Value<String?> linkedNoteId = const Value.absent(),
    String? title,
    String? body,
    int? fireAtMs,
    Value<String?> rrule = const Value.absent(),
    String? alertMode,
    String? ringtonePath,
    int? state,
    String? challenge,
    Value<int?> platformHandle = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Alarm(
    id: id ?? this.id,
    linkedTaskId: linkedTaskId.present ? linkedTaskId.value : this.linkedTaskId,
    linkedNoteId: linkedNoteId.present ? linkedNoteId.value : this.linkedNoteId,
    title: title ?? this.title,
    body: body ?? this.body,
    fireAtMs: fireAtMs ?? this.fireAtMs,
    rrule: rrule.present ? rrule.value : this.rrule,
    alertMode: alertMode ?? this.alertMode,
    ringtonePath: ringtonePath ?? this.ringtonePath,
    state: state ?? this.state,
    challenge: challenge ?? this.challenge,
    platformHandle: platformHandle.present
        ? platformHandle.value
        : this.platformHandle,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Alarm copyWithCompanion(AlarmsCompanion data) {
    return Alarm(
      id: data.id.present ? data.id.value : this.id,
      linkedTaskId: data.linkedTaskId.present
          ? data.linkedTaskId.value
          : this.linkedTaskId,
      linkedNoteId: data.linkedNoteId.present
          ? data.linkedNoteId.value
          : this.linkedNoteId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      fireAtMs: data.fireAtMs.present ? data.fireAtMs.value : this.fireAtMs,
      rrule: data.rrule.present ? data.rrule.value : this.rrule,
      alertMode: data.alertMode.present ? data.alertMode.value : this.alertMode,
      ringtonePath: data.ringtonePath.present
          ? data.ringtonePath.value
          : this.ringtonePath,
      state: data.state.present ? data.state.value : this.state,
      challenge: data.challenge.present ? data.challenge.value : this.challenge,
      platformHandle: data.platformHandle.present
          ? data.platformHandle.value
          : this.platformHandle,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alarm(')
          ..write('id: $id, ')
          ..write('linkedTaskId: $linkedTaskId, ')
          ..write('linkedNoteId: $linkedNoteId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('fireAtMs: $fireAtMs, ')
          ..write('rrule: $rrule, ')
          ..write('alertMode: $alertMode, ')
          ..write('ringtonePath: $ringtonePath, ')
          ..write('state: $state, ')
          ..write('challenge: $challenge, ')
          ..write('platformHandle: $platformHandle, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    linkedTaskId,
    linkedNoteId,
    title,
    body,
    fireAtMs,
    rrule,
    alertMode,
    ringtonePath,
    state,
    challenge,
    platformHandle,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alarm &&
          other.id == this.id &&
          other.linkedTaskId == this.linkedTaskId &&
          other.linkedNoteId == this.linkedNoteId &&
          other.title == this.title &&
          other.body == this.body &&
          other.fireAtMs == this.fireAtMs &&
          other.rrule == this.rrule &&
          other.alertMode == this.alertMode &&
          other.ringtonePath == this.ringtonePath &&
          other.state == this.state &&
          other.challenge == this.challenge &&
          other.platformHandle == this.platformHandle &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AlarmsCompanion extends UpdateCompanion<Alarm> {
  final Value<String> id;
  final Value<String?> linkedTaskId;
  final Value<String?> linkedNoteId;
  final Value<String> title;
  final Value<String> body;
  final Value<int> fireAtMs;
  final Value<String?> rrule;
  final Value<String> alertMode;
  final Value<String> ringtonePath;
  final Value<int> state;
  final Value<String> challenge;
  final Value<int?> platformHandle;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AlarmsCompanion({
    this.id = const Value.absent(),
    this.linkedTaskId = const Value.absent(),
    this.linkedNoteId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.fireAtMs = const Value.absent(),
    this.rrule = const Value.absent(),
    this.alertMode = const Value.absent(),
    this.ringtonePath = const Value.absent(),
    this.state = const Value.absent(),
    this.challenge = const Value.absent(),
    this.platformHandle = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlarmsCompanion.insert({
    required String id,
    this.linkedTaskId = const Value.absent(),
    this.linkedNoteId = const Value.absent(),
    required String title,
    this.body = const Value.absent(),
    required int fireAtMs,
    this.rrule = const Value.absent(),
    this.alertMode = const Value.absent(),
    this.ringtonePath = const Value.absent(),
    this.state = const Value.absent(),
    this.challenge = const Value.absent(),
    this.platformHandle = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       fireAtMs = Value(fireAtMs);
  static Insertable<Alarm> custom({
    Expression<String>? id,
    Expression<String>? linkedTaskId,
    Expression<String>? linkedNoteId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? fireAtMs,
    Expression<String>? rrule,
    Expression<String>? alertMode,
    Expression<String>? ringtonePath,
    Expression<int>? state,
    Expression<String>? challenge,
    Expression<int>? platformHandle,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (linkedTaskId != null) 'linked_task_id': linkedTaskId,
      if (linkedNoteId != null) 'linked_note_id': linkedNoteId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (fireAtMs != null) 'fire_at_ms': fireAtMs,
      if (rrule != null) 'rrule': rrule,
      if (alertMode != null) 'alert_mode': alertMode,
      if (ringtonePath != null) 'ringtone_path': ringtonePath,
      if (state != null) 'state': state,
      if (challenge != null) 'challenge': challenge,
      if (platformHandle != null) 'platform_handle': platformHandle,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlarmsCompanion copyWith({
    Value<String>? id,
    Value<String?>? linkedTaskId,
    Value<String?>? linkedNoteId,
    Value<String>? title,
    Value<String>? body,
    Value<int>? fireAtMs,
    Value<String?>? rrule,
    Value<String>? alertMode,
    Value<String>? ringtonePath,
    Value<int>? state,
    Value<String>? challenge,
    Value<int?>? platformHandle,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AlarmsCompanion(
      id: id ?? this.id,
      linkedTaskId: linkedTaskId ?? this.linkedTaskId,
      linkedNoteId: linkedNoteId ?? this.linkedNoteId,
      title: title ?? this.title,
      body: body ?? this.body,
      fireAtMs: fireAtMs ?? this.fireAtMs,
      rrule: rrule ?? this.rrule,
      alertMode: alertMode ?? this.alertMode,
      ringtonePath: ringtonePath ?? this.ringtonePath,
      state: state ?? this.state,
      challenge: challenge ?? this.challenge,
      platformHandle: platformHandle ?? this.platformHandle,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (linkedTaskId.present) {
      map['linked_task_id'] = Variable<String>(linkedTaskId.value);
    }
    if (linkedNoteId.present) {
      map['linked_note_id'] = Variable<String>(linkedNoteId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (fireAtMs.present) {
      map['fire_at_ms'] = Variable<int>(fireAtMs.value);
    }
    if (rrule.present) {
      map['rrule'] = Variable<String>(rrule.value);
    }
    if (alertMode.present) {
      map['alert_mode'] = Variable<String>(alertMode.value);
    }
    if (ringtonePath.present) {
      map['ringtone_path'] = Variable<String>(ringtonePath.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(state.value);
    }
    if (challenge.present) {
      map['challenge'] = Variable<String>(challenge.value);
    }
    if (platformHandle.present) {
      map['platform_handle'] = Variable<int>(platformHandle.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmsCompanion(')
          ..write('id: $id, ')
          ..write('linkedTaskId: $linkedTaskId, ')
          ..write('linkedNoteId: $linkedNoteId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('fireAtMs: $fireAtMs, ')
          ..write('rrule: $rrule, ')
          ..write('alertMode: $alertMode, ')
          ..write('ringtonePath: $ringtonePath, ')
          ..write('state: $state, ')
          ..write('challenge: $challenge, ')
          ..write('platformHandle: $platformHandle, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClipboardEntriesTable extends ClipboardEntries
    with TableInfo<$ClipboardEntriesTable, ClipboardEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClipboardEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('text'),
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
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    type,
    content,
    imagePath,
    isPinned,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clipboard_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClipboardEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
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
  ClipboardEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClipboardEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ClipboardEntriesTable createAlias(String alias) {
    return $ClipboardEntriesTable(attachedDatabase, alias);
  }
}

class ClipboardEntry extends DataClass implements Insertable<ClipboardEntry> {
  final String id;
  final String type;
  final String content;
  final String? imagePath;
  final bool isPinned;
  final DateTime createdAt;
  const ClipboardEntry({
    required this.id,
    required this.type,
    required this.content,
    this.imagePath,
    required this.isPinned,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ClipboardEntriesCompanion toCompanion(bool nullToAbsent) {
    return ClipboardEntriesCompanion(
      id: Value(id),
      type: Value(type),
      content: Value(content),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      isPinned: Value(isPinned),
      createdAt: Value(createdAt),
    );
  }

  factory ClipboardEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClipboardEntry(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      content: serializer.fromJson<String>(json['content']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'content': serializer.toJson<String>(content),
      'imagePath': serializer.toJson<String?>(imagePath),
      'isPinned': serializer.toJson<bool>(isPinned),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ClipboardEntry copyWith({
    String? id,
    String? type,
    String? content,
    Value<String?> imagePath = const Value.absent(),
    bool? isPinned,
    DateTime? createdAt,
  }) => ClipboardEntry(
    id: id ?? this.id,
    type: type ?? this.type,
    content: content ?? this.content,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    isPinned: isPinned ?? this.isPinned,
    createdAt: createdAt ?? this.createdAt,
  );
  ClipboardEntry copyWithCompanion(ClipboardEntriesCompanion data) {
    return ClipboardEntry(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      content: data.content.present ? data.content.value : this.content,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClipboardEntry(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('imagePath: $imagePath, ')
          ..write('isPinned: $isPinned, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, content, imagePath, isPinned, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClipboardEntry &&
          other.id == this.id &&
          other.type == this.type &&
          other.content == this.content &&
          other.imagePath == this.imagePath &&
          other.isPinned == this.isPinned &&
          other.createdAt == this.createdAt);
}

class ClipboardEntriesCompanion extends UpdateCompanion<ClipboardEntry> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> content;
  final Value<String?> imagePath;
  final Value<bool> isPinned;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ClipboardEntriesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClipboardEntriesCompanion.insert({
    required String id,
    this.type = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<ClipboardEntry> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? content,
    Expression<String>? imagePath,
    Expression<bool>? isPinned,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
      if (imagePath != null) 'image_path': imagePath,
      if (isPinned != null) 'is_pinned': isPinned,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClipboardEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? content,
    Value<String?>? imagePath,
    Value<bool>? isPinned,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ClipboardEntriesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClipboardEntriesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('imagePath: $imagePath, ')
          ..write('isPinned: $isPinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WidgetPositionsTable extends WidgetPositions
    with TableInfo<$WidgetPositionsTable, WidgetPosition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WidgetPositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedIdMeta = const VerificationMeta(
    'linkedId',
  );
  @override
  late final GeneratedColumn<String> linkedId = GeneratedColumn<String>(
    'linked_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widgetTypeMeta = const VerificationMeta(
    'widgetType',
  );
  @override
  late final GeneratedColumn<String> widgetType = GeneratedColumn<String>(
    'widget_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('note'),
  );
  static const VerificationMeta _posXMeta = const VerificationMeta('posX');
  @override
  late final GeneratedColumn<int> posX = GeneratedColumn<int>(
    'pos_x',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _posYMeta = const VerificationMeta('posY');
  @override
  late final GeneratedColumn<int> posY = GeneratedColumn<int>(
    'pos_y',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(200),
  );
  static const VerificationMeta _monitorIndexMeta = const VerificationMeta(
    'monitorIndex',
  );
  @override
  late final GeneratedColumn<int> monitorIndex = GeneratedColumn<int>(
    'monitor_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _layerModeMeta = const VerificationMeta(
    'layerMode',
  );
  @override
  late final GeneratedColumn<String> layerMode = GeneratedColumn<String>(
    'layer_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('desktop'),
  );
  static const VerificationMeta _isVisibleMeta = const VerificationMeta(
    'isVisible',
  );
  @override
  late final GeneratedColumn<bool> isVisible = GeneratedColumn<bool>(
    'is_visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    linkedId,
    widgetType,
    posX,
    posY,
    width,
    height,
    monitorIndex,
    isLocked,
    layerMode,
    isVisible,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'widget_positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WidgetPosition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('linked_id')) {
      context.handle(
        _linkedIdMeta,
        linkedId.isAcceptableOrUnknown(data['linked_id']!, _linkedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_linkedIdMeta);
    }
    if (data.containsKey('widget_type')) {
      context.handle(
        _widgetTypeMeta,
        widgetType.isAcceptableOrUnknown(data['widget_type']!, _widgetTypeMeta),
      );
    }
    if (data.containsKey('pos_x')) {
      context.handle(
        _posXMeta,
        posX.isAcceptableOrUnknown(data['pos_x']!, _posXMeta),
      );
    }
    if (data.containsKey('pos_y')) {
      context.handle(
        _posYMeta,
        posY.isAcceptableOrUnknown(data['pos_y']!, _posYMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('monitor_index')) {
      context.handle(
        _monitorIndexMeta,
        monitorIndex.isAcceptableOrUnknown(
          data['monitor_index']!,
          _monitorIndexMeta,
        ),
      );
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    if (data.containsKey('layer_mode')) {
      context.handle(
        _layerModeMeta,
        layerMode.isAcceptableOrUnknown(data['layer_mode']!, _layerModeMeta),
      );
    }
    if (data.containsKey('is_visible')) {
      context.handle(
        _isVisibleMeta,
        isVisible.isAcceptableOrUnknown(data['is_visible']!, _isVisibleMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WidgetPosition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WidgetPosition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      linkedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_id'],
      )!,
      widgetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}widget_type'],
      )!,
      posX: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pos_x'],
      )!,
      posY: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pos_y'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      monitorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monitor_index'],
      )!,
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
      layerMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layer_mode'],
      )!,
      isVisible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_visible'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WidgetPositionsTable createAlias(String alias) {
    return $WidgetPositionsTable(attachedDatabase, alias);
  }
}

class WidgetPosition extends DataClass implements Insertable<WidgetPosition> {
  final String id;
  final String linkedId;
  final String widgetType;
  final int posX;
  final int posY;
  final int width;
  final int height;
  final int monitorIndex;
  final bool isLocked;
  final String layerMode;
  final bool isVisible;
  final DateTime updatedAt;
  const WidgetPosition({
    required this.id,
    required this.linkedId,
    required this.widgetType,
    required this.posX,
    required this.posY,
    required this.width,
    required this.height,
    required this.monitorIndex,
    required this.isLocked,
    required this.layerMode,
    required this.isVisible,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['linked_id'] = Variable<String>(linkedId);
    map['widget_type'] = Variable<String>(widgetType);
    map['pos_x'] = Variable<int>(posX);
    map['pos_y'] = Variable<int>(posY);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['monitor_index'] = Variable<int>(monitorIndex);
    map['is_locked'] = Variable<bool>(isLocked);
    map['layer_mode'] = Variable<String>(layerMode);
    map['is_visible'] = Variable<bool>(isVisible);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WidgetPositionsCompanion toCompanion(bool nullToAbsent) {
    return WidgetPositionsCompanion(
      id: Value(id),
      linkedId: Value(linkedId),
      widgetType: Value(widgetType),
      posX: Value(posX),
      posY: Value(posY),
      width: Value(width),
      height: Value(height),
      monitorIndex: Value(monitorIndex),
      isLocked: Value(isLocked),
      layerMode: Value(layerMode),
      isVisible: Value(isVisible),
      updatedAt: Value(updatedAt),
    );
  }

  factory WidgetPosition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WidgetPosition(
      id: serializer.fromJson<String>(json['id']),
      linkedId: serializer.fromJson<String>(json['linkedId']),
      widgetType: serializer.fromJson<String>(json['widgetType']),
      posX: serializer.fromJson<int>(json['posX']),
      posY: serializer.fromJson<int>(json['posY']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      monitorIndex: serializer.fromJson<int>(json['monitorIndex']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
      layerMode: serializer.fromJson<String>(json['layerMode']),
      isVisible: serializer.fromJson<bool>(json['isVisible']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'linkedId': serializer.toJson<String>(linkedId),
      'widgetType': serializer.toJson<String>(widgetType),
      'posX': serializer.toJson<int>(posX),
      'posY': serializer.toJson<int>(posY),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'monitorIndex': serializer.toJson<int>(monitorIndex),
      'isLocked': serializer.toJson<bool>(isLocked),
      'layerMode': serializer.toJson<String>(layerMode),
      'isVisible': serializer.toJson<bool>(isVisible),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WidgetPosition copyWith({
    String? id,
    String? linkedId,
    String? widgetType,
    int? posX,
    int? posY,
    int? width,
    int? height,
    int? monitorIndex,
    bool? isLocked,
    String? layerMode,
    bool? isVisible,
    DateTime? updatedAt,
  }) => WidgetPosition(
    id: id ?? this.id,
    linkedId: linkedId ?? this.linkedId,
    widgetType: widgetType ?? this.widgetType,
    posX: posX ?? this.posX,
    posY: posY ?? this.posY,
    width: width ?? this.width,
    height: height ?? this.height,
    monitorIndex: monitorIndex ?? this.monitorIndex,
    isLocked: isLocked ?? this.isLocked,
    layerMode: layerMode ?? this.layerMode,
    isVisible: isVisible ?? this.isVisible,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WidgetPosition copyWithCompanion(WidgetPositionsCompanion data) {
    return WidgetPosition(
      id: data.id.present ? data.id.value : this.id,
      linkedId: data.linkedId.present ? data.linkedId.value : this.linkedId,
      widgetType: data.widgetType.present
          ? data.widgetType.value
          : this.widgetType,
      posX: data.posX.present ? data.posX.value : this.posX,
      posY: data.posY.present ? data.posY.value : this.posY,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      monitorIndex: data.monitorIndex.present
          ? data.monitorIndex.value
          : this.monitorIndex,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
      layerMode: data.layerMode.present ? data.layerMode.value : this.layerMode,
      isVisible: data.isVisible.present ? data.isVisible.value : this.isVisible,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WidgetPosition(')
          ..write('id: $id, ')
          ..write('linkedId: $linkedId, ')
          ..write('widgetType: $widgetType, ')
          ..write('posX: $posX, ')
          ..write('posY: $posY, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('monitorIndex: $monitorIndex, ')
          ..write('isLocked: $isLocked, ')
          ..write('layerMode: $layerMode, ')
          ..write('isVisible: $isVisible, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    linkedId,
    widgetType,
    posX,
    posY,
    width,
    height,
    monitorIndex,
    isLocked,
    layerMode,
    isVisible,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WidgetPosition &&
          other.id == this.id &&
          other.linkedId == this.linkedId &&
          other.widgetType == this.widgetType &&
          other.posX == this.posX &&
          other.posY == this.posY &&
          other.width == this.width &&
          other.height == this.height &&
          other.monitorIndex == this.monitorIndex &&
          other.isLocked == this.isLocked &&
          other.layerMode == this.layerMode &&
          other.isVisible == this.isVisible &&
          other.updatedAt == this.updatedAt);
}

class WidgetPositionsCompanion extends UpdateCompanion<WidgetPosition> {
  final Value<String> id;
  final Value<String> linkedId;
  final Value<String> widgetType;
  final Value<int> posX;
  final Value<int> posY;
  final Value<int> width;
  final Value<int> height;
  final Value<int> monitorIndex;
  final Value<bool> isLocked;
  final Value<String> layerMode;
  final Value<bool> isVisible;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WidgetPositionsCompanion({
    this.id = const Value.absent(),
    this.linkedId = const Value.absent(),
    this.widgetType = const Value.absent(),
    this.posX = const Value.absent(),
    this.posY = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.monitorIndex = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.layerMode = const Value.absent(),
    this.isVisible = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WidgetPositionsCompanion.insert({
    required String id,
    required String linkedId,
    this.widgetType = const Value.absent(),
    this.posX = const Value.absent(),
    this.posY = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.monitorIndex = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.layerMode = const Value.absent(),
    this.isVisible = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       linkedId = Value(linkedId);
  static Insertable<WidgetPosition> custom({
    Expression<String>? id,
    Expression<String>? linkedId,
    Expression<String>? widgetType,
    Expression<int>? posX,
    Expression<int>? posY,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? monitorIndex,
    Expression<bool>? isLocked,
    Expression<String>? layerMode,
    Expression<bool>? isVisible,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (linkedId != null) 'linked_id': linkedId,
      if (widgetType != null) 'widget_type': widgetType,
      if (posX != null) 'pos_x': posX,
      if (posY != null) 'pos_y': posY,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (monitorIndex != null) 'monitor_index': monitorIndex,
      if (isLocked != null) 'is_locked': isLocked,
      if (layerMode != null) 'layer_mode': layerMode,
      if (isVisible != null) 'is_visible': isVisible,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WidgetPositionsCompanion copyWith({
    Value<String>? id,
    Value<String>? linkedId,
    Value<String>? widgetType,
    Value<int>? posX,
    Value<int>? posY,
    Value<int>? width,
    Value<int>? height,
    Value<int>? monitorIndex,
    Value<bool>? isLocked,
    Value<String>? layerMode,
    Value<bool>? isVisible,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WidgetPositionsCompanion(
      id: id ?? this.id,
      linkedId: linkedId ?? this.linkedId,
      widgetType: widgetType ?? this.widgetType,
      posX: posX ?? this.posX,
      posY: posY ?? this.posY,
      width: width ?? this.width,
      height: height ?? this.height,
      monitorIndex: monitorIndex ?? this.monitorIndex,
      isLocked: isLocked ?? this.isLocked,
      layerMode: layerMode ?? this.layerMode,
      isVisible: isVisible ?? this.isVisible,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (linkedId.present) {
      map['linked_id'] = Variable<String>(linkedId.value);
    }
    if (widgetType.present) {
      map['widget_type'] = Variable<String>(widgetType.value);
    }
    if (posX.present) {
      map['pos_x'] = Variable<int>(posX.value);
    }
    if (posY.present) {
      map['pos_y'] = Variable<int>(posY.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (monitorIndex.present) {
      map['monitor_index'] = Variable<int>(monitorIndex.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (layerMode.present) {
      map['layer_mode'] = Variable<String>(layerMode.value);
    }
    if (isVisible.present) {
      map['is_visible'] = Variable<bool>(isVisible.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WidgetPositionsCompanion(')
          ..write('id: $id, ')
          ..write('linkedId: $linkedId, ')
          ..write('widgetType: $widgetType, ')
          ..write('posX: $posX, ')
          ..write('posY: $posY, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('monitorIndex: $monitorIndex, ')
          ..write('isLocked: $isLocked, ')
          ..write('layerMode: $layerMode, ')
          ..write('isVisible: $isVisible, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PromptTemplatesTable extends PromptTemplates
    with TableInfo<$PromptTemplatesTable, PromptTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromptTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('General'),
  );
  static const VerificationMeta _templateBodyMeta = const VerificationMeta(
    'templateBody',
  );
  @override
  late final GeneratedColumn<String> templateBody = GeneratedColumn<String>(
    'template_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    category,
    templateBody,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prompt_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<PromptTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('template_body')) {
      context.handle(
        _templateBodyMeta,
        templateBody.isAcceptableOrUnknown(
          data['template_body']!,
          _templateBodyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateBodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PromptTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PromptTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      templateBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PromptTemplatesTable createAlias(String alias) {
    return $PromptTemplatesTable(attachedDatabase, alias);
  }
}

class PromptTemplate extends DataClass implements Insertable<PromptTemplate> {
  final String id;
  final String title;
  final String category;
  final String templateBody;
  final DateTime updatedAt;
  const PromptTemplate({
    required this.id,
    required this.title,
    required this.category,
    required this.templateBody,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['template_body'] = Variable<String>(templateBody);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PromptTemplatesCompanion toCompanion(bool nullToAbsent) {
    return PromptTemplatesCompanion(
      id: Value(id),
      title: Value(title),
      category: Value(category),
      templateBody: Value(templateBody),
      updatedAt: Value(updatedAt),
    );
  }

  factory PromptTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PromptTemplate(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      templateBody: serializer.fromJson<String>(json['templateBody']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'templateBody': serializer.toJson<String>(templateBody),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PromptTemplate copyWith({
    String? id,
    String? title,
    String? category,
    String? templateBody,
    DateTime? updatedAt,
  }) => PromptTemplate(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category ?? this.category,
    templateBody: templateBody ?? this.templateBody,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PromptTemplate copyWithCompanion(PromptTemplatesCompanion data) {
    return PromptTemplate(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      templateBody: data.templateBody.present
          ? data.templateBody.value
          : this.templateBody,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PromptTemplate(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('templateBody: $templateBody, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, category, templateBody, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PromptTemplate &&
          other.id == this.id &&
          other.title == this.title &&
          other.category == this.category &&
          other.templateBody == this.templateBody &&
          other.updatedAt == this.updatedAt);
}

class PromptTemplatesCompanion extends UpdateCompanion<PromptTemplate> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> category;
  final Value<String> templateBody;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PromptTemplatesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.templateBody = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PromptTemplatesCompanion.insert({
    required String id,
    required String title,
    this.category = const Value.absent(),
    required String templateBody,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       templateBody = Value(templateBody);
  static Insertable<PromptTemplate> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? templateBody,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (templateBody != null) 'template_body': templateBody,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PromptTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? category,
    Value<String>? templateBody,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PromptTemplatesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      templateBody: templateBody ?? this.templateBody,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (templateBody.present) {
      map['template_body'] = Variable<String>(templateBody.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromptTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('templateBody: $templateBody, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TextSnippetsTable extends TextSnippets
    with TableInfo<$TextSnippetsTable, TextSnippet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TextSnippetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expansionMeta = const VerificationMeta(
    'expansion',
  );
  @override
  late final GeneratedColumn<String> expansion = GeneratedColumn<String>(
    'expansion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [id, trigger, expansion, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'text_snippets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TextSnippet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('expansion')) {
      context.handle(
        _expansionMeta,
        expansion.isAcceptableOrUnknown(data['expansion']!, _expansionMeta),
      );
    } else if (isInserting) {
      context.missing(_expansionMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TextSnippet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TextSnippet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      expansion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expansion'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TextSnippetsTable createAlias(String alias) {
    return $TextSnippetsTable(attachedDatabase, alias);
  }
}

class TextSnippet extends DataClass implements Insertable<TextSnippet> {
  final String id;
  final String trigger;
  final String expansion;
  final DateTime updatedAt;
  const TextSnippet({
    required this.id,
    required this.trigger,
    required this.expansion,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trigger'] = Variable<String>(trigger);
    map['expansion'] = Variable<String>(expansion);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TextSnippetsCompanion toCompanion(bool nullToAbsent) {
    return TextSnippetsCompanion(
      id: Value(id),
      trigger: Value(trigger),
      expansion: Value(expansion),
      updatedAt: Value(updatedAt),
    );
  }

  factory TextSnippet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TextSnippet(
      id: serializer.fromJson<String>(json['id']),
      trigger: serializer.fromJson<String>(json['trigger']),
      expansion: serializer.fromJson<String>(json['expansion']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trigger': serializer.toJson<String>(trigger),
      'expansion': serializer.toJson<String>(expansion),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TextSnippet copyWith({
    String? id,
    String? trigger,
    String? expansion,
    DateTime? updatedAt,
  }) => TextSnippet(
    id: id ?? this.id,
    trigger: trigger ?? this.trigger,
    expansion: expansion ?? this.expansion,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TextSnippet copyWithCompanion(TextSnippetsCompanion data) {
    return TextSnippet(
      id: data.id.present ? data.id.value : this.id,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      expansion: data.expansion.present ? data.expansion.value : this.expansion,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TextSnippet(')
          ..write('id: $id, ')
          ..write('trigger: $trigger, ')
          ..write('expansion: $expansion, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, trigger, expansion, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TextSnippet &&
          other.id == this.id &&
          other.trigger == this.trigger &&
          other.expansion == this.expansion &&
          other.updatedAt == this.updatedAt);
}

class TextSnippetsCompanion extends UpdateCompanion<TextSnippet> {
  final Value<String> id;
  final Value<String> trigger;
  final Value<String> expansion;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TextSnippetsCompanion({
    this.id = const Value.absent(),
    this.trigger = const Value.absent(),
    this.expansion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TextSnippetsCompanion.insert({
    required String id,
    required String trigger,
    required String expansion,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trigger = Value(trigger),
       expansion = Value(expansion);
  static Insertable<TextSnippet> custom({
    Expression<String>? id,
    Expression<String>? trigger,
    Expression<String>? expansion,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trigger != null) 'trigger': trigger,
      if (expansion != null) 'expansion': expansion,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TextSnippetsCompanion copyWith({
    Value<String>? id,
    Value<String>? trigger,
    Value<String>? expansion,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TextSnippetsCompanion(
      id: id ?? this.id,
      trigger: trigger ?? this.trigger,
      expansion: expansion ?? this.expansion,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (expansion.present) {
      map['expansion'] = Variable<String>(expansion.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TextSnippetsCompanion(')
          ..write('id: $id, ')
          ..write('trigger: $trigger, ')
          ..write('expansion: $expansion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaultSecretsTable extends VaultSecrets
    with TableInfo<$VaultSecretsTable, VaultSecret> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultSecretsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _envNameMeta = const VerificationMeta(
    'envName',
  );
  @override
  late final GeneratedColumn<String> envName = GeneratedColumn<String>(
    'env_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyNameMeta = const VerificationMeta(
    'keyName',
  );
  @override
  late final GeneratedColumn<String> keyName = GeneratedColumn<String>(
    'key_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherValueMeta = const VerificationMeta(
    'cipherValue',
  );
  @override
  late final GeneratedColumn<String> cipherValue = GeneratedColumn<String>(
    'cipher_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    envName,
    keyName,
    cipherValue,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_secrets';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultSecret> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('env_name')) {
      context.handle(
        _envNameMeta,
        envName.isAcceptableOrUnknown(data['env_name']!, _envNameMeta),
      );
    } else if (isInserting) {
      context.missing(_envNameMeta);
    }
    if (data.containsKey('key_name')) {
      context.handle(
        _keyNameMeta,
        keyName.isAcceptableOrUnknown(data['key_name']!, _keyNameMeta),
      );
    } else if (isInserting) {
      context.missing(_keyNameMeta);
    }
    if (data.containsKey('cipher_value')) {
      context.handle(
        _cipherValueMeta,
        cipherValue.isAcceptableOrUnknown(
          data['cipher_value']!,
          _cipherValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cipherValueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VaultSecret map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultSecret(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      envName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}env_name'],
      )!,
      keyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_name'],
      )!,
      cipherValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cipher_value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VaultSecretsTable createAlias(String alias) {
    return $VaultSecretsTable(attachedDatabase, alias);
  }
}

class VaultSecret extends DataClass implements Insertable<VaultSecret> {
  final String id;
  final String envName;
  final String keyName;
  final String cipherValue;
  final DateTime updatedAt;
  const VaultSecret({
    required this.id,
    required this.envName,
    required this.keyName,
    required this.cipherValue,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['env_name'] = Variable<String>(envName);
    map['key_name'] = Variable<String>(keyName);
    map['cipher_value'] = Variable<String>(cipherValue);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VaultSecretsCompanion toCompanion(bool nullToAbsent) {
    return VaultSecretsCompanion(
      id: Value(id),
      envName: Value(envName),
      keyName: Value(keyName),
      cipherValue: Value(cipherValue),
      updatedAt: Value(updatedAt),
    );
  }

  factory VaultSecret.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultSecret(
      id: serializer.fromJson<String>(json['id']),
      envName: serializer.fromJson<String>(json['envName']),
      keyName: serializer.fromJson<String>(json['keyName']),
      cipherValue: serializer.fromJson<String>(json['cipherValue']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'envName': serializer.toJson<String>(envName),
      'keyName': serializer.toJson<String>(keyName),
      'cipherValue': serializer.toJson<String>(cipherValue),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VaultSecret copyWith({
    String? id,
    String? envName,
    String? keyName,
    String? cipherValue,
    DateTime? updatedAt,
  }) => VaultSecret(
    id: id ?? this.id,
    envName: envName ?? this.envName,
    keyName: keyName ?? this.keyName,
    cipherValue: cipherValue ?? this.cipherValue,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VaultSecret copyWithCompanion(VaultSecretsCompanion data) {
    return VaultSecret(
      id: data.id.present ? data.id.value : this.id,
      envName: data.envName.present ? data.envName.value : this.envName,
      keyName: data.keyName.present ? data.keyName.value : this.keyName,
      cipherValue: data.cipherValue.present
          ? data.cipherValue.value
          : this.cipherValue,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultSecret(')
          ..write('id: $id, ')
          ..write('envName: $envName, ')
          ..write('keyName: $keyName, ')
          ..write('cipherValue: $cipherValue, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, envName, keyName, cipherValue, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultSecret &&
          other.id == this.id &&
          other.envName == this.envName &&
          other.keyName == this.keyName &&
          other.cipherValue == this.cipherValue &&
          other.updatedAt == this.updatedAt);
}

class VaultSecretsCompanion extends UpdateCompanion<VaultSecret> {
  final Value<String> id;
  final Value<String> envName;
  final Value<String> keyName;
  final Value<String> cipherValue;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const VaultSecretsCompanion({
    this.id = const Value.absent(),
    this.envName = const Value.absent(),
    this.keyName = const Value.absent(),
    this.cipherValue = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaultSecretsCompanion.insert({
    required String id,
    required String envName,
    required String keyName,
    required String cipherValue,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       envName = Value(envName),
       keyName = Value(keyName),
       cipherValue = Value(cipherValue);
  static Insertable<VaultSecret> custom({
    Expression<String>? id,
    Expression<String>? envName,
    Expression<String>? keyName,
    Expression<String>? cipherValue,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (envName != null) 'env_name': envName,
      if (keyName != null) 'key_name': keyName,
      if (cipherValue != null) 'cipher_value': cipherValue,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaultSecretsCompanion copyWith({
    Value<String>? id,
    Value<String>? envName,
    Value<String>? keyName,
    Value<String>? cipherValue,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return VaultSecretsCompanion(
      id: id ?? this.id,
      envName: envName ?? this.envName,
      keyName: keyName ?? this.keyName,
      cipherValue: cipherValue ?? this.cipherValue,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (envName.present) {
      map['env_name'] = Variable<String>(envName.value);
    }
    if (keyName.present) {
      map['key_name'] = Variable<String>(keyName.value);
    }
    if (cipherValue.present) {
      map['cipher_value'] = Variable<String>(cipherValue.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultSecretsCompanion(')
          ..write('id: $id, ')
          ..write('envName: $envName, ')
          ..write('keyName: $keyName, ')
          ..write('cipherValue: $cipherValue, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    op,
    payloadJson,
    createdAtMs,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String id;
  final String entityType;
  final String entityId;
  final String op;
  final String payloadJson;
  final int createdAtMs;
  final bool synced;
  const SyncOutboxData({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.op,
    required this.payloadJson,
    required this.createdAtMs,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      op: Value(op),
      payloadJson: Value(payloadJson),
      createdAtMs: Value(createdAtMs),
      synced: Value(synced),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  SyncOutboxData copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? op,
    String? payloadJson,
    int? createdAtMs,
    bool? synced,
  }) => SyncOutboxData(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    synced: synced ?? this.synced,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    op,
    payloadJson,
    createdAtMs,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.payloadJson == this.payloadJson &&
          other.createdAtMs == this.createdAtMs &&
          other.synced == this.synced);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> payloadJson;
  final Value<int> createdAtMs;
  final Value<bool> synced;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String op,
    this.payloadJson = const Value.absent(),
    required int createdAtMs,
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       op = Value(op),
       createdAtMs = Value(createdAtMs);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? payloadJson,
    Expression<int>? createdAtMs,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? payloadJson,
    Value<int>? createdAtMs,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MxcroDatabase extends GeneratedDatabase {
  _$MxcroDatabase(QueryExecutor e) : super(e);
  $MxcroDatabaseManager get managers => $MxcroDatabaseManager(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $AlarmsTable alarms = $AlarmsTable(this);
  late final $ClipboardEntriesTable clipboardEntries = $ClipboardEntriesTable(
    this,
  );
  late final $WidgetPositionsTable widgetPositions = $WidgetPositionsTable(
    this,
  );
  late final $PromptTemplatesTable promptTemplates = $PromptTemplatesTable(
    this,
  );
  late final $TextSnippetsTable textSnippets = $TextSnippetsTable(this);
  late final $VaultSecretsTable vaultSecrets = $VaultSecretsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final NotesDao notesDao = NotesDao(this as MxcroDatabase);
  late final TasksDao tasksDao = TasksDao(this as MxcroDatabase);
  late final AlarmsDao alarmsDao = AlarmsDao(this as MxcroDatabase);
  late final WidgetPositionsDao widgetPositionsDao = WidgetPositionsDao(
    this as MxcroDatabase,
  );
  late final ClipboardDao clipboardDao = ClipboardDao(this as MxcroDatabase);
  late final VibeCoderDao vibeCoderDao = VibeCoderDao(this as MxcroDatabase);
  late final SyncOutboxDao syncOutboxDao = SyncOutboxDao(this as MxcroDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notes,
    tasks,
    alarms,
    clipboardEntries,
    widgetPositions,
    promptTemplates,
    textSnippets,
    vaultSecrets,
    syncOutbox,
  ];
}

typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      required String id,
      Value<String> title,
      Value<String> blocksJson,
      Value<String> rawText,
      Value<String> tagsJson,
      Value<String?> accentColor,
      Value<bool> isPinned,
      Value<bool> isArchived,
      Value<bool> isTrashed,
      Value<DateTime?> trashedAt,
      Value<int?> selfDestructAt,
      Value<String> folderPath,
      Value<String> wikiLinksJson,
      Value<String> versionHistoryJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> blocksJson,
      Value<String> rawText,
      Value<String> tagsJson,
      Value<String?> accentColor,
      Value<bool> isPinned,
      Value<bool> isArchived,
      Value<bool> isTrashed,
      Value<DateTime?> trashedAt,
      Value<int?> selfDestructAt,
      Value<String> folderPath,
      Value<String> wikiLinksJson,
      Value<String> versionHistoryJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NotesTableFilterComposer
    extends Composer<_$MxcroDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentColor => $composableBuilder(
    column: $table.accentColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTrashed => $composableBuilder(
    column: $table.isTrashed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get trashedAt => $composableBuilder(
    column: $table.trashedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selfDestructAt => $composableBuilder(
    column: $table.selfDestructAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wikiLinksJson => $composableBuilder(
    column: $table.wikiLinksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionHistoryJson => $composableBuilder(
    column: $table.versionHistoryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$MxcroDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentColor => $composableBuilder(
    column: $table.accentColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTrashed => $composableBuilder(
    column: $table.isTrashed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get trashedAt => $composableBuilder(
    column: $table.trashedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selfDestructAt => $composableBuilder(
    column: $table.selfDestructAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wikiLinksJson => $composableBuilder(
    column: $table.wikiLinksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionHistoryJson => $composableBuilder(
    column: $table.versionHistoryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get accentColor => $composableBuilder(
    column: $table.accentColor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTrashed =>
      $composableBuilder(column: $table.isTrashed, builder: (column) => column);

  GeneratedColumn<DateTime> get trashedAt =>
      $composableBuilder(column: $table.trashedAt, builder: (column) => column);

  GeneratedColumn<int> get selfDestructAt => $composableBuilder(
    column: $table.selfDestructAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wikiLinksJson => $composableBuilder(
    column: $table.wikiLinksJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionHistoryJson => $composableBuilder(
    column: $table.versionHistoryJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, BaseReferences<_$MxcroDatabase, $NotesTable, Note>),
          Note,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$MxcroDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> blocksJson = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> accentColor = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isTrashed = const Value.absent(),
                Value<DateTime?> trashedAt = const Value.absent(),
                Value<int?> selfDestructAt = const Value.absent(),
                Value<String> folderPath = const Value.absent(),
                Value<String> wikiLinksJson = const Value.absent(),
                Value<String> versionHistoryJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                title: title,
                blocksJson: blocksJson,
                rawText: rawText,
                tagsJson: tagsJson,
                accentColor: accentColor,
                isPinned: isPinned,
                isArchived: isArchived,
                isTrashed: isTrashed,
                trashedAt: trashedAt,
                selfDestructAt: selfDestructAt,
                folderPath: folderPath,
                wikiLinksJson: wikiLinksJson,
                versionHistoryJson: versionHistoryJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> title = const Value.absent(),
                Value<String> blocksJson = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> accentColor = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isTrashed = const Value.absent(),
                Value<DateTime?> trashedAt = const Value.absent(),
                Value<int?> selfDestructAt = const Value.absent(),
                Value<String> folderPath = const Value.absent(),
                Value<String> wikiLinksJson = const Value.absent(),
                Value<String> versionHistoryJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                title: title,
                blocksJson: blocksJson,
                rawText: rawText,
                tagsJson: tagsJson,
                accentColor: accentColor,
                isPinned: isPinned,
                isArchived: isArchived,
                isTrashed: isTrashed,
                trashedAt: trashedAt,
                selfDestructAt: selfDestructAt,
                folderPath: folderPath,
                wikiLinksJson: wikiLinksJson,
                versionHistoryJson: versionHistoryJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, BaseReferences<_$MxcroDatabase, $NotesTable, Note>),
      Note,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder =
    TasksCompanion Function({
      required String id,
      Value<String?> parentId,
      required String title,
      Value<String> notes,
      Value<String> tagsJson,
      Value<int> priority,
      Value<bool> isCompleted,
      Value<DateTime?> completedAt,
      Value<String?> dueDate,
      Value<String?> rrule,
      Value<int> sortOrder,
      Value<String> folderPath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$TasksTableUpdateCompanionBuilder =
    TasksCompanion Function({
      Value<String> id,
      Value<String?> parentId,
      Value<String> title,
      Value<String> notes,
      Value<String> tagsJson,
      Value<int> priority,
      Value<bool> isCompleted,
      Value<DateTime?> completedAt,
      Value<String?> dueDate,
      Value<String?> rrule,
      Value<int> sortOrder,
      Value<String> folderPath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$TasksTableFilterComposer
    extends Composer<_$MxcroDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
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

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$MxcroDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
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

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get rrule =>
      $composableBuilder(column: $table.rrule, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, BaseReferences<_$MxcroDatabase, $TasksTable, Task>),
          Task,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$MxcroDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> folderPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                parentId: parentId,
                title: title,
                notes: notes,
                tagsJson: tagsJson,
                priority: priority,
                isCompleted: isCompleted,
                completedAt: completedAt,
                dueDate: dueDate,
                rrule: rrule,
                sortOrder: sortOrder,
                folderPath: folderPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> parentId = const Value.absent(),
                required String title,
                Value<String> notes = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> folderPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                parentId: parentId,
                title: title,
                notes: notes,
                tagsJson: tagsJson,
                priority: priority,
                isCompleted: isCompleted,
                completedAt: completedAt,
                dueDate: dueDate,
                rrule: rrule,
                sortOrder: sortOrder,
                folderPath: folderPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, BaseReferences<_$MxcroDatabase, $TasksTable, Task>),
      Task,
      PrefetchHooks Function()
    >;
typedef $$AlarmsTableCreateCompanionBuilder =
    AlarmsCompanion Function({
      required String id,
      Value<String?> linkedTaskId,
      Value<String?> linkedNoteId,
      required String title,
      Value<String> body,
      required int fireAtMs,
      Value<String?> rrule,
      Value<String> alertMode,
      Value<String> ringtonePath,
      Value<int> state,
      Value<String> challenge,
      Value<int?> platformHandle,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$AlarmsTableUpdateCompanionBuilder =
    AlarmsCompanion Function({
      Value<String> id,
      Value<String?> linkedTaskId,
      Value<String?> linkedNoteId,
      Value<String> title,
      Value<String> body,
      Value<int> fireAtMs,
      Value<String?> rrule,
      Value<String> alertMode,
      Value<String> ringtonePath,
      Value<int> state,
      Value<String> challenge,
      Value<int?> platformHandle,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AlarmsTableFilterComposer
    extends Composer<_$MxcroDatabase, $AlarmsTable> {
  $$AlarmsTableFilterComposer({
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

  ColumnFilters<String> get linkedTaskId => $composableBuilder(
    column: $table.linkedTaskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedNoteId => $composableBuilder(
    column: $table.linkedNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fireAtMs => $composableBuilder(
    column: $table.fireAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertMode => $composableBuilder(
    column: $table.alertMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ringtonePath => $composableBuilder(
    column: $table.ringtonePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get challenge => $composableBuilder(
    column: $table.challenge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get platformHandle => $composableBuilder(
    column: $table.platformHandle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlarmsTableOrderingComposer
    extends Composer<_$MxcroDatabase, $AlarmsTable> {
  $$AlarmsTableOrderingComposer({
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

  ColumnOrderings<String> get linkedTaskId => $composableBuilder(
    column: $table.linkedTaskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedNoteId => $composableBuilder(
    column: $table.linkedNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fireAtMs => $composableBuilder(
    column: $table.fireAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertMode => $composableBuilder(
    column: $table.alertMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ringtonePath => $composableBuilder(
    column: $table.ringtonePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get challenge => $composableBuilder(
    column: $table.challenge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get platformHandle => $composableBuilder(
    column: $table.platformHandle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlarmsTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $AlarmsTable> {
  $$AlarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get linkedTaskId => $composableBuilder(
    column: $table.linkedTaskId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedNoteId => $composableBuilder(
    column: $table.linkedNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get fireAtMs =>
      $composableBuilder(column: $table.fireAtMs, builder: (column) => column);

  GeneratedColumn<String> get rrule =>
      $composableBuilder(column: $table.rrule, builder: (column) => column);

  GeneratedColumn<String> get alertMode =>
      $composableBuilder(column: $table.alertMode, builder: (column) => column);

  GeneratedColumn<String> get ringtonePath => $composableBuilder(
    column: $table.ringtonePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get challenge =>
      $composableBuilder(column: $table.challenge, builder: (column) => column);

  GeneratedColumn<int> get platformHandle => $composableBuilder(
    column: $table.platformHandle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AlarmsTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $AlarmsTable,
          Alarm,
          $$AlarmsTableFilterComposer,
          $$AlarmsTableOrderingComposer,
          $$AlarmsTableAnnotationComposer,
          $$AlarmsTableCreateCompanionBuilder,
          $$AlarmsTableUpdateCompanionBuilder,
          (Alarm, BaseReferences<_$MxcroDatabase, $AlarmsTable, Alarm>),
          Alarm,
          PrefetchHooks Function()
        > {
  $$AlarmsTableTableManager(_$MxcroDatabase db, $AlarmsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> linkedTaskId = const Value.absent(),
                Value<String?> linkedNoteId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> fireAtMs = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String> alertMode = const Value.absent(),
                Value<String> ringtonePath = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<String> challenge = const Value.absent(),
                Value<int?> platformHandle = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlarmsCompanion(
                id: id,
                linkedTaskId: linkedTaskId,
                linkedNoteId: linkedNoteId,
                title: title,
                body: body,
                fireAtMs: fireAtMs,
                rrule: rrule,
                alertMode: alertMode,
                ringtonePath: ringtonePath,
                state: state,
                challenge: challenge,
                platformHandle: platformHandle,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> linkedTaskId = const Value.absent(),
                Value<String?> linkedNoteId = const Value.absent(),
                required String title,
                Value<String> body = const Value.absent(),
                required int fireAtMs,
                Value<String?> rrule = const Value.absent(),
                Value<String> alertMode = const Value.absent(),
                Value<String> ringtonePath = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<String> challenge = const Value.absent(),
                Value<int?> platformHandle = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlarmsCompanion.insert(
                id: id,
                linkedTaskId: linkedTaskId,
                linkedNoteId: linkedNoteId,
                title: title,
                body: body,
                fireAtMs: fireAtMs,
                rrule: rrule,
                alertMode: alertMode,
                ringtonePath: ringtonePath,
                state: state,
                challenge: challenge,
                platformHandle: platformHandle,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $AlarmsTable,
      Alarm,
      $$AlarmsTableFilterComposer,
      $$AlarmsTableOrderingComposer,
      $$AlarmsTableAnnotationComposer,
      $$AlarmsTableCreateCompanionBuilder,
      $$AlarmsTableUpdateCompanionBuilder,
      (Alarm, BaseReferences<_$MxcroDatabase, $AlarmsTable, Alarm>),
      Alarm,
      PrefetchHooks Function()
    >;
typedef $$ClipboardEntriesTableCreateCompanionBuilder =
    ClipboardEntriesCompanion Function({
      required String id,
      Value<String> type,
      Value<String> content,
      Value<String?> imagePath,
      Value<bool> isPinned,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ClipboardEntriesTableUpdateCompanionBuilder =
    ClipboardEntriesCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> content,
      Value<String?> imagePath,
      Value<bool> isPinned,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ClipboardEntriesTableFilterComposer
    extends Composer<_$MxcroDatabase, $ClipboardEntriesTable> {
  $$ClipboardEntriesTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClipboardEntriesTableOrderingComposer
    extends Composer<_$MxcroDatabase, $ClipboardEntriesTable> {
  $$ClipboardEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClipboardEntriesTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $ClipboardEntriesTable> {
  $$ClipboardEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ClipboardEntriesTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $ClipboardEntriesTable,
          ClipboardEntry,
          $$ClipboardEntriesTableFilterComposer,
          $$ClipboardEntriesTableOrderingComposer,
          $$ClipboardEntriesTableAnnotationComposer,
          $$ClipboardEntriesTableCreateCompanionBuilder,
          $$ClipboardEntriesTableUpdateCompanionBuilder,
          (
            ClipboardEntry,
            BaseReferences<
              _$MxcroDatabase,
              $ClipboardEntriesTable,
              ClipboardEntry
            >,
          ),
          ClipboardEntry,
          PrefetchHooks Function()
        > {
  $$ClipboardEntriesTableTableManager(
    _$MxcroDatabase db,
    $ClipboardEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClipboardEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClipboardEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClipboardEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClipboardEntriesCompanion(
                id: id,
                type: type,
                content: content,
                imagePath: imagePath,
                isPinned: isPinned,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> type = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClipboardEntriesCompanion.insert(
                id: id,
                type: type,
                content: content,
                imagePath: imagePath,
                isPinned: isPinned,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClipboardEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $ClipboardEntriesTable,
      ClipboardEntry,
      $$ClipboardEntriesTableFilterComposer,
      $$ClipboardEntriesTableOrderingComposer,
      $$ClipboardEntriesTableAnnotationComposer,
      $$ClipboardEntriesTableCreateCompanionBuilder,
      $$ClipboardEntriesTableUpdateCompanionBuilder,
      (
        ClipboardEntry,
        BaseReferences<_$MxcroDatabase, $ClipboardEntriesTable, ClipboardEntry>,
      ),
      ClipboardEntry,
      PrefetchHooks Function()
    >;
typedef $$WidgetPositionsTableCreateCompanionBuilder =
    WidgetPositionsCompanion Function({
      required String id,
      required String linkedId,
      Value<String> widgetType,
      Value<int> posX,
      Value<int> posY,
      Value<int> width,
      Value<int> height,
      Value<int> monitorIndex,
      Value<bool> isLocked,
      Value<String> layerMode,
      Value<bool> isVisible,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$WidgetPositionsTableUpdateCompanionBuilder =
    WidgetPositionsCompanion Function({
      Value<String> id,
      Value<String> linkedId,
      Value<String> widgetType,
      Value<int> posX,
      Value<int> posY,
      Value<int> width,
      Value<int> height,
      Value<int> monitorIndex,
      Value<bool> isLocked,
      Value<String> layerMode,
      Value<bool> isVisible,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WidgetPositionsTableFilterComposer
    extends Composer<_$MxcroDatabase, $WidgetPositionsTable> {
  $$WidgetPositionsTableFilterComposer({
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

  ColumnFilters<String> get linkedId => $composableBuilder(
    column: $table.linkedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get widgetType => $composableBuilder(
    column: $table.widgetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posX => $composableBuilder(
    column: $table.posX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posY => $composableBuilder(
    column: $table.posY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monitorIndex => $composableBuilder(
    column: $table.monitorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layerMode => $composableBuilder(
    column: $table.layerMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WidgetPositionsTableOrderingComposer
    extends Composer<_$MxcroDatabase, $WidgetPositionsTable> {
  $$WidgetPositionsTableOrderingComposer({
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

  ColumnOrderings<String> get linkedId => $composableBuilder(
    column: $table.linkedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get widgetType => $composableBuilder(
    column: $table.widgetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posX => $composableBuilder(
    column: $table.posX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posY => $composableBuilder(
    column: $table.posY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monitorIndex => $composableBuilder(
    column: $table.monitorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layerMode => $composableBuilder(
    column: $table.layerMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WidgetPositionsTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $WidgetPositionsTable> {
  $$WidgetPositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get linkedId =>
      $composableBuilder(column: $table.linkedId, builder: (column) => column);

  GeneratedColumn<String> get widgetType => $composableBuilder(
    column: $table.widgetType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get posX =>
      $composableBuilder(column: $table.posX, builder: (column) => column);

  GeneratedColumn<int> get posY =>
      $composableBuilder(column: $table.posY, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get monitorIndex => $composableBuilder(
    column: $table.monitorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  GeneratedColumn<String> get layerMode =>
      $composableBuilder(column: $table.layerMode, builder: (column) => column);

  GeneratedColumn<bool> get isVisible =>
      $composableBuilder(column: $table.isVisible, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WidgetPositionsTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $WidgetPositionsTable,
          WidgetPosition,
          $$WidgetPositionsTableFilterComposer,
          $$WidgetPositionsTableOrderingComposer,
          $$WidgetPositionsTableAnnotationComposer,
          $$WidgetPositionsTableCreateCompanionBuilder,
          $$WidgetPositionsTableUpdateCompanionBuilder,
          (
            WidgetPosition,
            BaseReferences<
              _$MxcroDatabase,
              $WidgetPositionsTable,
              WidgetPosition
            >,
          ),
          WidgetPosition,
          PrefetchHooks Function()
        > {
  $$WidgetPositionsTableTableManager(
    _$MxcroDatabase db,
    $WidgetPositionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WidgetPositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WidgetPositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WidgetPositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> linkedId = const Value.absent(),
                Value<String> widgetType = const Value.absent(),
                Value<int> posX = const Value.absent(),
                Value<int> posY = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> monitorIndex = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<String> layerMode = const Value.absent(),
                Value<bool> isVisible = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WidgetPositionsCompanion(
                id: id,
                linkedId: linkedId,
                widgetType: widgetType,
                posX: posX,
                posY: posY,
                width: width,
                height: height,
                monitorIndex: monitorIndex,
                isLocked: isLocked,
                layerMode: layerMode,
                isVisible: isVisible,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String linkedId,
                Value<String> widgetType = const Value.absent(),
                Value<int> posX = const Value.absent(),
                Value<int> posY = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> monitorIndex = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<String> layerMode = const Value.absent(),
                Value<bool> isVisible = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WidgetPositionsCompanion.insert(
                id: id,
                linkedId: linkedId,
                widgetType: widgetType,
                posX: posX,
                posY: posY,
                width: width,
                height: height,
                monitorIndex: monitorIndex,
                isLocked: isLocked,
                layerMode: layerMode,
                isVisible: isVisible,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WidgetPositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $WidgetPositionsTable,
      WidgetPosition,
      $$WidgetPositionsTableFilterComposer,
      $$WidgetPositionsTableOrderingComposer,
      $$WidgetPositionsTableAnnotationComposer,
      $$WidgetPositionsTableCreateCompanionBuilder,
      $$WidgetPositionsTableUpdateCompanionBuilder,
      (
        WidgetPosition,
        BaseReferences<_$MxcroDatabase, $WidgetPositionsTable, WidgetPosition>,
      ),
      WidgetPosition,
      PrefetchHooks Function()
    >;
typedef $$PromptTemplatesTableCreateCompanionBuilder =
    PromptTemplatesCompanion Function({
      required String id,
      required String title,
      Value<String> category,
      required String templateBody,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$PromptTemplatesTableUpdateCompanionBuilder =
    PromptTemplatesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> category,
      Value<String> templateBody,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PromptTemplatesTableFilterComposer
    extends Composer<_$MxcroDatabase, $PromptTemplatesTable> {
  $$PromptTemplatesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateBody => $composableBuilder(
    column: $table.templateBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromptTemplatesTableOrderingComposer
    extends Composer<_$MxcroDatabase, $PromptTemplatesTable> {
  $$PromptTemplatesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateBody => $composableBuilder(
    column: $table.templateBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromptTemplatesTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $PromptTemplatesTable> {
  $$PromptTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get templateBody => $composableBuilder(
    column: $table.templateBody,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PromptTemplatesTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $PromptTemplatesTable,
          PromptTemplate,
          $$PromptTemplatesTableFilterComposer,
          $$PromptTemplatesTableOrderingComposer,
          $$PromptTemplatesTableAnnotationComposer,
          $$PromptTemplatesTableCreateCompanionBuilder,
          $$PromptTemplatesTableUpdateCompanionBuilder,
          (
            PromptTemplate,
            BaseReferences<
              _$MxcroDatabase,
              $PromptTemplatesTable,
              PromptTemplate
            >,
          ),
          PromptTemplate,
          PrefetchHooks Function()
        > {
  $$PromptTemplatesTableTableManager(
    _$MxcroDatabase db,
    $PromptTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromptTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromptTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromptTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> templateBody = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromptTemplatesCompanion(
                id: id,
                title: title,
                category: category,
                templateBody: templateBody,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> category = const Value.absent(),
                required String templateBody,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromptTemplatesCompanion.insert(
                id: id,
                title: title,
                category: category,
                templateBody: templateBody,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromptTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $PromptTemplatesTable,
      PromptTemplate,
      $$PromptTemplatesTableFilterComposer,
      $$PromptTemplatesTableOrderingComposer,
      $$PromptTemplatesTableAnnotationComposer,
      $$PromptTemplatesTableCreateCompanionBuilder,
      $$PromptTemplatesTableUpdateCompanionBuilder,
      (
        PromptTemplate,
        BaseReferences<_$MxcroDatabase, $PromptTemplatesTable, PromptTemplate>,
      ),
      PromptTemplate,
      PrefetchHooks Function()
    >;
typedef $$TextSnippetsTableCreateCompanionBuilder =
    TextSnippetsCompanion Function({
      required String id,
      required String trigger,
      required String expansion,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$TextSnippetsTableUpdateCompanionBuilder =
    TextSnippetsCompanion Function({
      Value<String> id,
      Value<String> trigger,
      Value<String> expansion,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$TextSnippetsTableFilterComposer
    extends Composer<_$MxcroDatabase, $TextSnippetsTable> {
  $$TextSnippetsTableFilterComposer({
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

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expansion => $composableBuilder(
    column: $table.expansion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TextSnippetsTableOrderingComposer
    extends Composer<_$MxcroDatabase, $TextSnippetsTable> {
  $$TextSnippetsTableOrderingComposer({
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

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expansion => $composableBuilder(
    column: $table.expansion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TextSnippetsTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $TextSnippetsTable> {
  $$TextSnippetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<String> get expansion =>
      $composableBuilder(column: $table.expansion, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TextSnippetsTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $TextSnippetsTable,
          TextSnippet,
          $$TextSnippetsTableFilterComposer,
          $$TextSnippetsTableOrderingComposer,
          $$TextSnippetsTableAnnotationComposer,
          $$TextSnippetsTableCreateCompanionBuilder,
          $$TextSnippetsTableUpdateCompanionBuilder,
          (
            TextSnippet,
            BaseReferences<_$MxcroDatabase, $TextSnippetsTable, TextSnippet>,
          ),
          TextSnippet,
          PrefetchHooks Function()
        > {
  $$TextSnippetsTableTableManager(_$MxcroDatabase db, $TextSnippetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TextSnippetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TextSnippetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TextSnippetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<String> expansion = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TextSnippetsCompanion(
                id: id,
                trigger: trigger,
                expansion: expansion,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trigger,
                required String expansion,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TextSnippetsCompanion.insert(
                id: id,
                trigger: trigger,
                expansion: expansion,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TextSnippetsTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $TextSnippetsTable,
      TextSnippet,
      $$TextSnippetsTableFilterComposer,
      $$TextSnippetsTableOrderingComposer,
      $$TextSnippetsTableAnnotationComposer,
      $$TextSnippetsTableCreateCompanionBuilder,
      $$TextSnippetsTableUpdateCompanionBuilder,
      (
        TextSnippet,
        BaseReferences<_$MxcroDatabase, $TextSnippetsTable, TextSnippet>,
      ),
      TextSnippet,
      PrefetchHooks Function()
    >;
typedef $$VaultSecretsTableCreateCompanionBuilder =
    VaultSecretsCompanion Function({
      required String id,
      required String envName,
      required String keyName,
      required String cipherValue,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$VaultSecretsTableUpdateCompanionBuilder =
    VaultSecretsCompanion Function({
      Value<String> id,
      Value<String> envName,
      Value<String> keyName,
      Value<String> cipherValue,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$VaultSecretsTableFilterComposer
    extends Composer<_$MxcroDatabase, $VaultSecretsTable> {
  $$VaultSecretsTableFilterComposer({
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

  ColumnFilters<String> get envName => $composableBuilder(
    column: $table.envName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyName => $composableBuilder(
    column: $table.keyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cipherValue => $composableBuilder(
    column: $table.cipherValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultSecretsTableOrderingComposer
    extends Composer<_$MxcroDatabase, $VaultSecretsTable> {
  $$VaultSecretsTableOrderingComposer({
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

  ColumnOrderings<String> get envName => $composableBuilder(
    column: $table.envName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyName => $composableBuilder(
    column: $table.keyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cipherValue => $composableBuilder(
    column: $table.cipherValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultSecretsTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $VaultSecretsTable> {
  $$VaultSecretsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get envName =>
      $composableBuilder(column: $table.envName, builder: (column) => column);

  GeneratedColumn<String> get keyName =>
      $composableBuilder(column: $table.keyName, builder: (column) => column);

  GeneratedColumn<String> get cipherValue => $composableBuilder(
    column: $table.cipherValue,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VaultSecretsTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $VaultSecretsTable,
          VaultSecret,
          $$VaultSecretsTableFilterComposer,
          $$VaultSecretsTableOrderingComposer,
          $$VaultSecretsTableAnnotationComposer,
          $$VaultSecretsTableCreateCompanionBuilder,
          $$VaultSecretsTableUpdateCompanionBuilder,
          (
            VaultSecret,
            BaseReferences<_$MxcroDatabase, $VaultSecretsTable, VaultSecret>,
          ),
          VaultSecret,
          PrefetchHooks Function()
        > {
  $$VaultSecretsTableTableManager(_$MxcroDatabase db, $VaultSecretsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultSecretsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultSecretsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultSecretsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> envName = const Value.absent(),
                Value<String> keyName = const Value.absent(),
                Value<String> cipherValue = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultSecretsCompanion(
                id: id,
                envName: envName,
                keyName: keyName,
                cipherValue: cipherValue,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String envName,
                required String keyName,
                required String cipherValue,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultSecretsCompanion.insert(
                id: id,
                envName: envName,
                keyName: keyName,
                cipherValue: cipherValue,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultSecretsTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $VaultSecretsTable,
      VaultSecret,
      $$VaultSecretsTableFilterComposer,
      $$VaultSecretsTableOrderingComposer,
      $$VaultSecretsTableAnnotationComposer,
      $$VaultSecretsTableCreateCompanionBuilder,
      $$VaultSecretsTableUpdateCompanionBuilder,
      (
        VaultSecret,
        BaseReferences<_$MxcroDatabase, $VaultSecretsTable, VaultSecret>,
      ),
      VaultSecret,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String op,
      Value<String> payloadJson,
      required int createdAtMs,
      Value<bool> synced,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> op,
      Value<String> payloadJson,
      Value<int> createdAtMs,
      Value<bool> synced,
      Value<int> rowid,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$MxcroDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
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

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$MxcroDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$MxcroDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$MxcroDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$MxcroDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$MxcroDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                op: op,
                payloadJson: payloadJson,
                createdAtMs: createdAtMs,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String op,
                Value<String> payloadJson = const Value.absent(),
                required int createdAtMs,
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                op: op,
                payloadJson: payloadJson,
                createdAtMs: createdAtMs,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$MxcroDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$MxcroDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;

class $MxcroDatabaseManager {
  final _$MxcroDatabase _db;
  $MxcroDatabaseManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db, _db.alarms);
  $$ClipboardEntriesTableTableManager get clipboardEntries =>
      $$ClipboardEntriesTableTableManager(_db, _db.clipboardEntries);
  $$WidgetPositionsTableTableManager get widgetPositions =>
      $$WidgetPositionsTableTableManager(_db, _db.widgetPositions);
  $$PromptTemplatesTableTableManager get promptTemplates =>
      $$PromptTemplatesTableTableManager(_db, _db.promptTemplates);
  $$TextSnippetsTableTableManager get textSnippets =>
      $$TextSnippetsTableTableManager(_db, _db.textSnippets);
  $$VaultSecretsTableTableManager get vaultSecrets =>
      $$VaultSecretsTableTableManager(_db, _db.vaultSecrets);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
}
