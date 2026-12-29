// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ArtistsTable extends Artists with TableInfo<$ArtistsTable, Artist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _musicBrainzIdMeta = const VerificationMeta(
    'musicBrainzId',
  );
  @override
  late final GeneratedColumn<String> musicBrainzId = GeneratedColumn<String>(
    'music_brainz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkUrlMeta = const VerificationMeta(
    'linkUrl',
  );
  @override
  late final GeneratedColumn<String> linkUrl = GeneratedColumn<String>(
    'link_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    musicBrainzId,
    linkUrl,
    bio,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artists';
  @override
  VerificationContext validateIntegrity(
    Insertable<Artist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('music_brainz_id')) {
      context.handle(
        _musicBrainzIdMeta,
        musicBrainzId.isAcceptableOrUnknown(
          data['music_brainz_id']!,
          _musicBrainzIdMeta,
        ),
      );
    }
    if (data.containsKey('link_url')) {
      context.handle(
        _linkUrlMeta,
        linkUrl.isAcceptableOrUnknown(data['link_url']!, _linkUrlMeta),
      );
    }
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Artist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Artist(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      musicBrainzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}music_brainz_id'],
      ),
      linkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_url'],
      ),
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $ArtistsTable createAlias(String alias) {
    return $ArtistsTable(attachedDatabase, alias);
  }
}

class Artist extends DataClass implements Insertable<Artist> {
  /// Primary key.
  final String id;

  /// Display name.
  final String name;

  /// MusicBrainz Artist ID (MBID).
  final String? musicBrainzId;

  /// External URL.
  final String? linkUrl;

  /// Biography text.
  final String? bio;

  /// Whether artist is favorited / liked.
  final bool isFavorite;
  const Artist({
    required this.id,
    required this.name,
    this.musicBrainzId,
    this.linkUrl,
    this.bio,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || musicBrainzId != null) {
      map['music_brainz_id'] = Variable<String>(musicBrainzId);
    }
    if (!nullToAbsent || linkUrl != null) {
      map['link_url'] = Variable<String>(linkUrl);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  ArtistsCompanion toCompanion(bool nullToAbsent) {
    return ArtistsCompanion(
      id: Value(id),
      name: Value(name),
      musicBrainzId: musicBrainzId == null && nullToAbsent
          ? const Value.absent()
          : Value(musicBrainzId),
      linkUrl: linkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(linkUrl),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      isFavorite: Value(isFavorite),
    );
  }

  factory Artist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Artist(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      musicBrainzId: serializer.fromJson<String?>(json['musicBrainzId']),
      linkUrl: serializer.fromJson<String?>(json['linkUrl']),
      bio: serializer.fromJson<String?>(json['bio']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'musicBrainzId': serializer.toJson<String?>(musicBrainzId),
      'linkUrl': serializer.toJson<String?>(linkUrl),
      'bio': serializer.toJson<String?>(bio),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  Artist copyWith({
    String? id,
    String? name,
    Value<String?> musicBrainzId = const Value.absent(),
    Value<String?> linkUrl = const Value.absent(),
    Value<String?> bio = const Value.absent(),
    bool? isFavorite,
  }) => Artist(
    id: id ?? this.id,
    name: name ?? this.name,
    musicBrainzId: musicBrainzId.present
        ? musicBrainzId.value
        : this.musicBrainzId,
    linkUrl: linkUrl.present ? linkUrl.value : this.linkUrl,
    bio: bio.present ? bio.value : this.bio,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  Artist copyWithCompanion(ArtistsCompanion data) {
    return Artist(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      musicBrainzId: data.musicBrainzId.present
          ? data.musicBrainzId.value
          : this.musicBrainzId,
      linkUrl: data.linkUrl.present ? data.linkUrl.value : this.linkUrl,
      bio: data.bio.present ? data.bio.value : this.bio,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Artist(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('musicBrainzId: $musicBrainzId, ')
          ..write('linkUrl: $linkUrl, ')
          ..write('bio: $bio, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, musicBrainzId, linkUrl, bio, isFavorite);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Artist &&
          other.id == this.id &&
          other.name == this.name &&
          other.musicBrainzId == this.musicBrainzId &&
          other.linkUrl == this.linkUrl &&
          other.bio == this.bio &&
          other.isFavorite == this.isFavorite);
}

class ArtistsCompanion extends UpdateCompanion<Artist> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> musicBrainzId;
  final Value<String?> linkUrl;
  final Value<String?> bio;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const ArtistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.musicBrainzId = const Value.absent(),
    this.linkUrl = const Value.absent(),
    this.bio = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtistsCompanion.insert({
    required String id,
    required String name,
    this.musicBrainzId = const Value.absent(),
    this.linkUrl = const Value.absent(),
    this.bio = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Artist> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? musicBrainzId,
    Expression<String>? linkUrl,
    Expression<String>? bio,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (musicBrainzId != null) 'music_brainz_id': musicBrainzId,
      if (linkUrl != null) 'link_url': linkUrl,
      if (bio != null) 'bio': bio,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtistsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? musicBrainzId,
    Value<String?>? linkUrl,
    Value<String?>? bio,
    Value<bool>? isFavorite,
    Value<int>? rowid,
  }) {
    return ArtistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      musicBrainzId: musicBrainzId ?? this.musicBrainzId,
      linkUrl: linkUrl ?? this.linkUrl,
      bio: bio ?? this.bio,
      isFavorite: isFavorite ?? this.isFavorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (musicBrainzId.present) {
      map['music_brainz_id'] = Variable<String>(musicBrainzId.value);
    }
    if (linkUrl.present) {
      map['link_url'] = Variable<String>(linkUrl.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('musicBrainzId: $musicBrainzId, ')
          ..write('linkUrl: $linkUrl, ')
          ..write('bio: $bio, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumsTable extends Albums with TableInfo<$AlbumsTable, Album> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artists (id)',
    ),
  );
  static const VerificationMeta _displayArtistMeta = const VerificationMeta(
    'displayArtist',
  );
  @override
  late final GeneratedColumn<String> displayArtist = GeneratedColumn<String>(
    'display_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _musicBrainzIdMeta = const VerificationMeta(
    'musicBrainzId',
  );
  @override
  late final GeneratedColumn<String> musicBrainzId = GeneratedColumn<String>(
    'music_brainz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    artistId,
    displayArtist,
    musicBrainzId,
    year,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<Album> instance, {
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
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    }
    if (data.containsKey('display_artist')) {
      context.handle(
        _displayArtistMeta,
        displayArtist.isAcceptableOrUnknown(
          data['display_artist']!,
          _displayArtistMeta,
        ),
      );
    }
    if (data.containsKey('music_brainz_id')) {
      context.handle(
        _musicBrainzIdMeta,
        musicBrainzId.isAcceptableOrUnknown(
          data['music_brainz_id']!,
          _musicBrainzIdMeta,
        ),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Album map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Album(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      ),
      displayArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_artist'],
      ),
      musicBrainzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}music_brainz_id'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $AlbumsTable createAlias(String alias) {
    return $AlbumsTable(attachedDatabase, alias);
  }
}

class Album extends DataClass implements Insertable<Album> {
  /// Primary key.
  final String id;

  /// Display title.
  final String title;

  /// Foreign key to Artists.
  final String? artistId;

  /// Formatted display artist string when album has multiple artists.
  final String? displayArtist;

  /// MusicBrainz Album/Release ID (MBID).
  final String? musicBrainzId;

  /// Release year of the album (e.g. 2005, 2019).
  final int? year;

  /// Whether album is favorited / liked.
  final bool isFavorite;
  const Album({
    required this.id,
    required this.title,
    this.artistId,
    this.displayArtist,
    this.musicBrainzId,
    this.year,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artistId != null) {
      map['artist_id'] = Variable<String>(artistId);
    }
    if (!nullToAbsent || displayArtist != null) {
      map['display_artist'] = Variable<String>(displayArtist);
    }
    if (!nullToAbsent || musicBrainzId != null) {
      map['music_brainz_id'] = Variable<String>(musicBrainzId);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      id: Value(id),
      title: Value(title),
      artistId: artistId == null && nullToAbsent
          ? const Value.absent()
          : Value(artistId),
      displayArtist: displayArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(displayArtist),
      musicBrainzId: musicBrainzId == null && nullToAbsent
          ? const Value.absent()
          : Value(musicBrainzId),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      isFavorite: Value(isFavorite),
    );
  }

  factory Album.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Album(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artistId: serializer.fromJson<String?>(json['artistId']),
      displayArtist: serializer.fromJson<String?>(json['displayArtist']),
      musicBrainzId: serializer.fromJson<String?>(json['musicBrainzId']),
      year: serializer.fromJson<int?>(json['year']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artistId': serializer.toJson<String?>(artistId),
      'displayArtist': serializer.toJson<String?>(displayArtist),
      'musicBrainzId': serializer.toJson<String?>(musicBrainzId),
      'year': serializer.toJson<int?>(year),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  Album copyWith({
    String? id,
    String? title,
    Value<String?> artistId = const Value.absent(),
    Value<String?> displayArtist = const Value.absent(),
    Value<String?> musicBrainzId = const Value.absent(),
    Value<int?> year = const Value.absent(),
    bool? isFavorite,
  }) => Album(
    id: id ?? this.id,
    title: title ?? this.title,
    artistId: artistId.present ? artistId.value : this.artistId,
    displayArtist: displayArtist.present
        ? displayArtist.value
        : this.displayArtist,
    musicBrainzId: musicBrainzId.present
        ? musicBrainzId.value
        : this.musicBrainzId,
    year: year.present ? year.value : this.year,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  Album copyWithCompanion(AlbumsCompanion data) {
    return Album(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      displayArtist: data.displayArtist.present
          ? data.displayArtist.value
          : this.displayArtist,
      musicBrainzId: data.musicBrainzId.present
          ? data.musicBrainzId.value
          : this.musicBrainzId,
      year: data.year.present ? data.year.value : this.year,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Album(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artistId: $artistId, ')
          ..write('displayArtist: $displayArtist, ')
          ..write('musicBrainzId: $musicBrainzId, ')
          ..write('year: $year, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artistId,
    displayArtist,
    musicBrainzId,
    year,
    isFavorite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Album &&
          other.id == this.id &&
          other.title == this.title &&
          other.artistId == this.artistId &&
          other.displayArtist == this.displayArtist &&
          other.musicBrainzId == this.musicBrainzId &&
          other.year == this.year &&
          other.isFavorite == this.isFavorite);
}

class AlbumsCompanion extends UpdateCompanion<Album> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> artistId;
  final Value<String?> displayArtist;
  final Value<String?> musicBrainzId;
  final Value<int?> year;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artistId = const Value.absent(),
    this.displayArtist = const Value.absent(),
    this.musicBrainzId = const Value.absent(),
    this.year = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String id,
    required String title,
    this.artistId = const Value.absent(),
    this.displayArtist = const Value.absent(),
    this.musicBrainzId = const Value.absent(),
    this.year = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<Album> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artistId,
    Expression<String>? displayArtist,
    Expression<String>? musicBrainzId,
    Expression<int>? year,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artistId != null) 'artist_id': artistId,
      if (displayArtist != null) 'display_artist': displayArtist,
      if (musicBrainzId != null) 'music_brainz_id': musicBrainzId,
      if (year != null) 'year': year,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? artistId,
    Value<String?>? displayArtist,
    Value<String?>? musicBrainzId,
    Value<int?>? year,
    Value<bool>? isFavorite,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      artistId: artistId ?? this.artistId,
      displayArtist: displayArtist ?? this.displayArtist,
      musicBrainzId: musicBrainzId ?? this.musicBrainzId,
      year: year ?? this.year,
      isFavorite: isFavorite ?? this.isFavorite,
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
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (displayArtist.present) {
      map['display_artist'] = Variable<String>(displayArtist.value);
    }
    if (musicBrainzId.present) {
      map['music_brainz_id'] = Variable<String>(musicBrainzId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artistId: $artistId, ')
          ..write('displayArtist: $displayArtist, ')
          ..write('musicBrainzId: $musicBrainzId, ')
          ..write('year: $year, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TracksTable extends Tracks with TableInfo<$TracksTable, Track> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artists (id)',
    ),
  );
  static const VerificationMeta _displayArtistMeta = const VerificationMeta(
    'displayArtist',
  );
  @override
  late final GeneratedColumn<String> displayArtist = GeneratedColumn<String>(
    'display_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES albums (id)',
    ),
  );
  static const VerificationMeta _musicBrainzIdMeta = const VerificationMeta(
    'musicBrainzId',
  );
  @override
  late final GeneratedColumn<String> musicBrainzId = GeneratedColumn<String>(
    'music_brainz_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TrackSource, int> source =
      GeneratedColumn<int>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<TrackSource>($TracksTable.$convertersource);
  static const VerificationMeta _remotePathMeta = const VerificationMeta(
    'remotePath',
  );
  @override
  late final GeneratedColumn<String> remotePath = GeneratedColumn<String>(
    'remote_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _deleteAtMsMeta = const VerificationMeta(
    'deleteAtMs',
  );
  @override
  late final GeneratedColumn<int> deleteAtMs = GeneratedColumn<int>(
    'delete_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  @override
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discNumberMeta = const VerificationMeta(
    'discNumber',
  );
  @override
  late final GeneratedColumn<int> discNumber = GeneratedColumn<int>(
    'disc_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isExplicitMeta = const VerificationMeta(
    'isExplicit',
  );
  @override
  late final GeneratedColumn<bool> isExplicit = GeneratedColumn<bool>(
    'is_explicit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_explicit" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isNewMeta = const VerificationMeta('isNew');
  @override
  late final GeneratedColumn<bool> isNew = GeneratedColumn<bool>(
    'is_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_new" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _playCountMeta = const VerificationMeta(
    'playCount',
  );
  @override
  late final GeneratedColumn<int> playCount = GeneratedColumn<int>(
    'play_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _skipCountMeta = const VerificationMeta(
    'skipCount',
  );
  @override
  late final GeneratedColumn<int> skipCount = GeneratedColumn<int>(
    'skip_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bitrateMeta = const VerificationMeta(
    'bitrate',
  );
  @override
  late final GeneratedColumn<int> bitrate = GeneratedColumn<int>(
    'bitrate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  @override
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCorruptedMeta = const VerificationMeta(
    'isCorrupted',
  );
  @override
  late final GeneratedColumn<bool> isCorrupted = GeneratedColumn<bool>(
    'is_corrupted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_corrupted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastPlayedAtMsMeta = const VerificationMeta(
    'lastPlayedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastPlayedAtMs = GeneratedColumn<int>(
    'last_played_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    title,
    artistId,
    displayArtist,
    albumId,
    musicBrainzId,
    durationMs,
    format,
    source,
    remotePath,
    checksum,
    createdAtMs,
    deleteAtMs,
    trackNumber,
    discNumber,
    isExplicit,
    isNew,
    playCount,
    skipCount,
    bitrate,
    sampleRate,
    isCorrupted,
    lastPlayedAtMs,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Track> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    }
    if (data.containsKey('display_artist')) {
      context.handle(
        _displayArtistMeta,
        displayArtist.isAcceptableOrUnknown(
          data['display_artist']!,
          _displayArtistMeta,
        ),
      );
    }
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    }
    if (data.containsKey('music_brainz_id')) {
      context.handle(
        _musicBrainzIdMeta,
        musicBrainzId.isAcceptableOrUnknown(
          data['music_brainz_id']!,
          _musicBrainzIdMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('remote_path')) {
      context.handle(
        _remotePathMeta,
        remotePath.isAcceptableOrUnknown(data['remote_path']!, _remotePathMeta),
      );
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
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
    if (data.containsKey('delete_at_ms')) {
      context.handle(
        _deleteAtMsMeta,
        deleteAtMs.isAcceptableOrUnknown(
          data['delete_at_ms']!,
          _deleteAtMsMeta,
        ),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('disc_number')) {
      context.handle(
        _discNumberMeta,
        discNumber.isAcceptableOrUnknown(data['disc_number']!, _discNumberMeta),
      );
    }
    if (data.containsKey('is_explicit')) {
      context.handle(
        _isExplicitMeta,
        isExplicit.isAcceptableOrUnknown(data['is_explicit']!, _isExplicitMeta),
      );
    }
    if (data.containsKey('is_new')) {
      context.handle(
        _isNewMeta,
        isNew.isAcceptableOrUnknown(data['is_new']!, _isNewMeta),
      );
    }
    if (data.containsKey('play_count')) {
      context.handle(
        _playCountMeta,
        playCount.isAcceptableOrUnknown(data['play_count']!, _playCountMeta),
      );
    }
    if (data.containsKey('skip_count')) {
      context.handle(
        _skipCountMeta,
        skipCount.isAcceptableOrUnknown(data['skip_count']!, _skipCountMeta),
      );
    }
    if (data.containsKey('bitrate')) {
      context.handle(
        _bitrateMeta,
        bitrate.isAcceptableOrUnknown(data['bitrate']!, _bitrateMeta),
      );
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('is_corrupted')) {
      context.handle(
        _isCorruptedMeta,
        isCorrupted.isAcceptableOrUnknown(
          data['is_corrupted']!,
          _isCorruptedMeta,
        ),
      );
    }
    if (data.containsKey('last_played_at_ms')) {
      context.handle(
        _lastPlayedAtMsMeta,
        lastPlayedAtMs.isAcceptableOrUnknown(
          data['last_played_at_ms']!,
          _lastPlayedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Track map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Track(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      ),
      displayArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_artist'],
      ),
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      ),
      musicBrainzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}music_brainz_id'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      source: $TracksTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}source'],
        )!,
      ),
      remotePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_path'],
      ),
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      deleteAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delete_at_ms'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      discNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disc_number'],
      ),
      isExplicit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_explicit'],
      )!,
      isNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_new'],
      )!,
      playCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}play_count'],
      )!,
      skipCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skip_count'],
      )!,
      bitrate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate'],
      ),
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      ),
      isCorrupted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_corrupted'],
      )!,
      lastPlayedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_played_at_ms'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TrackSource, int, int> $convertersource =
      const EnumIndexConverter<TrackSource>(TrackSource.values);
}

class Track extends DataClass implements Insertable<Track> {
  /// Primary key.
  final String id;

  /// Absolute local file path.
  final String path;

  /// Display title.
  final String title;

  /// Foreign key reference to Artists.
  final String? artistId;

  /// Formatted display artist string when track has multiple artists.
  final String? displayArtist;

  /// Foreign key reference to Albums.
  final String? albumId;

  /// MusicBrainz Track/Recording ID (MBID).
  final String? musicBrainzId;

  /// Duration in milliseconds.
  final int durationMs;

  /// File format extension.
  final String format;

  /// Origin of the track.
  final TrackSource source;

  /// Remote path when sourced from SFTP.
  final String? remotePath;

  /// Optional content checksum.
  final String? checksum;

  /// Creation timestamp (UTC milliseconds).
  final int createdAtMs;

  /// Timestamp to permanently delete the track (UTC milliseconds). If null, not trashed.
  final int? deleteAtMs;

  /// Track number on the album.
  final int? trackNumber;

  /// Disc number.
  final int? discNumber;

  /// Whether the track is marked as explicit.
  final bool isExplicit;

  /// Whether the track is newly imported/downloaded and unplayed.
  final bool isNew;

  /// Total playback count.
  final int playCount;

  /// Total skip count (skipped before 10% playback).
  final int skipCount;

  /// Bitrate in kbps.
  final int? bitrate;

  /// Sample rate in Hz.
  final int? sampleRate;

  /// Whether the track is corrupted / failed format recognition.
  final bool isCorrupted;

  /// Timestamp when the track was last played/listened to (UTC milliseconds).
  final int? lastPlayedAtMs;

  /// Whether the track is favorited / liked.
  final bool isFavorite;
  const Track({
    required this.id,
    required this.path,
    required this.title,
    this.artistId,
    this.displayArtist,
    this.albumId,
    this.musicBrainzId,
    required this.durationMs,
    required this.format,
    required this.source,
    this.remotePath,
    this.checksum,
    required this.createdAtMs,
    this.deleteAtMs,
    this.trackNumber,
    this.discNumber,
    required this.isExplicit,
    required this.isNew,
    required this.playCount,
    required this.skipCount,
    this.bitrate,
    this.sampleRate,
    required this.isCorrupted,
    this.lastPlayedAtMs,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['path'] = Variable<String>(path);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artistId != null) {
      map['artist_id'] = Variable<String>(artistId);
    }
    if (!nullToAbsent || displayArtist != null) {
      map['display_artist'] = Variable<String>(displayArtist);
    }
    if (!nullToAbsent || albumId != null) {
      map['album_id'] = Variable<String>(albumId);
    }
    if (!nullToAbsent || musicBrainzId != null) {
      map['music_brainz_id'] = Variable<String>(musicBrainzId);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['format'] = Variable<String>(format);
    {
      map['source'] = Variable<int>(
        $TracksTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || remotePath != null) {
      map['remote_path'] = Variable<String>(remotePath);
    }
    if (!nullToAbsent || checksum != null) {
      map['checksum'] = Variable<String>(checksum);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || deleteAtMs != null) {
      map['delete_at_ms'] = Variable<int>(deleteAtMs);
    }
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    if (!nullToAbsent || discNumber != null) {
      map['disc_number'] = Variable<int>(discNumber);
    }
    map['is_explicit'] = Variable<bool>(isExplicit);
    map['is_new'] = Variable<bool>(isNew);
    map['play_count'] = Variable<int>(playCount);
    map['skip_count'] = Variable<int>(skipCount);
    if (!nullToAbsent || bitrate != null) {
      map['bitrate'] = Variable<int>(bitrate);
    }
    if (!nullToAbsent || sampleRate != null) {
      map['sample_rate'] = Variable<int>(sampleRate);
    }
    map['is_corrupted'] = Variable<bool>(isCorrupted);
    if (!nullToAbsent || lastPlayedAtMs != null) {
      map['last_played_at_ms'] = Variable<int>(lastPlayedAtMs);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      path: Value(path),
      title: Value(title),
      artistId: artistId == null && nullToAbsent
          ? const Value.absent()
          : Value(artistId),
      displayArtist: displayArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(displayArtist),
      albumId: albumId == null && nullToAbsent
          ? const Value.absent()
          : Value(albumId),
      musicBrainzId: musicBrainzId == null && nullToAbsent
          ? const Value.absent()
          : Value(musicBrainzId),
      durationMs: Value(durationMs),
      format: Value(format),
      source: Value(source),
      remotePath: remotePath == null && nullToAbsent
          ? const Value.absent()
          : Value(remotePath),
      checksum: checksum == null && nullToAbsent
          ? const Value.absent()
          : Value(checksum),
      createdAtMs: Value(createdAtMs),
      deleteAtMs: deleteAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deleteAtMs),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      discNumber: discNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(discNumber),
      isExplicit: Value(isExplicit),
      isNew: Value(isNew),
      playCount: Value(playCount),
      skipCount: Value(skipCount),
      bitrate: bitrate == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrate),
      sampleRate: sampleRate == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRate),
      isCorrupted: Value(isCorrupted),
      lastPlayedAtMs: lastPlayedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAtMs),
      isFavorite: Value(isFavorite),
    );
  }

  factory Track.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Track(
      id: serializer.fromJson<String>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      title: serializer.fromJson<String>(json['title']),
      artistId: serializer.fromJson<String?>(json['artistId']),
      displayArtist: serializer.fromJson<String?>(json['displayArtist']),
      albumId: serializer.fromJson<String?>(json['albumId']),
      musicBrainzId: serializer.fromJson<String?>(json['musicBrainzId']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      format: serializer.fromJson<String>(json['format']),
      source: $TracksTable.$convertersource.fromJson(
        serializer.fromJson<int>(json['source']),
      ),
      remotePath: serializer.fromJson<String?>(json['remotePath']),
      checksum: serializer.fromJson<String?>(json['checksum']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      deleteAtMs: serializer.fromJson<int?>(json['deleteAtMs']),
      trackNumber: serializer.fromJson<int?>(json['trackNumber']),
      discNumber: serializer.fromJson<int?>(json['discNumber']),
      isExplicit: serializer.fromJson<bool>(json['isExplicit']),
      isNew: serializer.fromJson<bool>(json['isNew']),
      playCount: serializer.fromJson<int>(json['playCount']),
      skipCount: serializer.fromJson<int>(json['skipCount']),
      bitrate: serializer.fromJson<int?>(json['bitrate']),
      sampleRate: serializer.fromJson<int?>(json['sampleRate']),
      isCorrupted: serializer.fromJson<bool>(json['isCorrupted']),
      lastPlayedAtMs: serializer.fromJson<int?>(json['lastPlayedAtMs']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'path': serializer.toJson<String>(path),
      'title': serializer.toJson<String>(title),
      'artistId': serializer.toJson<String?>(artistId),
      'displayArtist': serializer.toJson<String?>(displayArtist),
      'albumId': serializer.toJson<String?>(albumId),
      'musicBrainzId': serializer.toJson<String?>(musicBrainzId),
      'durationMs': serializer.toJson<int>(durationMs),
      'format': serializer.toJson<String>(format),
      'source': serializer.toJson<int>(
        $TracksTable.$convertersource.toJson(source),
      ),
      'remotePath': serializer.toJson<String?>(remotePath),
      'checksum': serializer.toJson<String?>(checksum),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'deleteAtMs': serializer.toJson<int?>(deleteAtMs),
      'trackNumber': serializer.toJson<int?>(trackNumber),
      'discNumber': serializer.toJson<int?>(discNumber),
      'isExplicit': serializer.toJson<bool>(isExplicit),
      'isNew': serializer.toJson<bool>(isNew),
      'playCount': serializer.toJson<int>(playCount),
      'skipCount': serializer.toJson<int>(skipCount),
      'bitrate': serializer.toJson<int?>(bitrate),
      'sampleRate': serializer.toJson<int?>(sampleRate),
      'isCorrupted': serializer.toJson<bool>(isCorrupted),
      'lastPlayedAtMs': serializer.toJson<int?>(lastPlayedAtMs),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  Track copyWith({
    String? id,
    String? path,
    String? title,
    Value<String?> artistId = const Value.absent(),
    Value<String?> displayArtist = const Value.absent(),
    Value<String?> albumId = const Value.absent(),
    Value<String?> musicBrainzId = const Value.absent(),
    int? durationMs,
    String? format,
    TrackSource? source,
    Value<String?> remotePath = const Value.absent(),
    Value<String?> checksum = const Value.absent(),
    int? createdAtMs,
    Value<int?> deleteAtMs = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    Value<int?> discNumber = const Value.absent(),
    bool? isExplicit,
    bool? isNew,
    int? playCount,
    int? skipCount,
    Value<int?> bitrate = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
    bool? isCorrupted,
    Value<int?> lastPlayedAtMs = const Value.absent(),
    bool? isFavorite,
  }) => Track(
    id: id ?? this.id,
    path: path ?? this.path,
    title: title ?? this.title,
    artistId: artistId.present ? artistId.value : this.artistId,
    displayArtist: displayArtist.present
        ? displayArtist.value
        : this.displayArtist,
    albumId: albumId.present ? albumId.value : this.albumId,
    musicBrainzId: musicBrainzId.present
        ? musicBrainzId.value
        : this.musicBrainzId,
    durationMs: durationMs ?? this.durationMs,
    format: format ?? this.format,
    source: source ?? this.source,
    remotePath: remotePath.present ? remotePath.value : this.remotePath,
    checksum: checksum.present ? checksum.value : this.checksum,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    deleteAtMs: deleteAtMs.present ? deleteAtMs.value : this.deleteAtMs,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    discNumber: discNumber.present ? discNumber.value : this.discNumber,
    isExplicit: isExplicit ?? this.isExplicit,
    isNew: isNew ?? this.isNew,
    playCount: playCount ?? this.playCount,
    skipCount: skipCount ?? this.skipCount,
    bitrate: bitrate.present ? bitrate.value : this.bitrate,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
    isCorrupted: isCorrupted ?? this.isCorrupted,
    lastPlayedAtMs: lastPlayedAtMs.present
        ? lastPlayedAtMs.value
        : this.lastPlayedAtMs,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  Track copyWithCompanion(TracksCompanion data) {
    return Track(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      title: data.title.present ? data.title.value : this.title,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      displayArtist: data.displayArtist.present
          ? data.displayArtist.value
          : this.displayArtist,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      musicBrainzId: data.musicBrainzId.present
          ? data.musicBrainzId.value
          : this.musicBrainzId,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      format: data.format.present ? data.format.value : this.format,
      source: data.source.present ? data.source.value : this.source,
      remotePath: data.remotePath.present
          ? data.remotePath.value
          : this.remotePath,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      deleteAtMs: data.deleteAtMs.present
          ? data.deleteAtMs.value
          : this.deleteAtMs,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      discNumber: data.discNumber.present
          ? data.discNumber.value
          : this.discNumber,
      isExplicit: data.isExplicit.present
          ? data.isExplicit.value
          : this.isExplicit,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      playCount: data.playCount.present ? data.playCount.value : this.playCount,
      skipCount: data.skipCount.present ? data.skipCount.value : this.skipCount,
      bitrate: data.bitrate.present ? data.bitrate.value : this.bitrate,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      isCorrupted: data.isCorrupted.present
          ? data.isCorrupted.value
          : this.isCorrupted,
      lastPlayedAtMs: data.lastPlayedAtMs.present
          ? data.lastPlayedAtMs.value
          : this.lastPlayedAtMs,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Track(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('title: $title, ')
          ..write('artistId: $artistId, ')
          ..write('displayArtist: $displayArtist, ')
          ..write('albumId: $albumId, ')
          ..write('musicBrainzId: $musicBrainzId, ')
          ..write('durationMs: $durationMs, ')
          ..write('format: $format, ')
          ..write('source: $source, ')
          ..write('remotePath: $remotePath, ')
          ..write('checksum: $checksum, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('deleteAtMs: $deleteAtMs, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('isExplicit: $isExplicit, ')
          ..write('isNew: $isNew, ')
          ..write('playCount: $playCount, ')
          ..write('skipCount: $skipCount, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('isCorrupted: $isCorrupted, ')
          ..write('lastPlayedAtMs: $lastPlayedAtMs, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    path,
    title,
    artistId,
    displayArtist,
    albumId,
    musicBrainzId,
    durationMs,
    format,
    source,
    remotePath,
    checksum,
    createdAtMs,
    deleteAtMs,
    trackNumber,
    discNumber,
    isExplicit,
    isNew,
    playCount,
    skipCount,
    bitrate,
    sampleRate,
    isCorrupted,
    lastPlayedAtMs,
    isFavorite,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Track &&
          other.id == this.id &&
          other.path == this.path &&
          other.title == this.title &&
          other.artistId == this.artistId &&
          other.displayArtist == this.displayArtist &&
          other.albumId == this.albumId &&
          other.musicBrainzId == this.musicBrainzId &&
          other.durationMs == this.durationMs &&
          other.format == this.format &&
          other.source == this.source &&
          other.remotePath == this.remotePath &&
          other.checksum == this.checksum &&
          other.createdAtMs == this.createdAtMs &&
          other.deleteAtMs == this.deleteAtMs &&
          other.trackNumber == this.trackNumber &&
          other.discNumber == this.discNumber &&
          other.isExplicit == this.isExplicit &&
          other.isNew == this.isNew &&
          other.playCount == this.playCount &&
          other.skipCount == this.skipCount &&
          other.bitrate == this.bitrate &&
          other.sampleRate == this.sampleRate &&
          other.isCorrupted == this.isCorrupted &&
          other.lastPlayedAtMs == this.lastPlayedAtMs &&
          other.isFavorite == this.isFavorite);
}

class TracksCompanion extends UpdateCompanion<Track> {
  final Value<String> id;
  final Value<String> path;
  final Value<String> title;
  final Value<String?> artistId;
  final Value<String?> displayArtist;
  final Value<String?> albumId;
  final Value<String?> musicBrainzId;
  final Value<int> durationMs;
  final Value<String> format;
  final Value<TrackSource> source;
  final Value<String?> remotePath;
  final Value<String?> checksum;
  final Value<int> createdAtMs;
  final Value<int?> deleteAtMs;
  final Value<int?> trackNumber;
  final Value<int?> discNumber;
  final Value<bool> isExplicit;
  final Value<bool> isNew;
  final Value<int> playCount;
  final Value<int> skipCount;
  final Value<int?> bitrate;
  final Value<int?> sampleRate;
  final Value<bool> isCorrupted;
  final Value<int?> lastPlayedAtMs;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.title = const Value.absent(),
    this.artistId = const Value.absent(),
    this.displayArtist = const Value.absent(),
    this.albumId = const Value.absent(),
    this.musicBrainzId = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.format = const Value.absent(),
    this.source = const Value.absent(),
    this.remotePath = const Value.absent(),
    this.checksum = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.deleteAtMs = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.isExplicit = const Value.absent(),
    this.isNew = const Value.absent(),
    this.playCount = const Value.absent(),
    this.skipCount = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.isCorrupted = const Value.absent(),
    this.lastPlayedAtMs = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksCompanion.insert({
    required String id,
    required String path,
    required String title,
    this.artistId = const Value.absent(),
    this.displayArtist = const Value.absent(),
    this.albumId = const Value.absent(),
    this.musicBrainzId = const Value.absent(),
    this.durationMs = const Value.absent(),
    required String format,
    required TrackSource source,
    this.remotePath = const Value.absent(),
    this.checksum = const Value.absent(),
    required int createdAtMs,
    this.deleteAtMs = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.isExplicit = const Value.absent(),
    this.isNew = const Value.absent(),
    this.playCount = const Value.absent(),
    this.skipCount = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.isCorrupted = const Value.absent(),
    this.lastPlayedAtMs = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       path = Value(path),
       title = Value(title),
       format = Value(format),
       source = Value(source),
       createdAtMs = Value(createdAtMs);
  static Insertable<Track> custom({
    Expression<String>? id,
    Expression<String>? path,
    Expression<String>? title,
    Expression<String>? artistId,
    Expression<String>? displayArtist,
    Expression<String>? albumId,
    Expression<String>? musicBrainzId,
    Expression<int>? durationMs,
    Expression<String>? format,
    Expression<int>? source,
    Expression<String>? remotePath,
    Expression<String>? checksum,
    Expression<int>? createdAtMs,
    Expression<int>? deleteAtMs,
    Expression<int>? trackNumber,
    Expression<int>? discNumber,
    Expression<bool>? isExplicit,
    Expression<bool>? isNew,
    Expression<int>? playCount,
    Expression<int>? skipCount,
    Expression<int>? bitrate,
    Expression<int>? sampleRate,
    Expression<bool>? isCorrupted,
    Expression<int>? lastPlayedAtMs,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (title != null) 'title': title,
      if (artistId != null) 'artist_id': artistId,
      if (displayArtist != null) 'display_artist': displayArtist,
      if (albumId != null) 'album_id': albumId,
      if (musicBrainzId != null) 'music_brainz_id': musicBrainzId,
      if (durationMs != null) 'duration_ms': durationMs,
      if (format != null) 'format': format,
      if (source != null) 'source': source,
      if (remotePath != null) 'remote_path': remotePath,
      if (checksum != null) 'checksum': checksum,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (deleteAtMs != null) 'delete_at_ms': deleteAtMs,
      if (trackNumber != null) 'track_number': trackNumber,
      if (discNumber != null) 'disc_number': discNumber,
      if (isExplicit != null) 'is_explicit': isExplicit,
      if (isNew != null) 'is_new': isNew,
      if (playCount != null) 'play_count': playCount,
      if (skipCount != null) 'skip_count': skipCount,
      if (bitrate != null) 'bitrate': bitrate,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (isCorrupted != null) 'is_corrupted': isCorrupted,
      if (lastPlayedAtMs != null) 'last_played_at_ms': lastPlayedAtMs,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksCompanion copyWith({
    Value<String>? id,
    Value<String>? path,
    Value<String>? title,
    Value<String?>? artistId,
    Value<String?>? displayArtist,
    Value<String?>? albumId,
    Value<String?>? musicBrainzId,
    Value<int>? durationMs,
    Value<String>? format,
    Value<TrackSource>? source,
    Value<String?>? remotePath,
    Value<String?>? checksum,
    Value<int>? createdAtMs,
    Value<int?>? deleteAtMs,
    Value<int?>? trackNumber,
    Value<int?>? discNumber,
    Value<bool>? isExplicit,
    Value<bool>? isNew,
    Value<int>? playCount,
    Value<int>? skipCount,
    Value<int?>? bitrate,
    Value<int?>? sampleRate,
    Value<bool>? isCorrupted,
    Value<int?>? lastPlayedAtMs,
    Value<bool>? isFavorite,
    Value<int>? rowid,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      title: title ?? this.title,
      artistId: artistId ?? this.artistId,
      displayArtist: displayArtist ?? this.displayArtist,
      albumId: albumId ?? this.albumId,
      musicBrainzId: musicBrainzId ?? this.musicBrainzId,
      durationMs: durationMs ?? this.durationMs,
      format: format ?? this.format,
      source: source ?? this.source,
      remotePath: remotePath ?? this.remotePath,
      checksum: checksum ?? this.checksum,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      deleteAtMs: deleteAtMs ?? this.deleteAtMs,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      isExplicit: isExplicit ?? this.isExplicit,
      isNew: isNew ?? this.isNew,
      playCount: playCount ?? this.playCount,
      skipCount: skipCount ?? this.skipCount,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      isCorrupted: isCorrupted ?? this.isCorrupted,
      lastPlayedAtMs: lastPlayedAtMs ?? this.lastPlayedAtMs,
      isFavorite: isFavorite ?? this.isFavorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (displayArtist.present) {
      map['display_artist'] = Variable<String>(displayArtist.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (musicBrainzId.present) {
      map['music_brainz_id'] = Variable<String>(musicBrainzId.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (source.present) {
      map['source'] = Variable<int>(
        $TracksTable.$convertersource.toSql(source.value),
      );
    }
    if (remotePath.present) {
      map['remote_path'] = Variable<String>(remotePath.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (deleteAtMs.present) {
      map['delete_at_ms'] = Variable<int>(deleteAtMs.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (discNumber.present) {
      map['disc_number'] = Variable<int>(discNumber.value);
    }
    if (isExplicit.present) {
      map['is_explicit'] = Variable<bool>(isExplicit.value);
    }
    if (isNew.present) {
      map['is_new'] = Variable<bool>(isNew.value);
    }
    if (playCount.present) {
      map['play_count'] = Variable<int>(playCount.value);
    }
    if (skipCount.present) {
      map['skip_count'] = Variable<int>(skipCount.value);
    }
    if (bitrate.present) {
      map['bitrate'] = Variable<int>(bitrate.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (isCorrupted.present) {
      map['is_corrupted'] = Variable<bool>(isCorrupted.value);
    }
    if (lastPlayedAtMs.present) {
      map['last_played_at_ms'] = Variable<int>(lastPlayedAtMs.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('title: $title, ')
          ..write('artistId: $artistId, ')
          ..write('displayArtist: $displayArtist, ')
          ..write('albumId: $albumId, ')
          ..write('musicBrainzId: $musicBrainzId, ')
          ..write('durationMs: $durationMs, ')
          ..write('format: $format, ')
          ..write('source: $source, ')
          ..write('remotePath: $remotePath, ')
          ..write('checksum: $checksum, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('deleteAtMs: $deleteAtMs, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('isExplicit: $isExplicit, ')
          ..write('isNew: $isNew, ')
          ..write('playCount: $playCount, ')
          ..write('skipCount: $skipCount, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('isCorrupted: $isCorrupted, ')
          ..write('lastPlayedAtMs: $lastPlayedAtMs, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistsTable extends Playlists
    with TableInfo<$PlaylistsTable, Playlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlaylistSortOption, int> sortBy =
      GeneratedColumn<int>(
        'sort_by',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(PlaylistSortOption.dateAddedAsc.index),
      ).withConverter<PlaylistSortOption>($PlaylistsTable.$convertersortBy);
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remoteServerIdMeta = const VerificationMeta(
    'remoteServerId',
  );
  @override
  late final GeneratedColumn<String> remoteServerId = GeneratedColumn<String>(
    'remote_server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remotePlaylistIdMeta = const VerificationMeta(
    'remotePlaylistId',
  );
  @override
  late final GeneratedColumn<String> remotePlaylistId = GeneratedColumn<String>(
    'remote_playlist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    mood,
    createdAtMs,
    updatedAtMs,
    sortBy,
    isSystem,
    remoteServerId,
    remotePlaylistId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<Playlist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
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
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    if (data.containsKey('remote_server_id')) {
      context.handle(
        _remoteServerIdMeta,
        remoteServerId.isAcceptableOrUnknown(
          data['remote_server_id']!,
          _remoteServerIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_playlist_id')) {
      context.handle(
        _remotePlaylistIdMeta,
        remotePlaylistId.isAcceptableOrUnknown(
          data['remote_playlist_id']!,
          _remotePlaylistIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Playlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Playlist(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      sortBy: $PlaylistsTable.$convertersortBy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}sort_by'],
        )!,
      ),
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
      remoteServerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_server_id'],
      ),
      remotePlaylistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_playlist_id'],
      ),
    );
  }

  @override
  $PlaylistsTable createAlias(String alias) {
    return $PlaylistsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PlaylistSortOption, int, int> $convertersortBy =
      const EnumIndexConverter<PlaylistSortOption>(PlaylistSortOption.values);
}

class Playlist extends DataClass implements Insertable<Playlist> {
  /// Primary key.
  final String id;

  /// Playlist display name.
  final String name;

  /// Optional description for the playlist.
  final String? description;

  /// Mood identifier for generated mood playlists; null for manual playlists.
  final String? mood;

  /// Creation timestamp (UTC milliseconds).
  final int createdAtMs;

  /// Last update timestamp (UTC milliseconds).
  final int updatedAtMs;

  /// Saved track sorting option for this playlist.
  final PlaylistSortOption sortBy;

  /// Whether this is a reserved system playlist (e.g. Favorites).
  final bool isSystem;

  /// Optional remote server identifier if imported from a remote server (e.g. Subsonic/Plex).
  final String? remoteServerId;

  /// Optional remote playlist identifier from the remote server.
  final String? remotePlaylistId;
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.mood,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.sortBy,
    required this.isSystem,
    this.remoteServerId,
    this.remotePlaylistId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(mood);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    {
      map['sort_by'] = Variable<int>(
        $PlaylistsTable.$convertersortBy.toSql(sortBy),
      );
    }
    map['is_system'] = Variable<bool>(isSystem);
    if (!nullToAbsent || remoteServerId != null) {
      map['remote_server_id'] = Variable<String>(remoteServerId);
    }
    if (!nullToAbsent || remotePlaylistId != null) {
      map['remote_playlist_id'] = Variable<String>(remotePlaylistId);
    }
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      sortBy: Value(sortBy),
      isSystem: Value(isSystem),
      remoteServerId: remoteServerId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteServerId),
      remotePlaylistId: remotePlaylistId == null && nullToAbsent
          ? const Value.absent()
          : Value(remotePlaylistId),
    );
  }

  factory Playlist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Playlist(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      mood: serializer.fromJson<String?>(json['mood']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      sortBy: $PlaylistsTable.$convertersortBy.fromJson(
        serializer.fromJson<int>(json['sortBy']),
      ),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      remoteServerId: serializer.fromJson<String?>(json['remoteServerId']),
      remotePlaylistId: serializer.fromJson<String?>(json['remotePlaylistId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'mood': serializer.toJson<String?>(mood),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'sortBy': serializer.toJson<int>(
        $PlaylistsTable.$convertersortBy.toJson(sortBy),
      ),
      'isSystem': serializer.toJson<bool>(isSystem),
      'remoteServerId': serializer.toJson<String?>(remoteServerId),
      'remotePlaylistId': serializer.toJson<String?>(remotePlaylistId),
    };
  }

  Playlist copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> mood = const Value.absent(),
    int? createdAtMs,
    int? updatedAtMs,
    PlaylistSortOption? sortBy,
    bool? isSystem,
    Value<String?> remoteServerId = const Value.absent(),
    Value<String?> remotePlaylistId = const Value.absent(),
  }) => Playlist(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    mood: mood.present ? mood.value : this.mood,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    sortBy: sortBy ?? this.sortBy,
    isSystem: isSystem ?? this.isSystem,
    remoteServerId: remoteServerId.present
        ? remoteServerId.value
        : this.remoteServerId,
    remotePlaylistId: remotePlaylistId.present
        ? remotePlaylistId.value
        : this.remotePlaylistId,
  );
  Playlist copyWithCompanion(PlaylistsCompanion data) {
    return Playlist(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      mood: data.mood.present ? data.mood.value : this.mood,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      sortBy: data.sortBy.present ? data.sortBy.value : this.sortBy,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      remoteServerId: data.remoteServerId.present
          ? data.remoteServerId.value
          : this.remoteServerId,
      remotePlaylistId: data.remotePlaylistId.present
          ? data.remotePlaylistId.value
          : this.remotePlaylistId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Playlist(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('mood: $mood, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('sortBy: $sortBy, ')
          ..write('isSystem: $isSystem, ')
          ..write('remoteServerId: $remoteServerId, ')
          ..write('remotePlaylistId: $remotePlaylistId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    mood,
    createdAtMs,
    updatedAtMs,
    sortBy,
    isSystem,
    remoteServerId,
    remotePlaylistId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Playlist &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.mood == this.mood &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.sortBy == this.sortBy &&
          other.isSystem == this.isSystem &&
          other.remoteServerId == this.remoteServerId &&
          other.remotePlaylistId == this.remotePlaylistId);
}

class PlaylistsCompanion extends UpdateCompanion<Playlist> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> mood;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<PlaylistSortOption> sortBy;
  final Value<bool> isSystem;
  final Value<String?> remoteServerId;
  final Value<String?> remotePlaylistId;
  final Value<int> rowid;
  const PlaylistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.mood = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.sortBy = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.remoteServerId = const Value.absent(),
    this.remotePlaylistId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.mood = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    this.sortBy = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.remoteServerId = const Value.absent(),
    this.remotePlaylistId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<Playlist> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? mood,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? sortBy,
    Expression<bool>? isSystem,
    Expression<String>? remoteServerId,
    Expression<String>? remotePlaylistId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (mood != null) 'mood': mood,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (sortBy != null) 'sort_by': sortBy,
      if (isSystem != null) 'is_system': isSystem,
      if (remoteServerId != null) 'remote_server_id': remoteServerId,
      if (remotePlaylistId != null) 'remote_playlist_id': remotePlaylistId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? mood,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<PlaylistSortOption>? sortBy,
    Value<bool>? isSystem,
    Value<String?>? remoteServerId,
    Value<String?>? remotePlaylistId,
    Value<int>? rowid,
  }) {
    return PlaylistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      mood: mood ?? this.mood,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      sortBy: sortBy ?? this.sortBy,
      isSystem: isSystem ?? this.isSystem,
      remoteServerId: remoteServerId ?? this.remoteServerId,
      remotePlaylistId: remotePlaylistId ?? this.remotePlaylistId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (sortBy.present) {
      map['sort_by'] = Variable<int>(
        $PlaylistsTable.$convertersortBy.toSql(sortBy.value),
      );
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (remoteServerId.present) {
      map['remote_server_id'] = Variable<String>(remoteServerId.value);
    }
    if (remotePlaylistId.present) {
      map['remote_playlist_id'] = Variable<String>(remotePlaylistId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('mood: $mood, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('sortBy: $sortBy, ')
          ..write('isSystem: $isSystem, ')
          ..write('remoteServerId: $remoteServerId, ')
          ..write('remotePlaylistId: $remotePlaylistId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistItemsTable extends PlaylistItems
    with TableInfo<$PlaylistItemsTable, PlaylistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playlists (id)',
    ),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, playlistId, trackId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PlaylistItemsTable createAlias(String alias) {
    return $PlaylistItemsTable(attachedDatabase, alias);
  }
}

class PlaylistItem extends DataClass implements Insertable<PlaylistItem> {
  /// Primary key.
  final String id;

  /// Parent playlist id.
  final String playlistId;

  /// Track id.
  final String trackId;

  /// Zero-based order within the playlist.
  final int position;
  const PlaylistItem({
    required this.id,
    required this.playlistId,
    required this.trackId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['playlist_id'] = Variable<String>(playlistId);
    map['track_id'] = Variable<String>(trackId);
    map['position'] = Variable<int>(position);
    return map;
  }

  PlaylistItemsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistItemsCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      trackId: Value(trackId),
      position: Value(position),
    );
  }

  factory PlaylistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistItem(
      id: serializer.fromJson<String>(json['id']),
      playlistId: serializer.fromJson<String>(json['playlistId']),
      trackId: serializer.fromJson<String>(json['trackId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'playlistId': serializer.toJson<String>(playlistId),
      'trackId': serializer.toJson<String>(trackId),
      'position': serializer.toJson<int>(position),
    };
  }

  PlaylistItem copyWith({
    String? id,
    String? playlistId,
    String? trackId,
    int? position,
  }) => PlaylistItem(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    trackId: trackId ?? this.trackId,
    position: position ?? this.position,
  );
  PlaylistItem copyWithCompanion(PlaylistItemsCompanion data) {
    return PlaylistItem(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItem(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, playlistId, trackId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistItem &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.trackId == this.trackId &&
          other.position == this.position);
}

class PlaylistItemsCompanion extends UpdateCompanion<PlaylistItem> {
  final Value<String> id;
  final Value<String> playlistId;
  final Value<String> trackId;
  final Value<int> position;
  final Value<int> rowid;
  const PlaylistItemsCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistItemsCompanion.insert({
    required String id,
    required String playlistId,
    required String trackId,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       playlistId = Value(playlistId),
       trackId = Value(trackId),
       position = Value(position);
  static Insertable<PlaylistItem> custom({
    Expression<String>? id,
    Expression<String>? playlistId,
    Expression<String>? trackId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (trackId != null) 'track_id': trackId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? playlistId,
    Value<String>? trackId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return PlaylistItemsCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      trackId: trackId ?? this.trackId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemsCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemoteServersTable extends RemoteServers
    with TableInfo<$RemoteServersTable, RemoteServer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemoteServersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(22),
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteRootMeta = const VerificationMeta(
    'remoteRoot',
  );
  @override
  late final GeneratedColumn<String> remoteRoot = GeneratedColumn<String>(
    'remote_root',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('/'),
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
  @override
  late final GeneratedColumnWithTypeConverter<ServerType, int> serverType =
      GeneratedColumn<int>(
        'server_type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<ServerType>($RemoteServersTable.$converterserverType);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    host,
    port,
    username,
    remoteRoot,
    createdAtMs,
    serverType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'remote_servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<RemoteServer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('remote_root')) {
      context.handle(
        _remoteRootMeta,
        remoteRoot.isAcceptableOrUnknown(data['remote_root']!, _remoteRootMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RemoteServer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RemoteServer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      remoteRoot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_root'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      serverType: $RemoteServersTable.$converterserverType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}server_type'],
        )!,
      ),
    );
  }

  @override
  $RemoteServersTable createAlias(String alias) {
    return $RemoteServersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ServerType, int, int> $converterserverType =
      const EnumIndexConverter<ServerType>(ServerType.values);
}

class RemoteServer extends DataClass implements Insertable<RemoteServer> {
  /// Primary key.
  final String id;

  /// Display name.
  final String name;

  /// Hostname or IP.
  final String host;

  /// TCP port.
  final int port;

  /// SSH username.
  final String username;

  /// Optional remote root path.
  final String remoteRoot;

  /// Creation timestamp (UTC milliseconds).
  final int createdAtMs;

  /// Protocol type (sftp, subsonic, plex).
  final ServerType serverType;
  const RemoteServer({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.username,
    required this.remoteRoot,
    required this.createdAtMs,
    required this.serverType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['host'] = Variable<String>(host);
    map['port'] = Variable<int>(port);
    map['username'] = Variable<String>(username);
    map['remote_root'] = Variable<String>(remoteRoot);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    {
      map['server_type'] = Variable<int>(
        $RemoteServersTable.$converterserverType.toSql(serverType),
      );
    }
    return map;
  }

  RemoteServersCompanion toCompanion(bool nullToAbsent) {
    return RemoteServersCompanion(
      id: Value(id),
      name: Value(name),
      host: Value(host),
      port: Value(port),
      username: Value(username),
      remoteRoot: Value(remoteRoot),
      createdAtMs: Value(createdAtMs),
      serverType: Value(serverType),
    );
  }

  factory RemoteServer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RemoteServer(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      host: serializer.fromJson<String>(json['host']),
      port: serializer.fromJson<int>(json['port']),
      username: serializer.fromJson<String>(json['username']),
      remoteRoot: serializer.fromJson<String>(json['remoteRoot']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      serverType: $RemoteServersTable.$converterserverType.fromJson(
        serializer.fromJson<int>(json['serverType']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'host': serializer.toJson<String>(host),
      'port': serializer.toJson<int>(port),
      'username': serializer.toJson<String>(username),
      'remoteRoot': serializer.toJson<String>(remoteRoot),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'serverType': serializer.toJson<int>(
        $RemoteServersTable.$converterserverType.toJson(serverType),
      ),
    };
  }

  RemoteServer copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? username,
    String? remoteRoot,
    int? createdAtMs,
    ServerType? serverType,
  }) => RemoteServer(
    id: id ?? this.id,
    name: name ?? this.name,
    host: host ?? this.host,
    port: port ?? this.port,
    username: username ?? this.username,
    remoteRoot: remoteRoot ?? this.remoteRoot,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    serverType: serverType ?? this.serverType,
  );
  RemoteServer copyWithCompanion(RemoteServersCompanion data) {
    return RemoteServer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      host: data.host.present ? data.host.value : this.host,
      port: data.port.present ? data.port.value : this.port,
      username: data.username.present ? data.username.value : this.username,
      remoteRoot: data.remoteRoot.present
          ? data.remoteRoot.value
          : this.remoteRoot,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      serverType: data.serverType.present
          ? data.serverType.value
          : this.serverType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RemoteServer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('username: $username, ')
          ..write('remoteRoot: $remoteRoot, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('serverType: $serverType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    host,
    port,
    username,
    remoteRoot,
    createdAtMs,
    serverType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RemoteServer &&
          other.id == this.id &&
          other.name == this.name &&
          other.host == this.host &&
          other.port == this.port &&
          other.username == this.username &&
          other.remoteRoot == this.remoteRoot &&
          other.createdAtMs == this.createdAtMs &&
          other.serverType == this.serverType);
}

class RemoteServersCompanion extends UpdateCompanion<RemoteServer> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> host;
  final Value<int> port;
  final Value<String> username;
  final Value<String> remoteRoot;
  final Value<int> createdAtMs;
  final Value<ServerType> serverType;
  final Value<int> rowid;
  const RemoteServersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.host = const Value.absent(),
    this.port = const Value.absent(),
    this.username = const Value.absent(),
    this.remoteRoot = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.serverType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemoteServersCompanion.insert({
    required String id,
    required String name,
    required String host,
    this.port = const Value.absent(),
    required String username,
    this.remoteRoot = const Value.absent(),
    required int createdAtMs,
    this.serverType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       host = Value(host),
       username = Value(username),
       createdAtMs = Value(createdAtMs);
  static Insertable<RemoteServer> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? host,
    Expression<int>? port,
    Expression<String>? username,
    Expression<String>? remoteRoot,
    Expression<int>? createdAtMs,
    Expression<int>? serverType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (host != null) 'host': host,
      if (port != null) 'port': port,
      if (username != null) 'username': username,
      if (remoteRoot != null) 'remote_root': remoteRoot,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (serverType != null) 'server_type': serverType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemoteServersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? host,
    Value<int>? port,
    Value<String>? username,
    Value<String>? remoteRoot,
    Value<int>? createdAtMs,
    Value<ServerType>? serverType,
    Value<int>? rowid,
  }) {
    return RemoteServersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      remoteRoot: remoteRoot ?? this.remoteRoot,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      serverType: serverType ?? this.serverType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (remoteRoot.present) {
      map['remote_root'] = Variable<String>(remoteRoot.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (serverType.present) {
      map['server_type'] = Variable<int>(
        $RemoteServersTable.$converterserverType.toSql(serverType.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemoteServersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('username: $username, ')
          ..write('remoteRoot: $remoteRoot, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('serverType: $serverType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadJobsTable extends DownloadJobs
    with TableInfo<$DownloadJobsTable, DownloadJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES remote_servers (id)',
    ),
  );
  static const VerificationMeta _remotePathMeta = const VerificationMeta(
    'remotePath',
  );
  @override
  late final GeneratedColumn<String> remotePath = GeneratedColumn<String>(
    'remote_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DownloadStatus, int> status =
      GeneratedColumn<int>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DownloadStatus>($DownloadJobsTable.$converterstatus);
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    remotePath,
    displayName,
    localPath,
    status,
    progress,
    errorMessage,
    retryCount,
    createdAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('remote_path')) {
      context.handle(
        _remotePathMeta,
        remotePath.isAcceptableOrUnknown(data['remote_path']!, _remotePathMeta),
      );
    } else if (isInserting) {
      context.missing(_remotePathMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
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
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DownloadJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadJob(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      remotePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_path'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      status: $DownloadJobsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}status'],
        )!,
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $DownloadJobsTable createAlias(String alias) {
    return $DownloadJobsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DownloadStatus, int, int> $converterstatus =
      const EnumIndexConverter<DownloadStatus>(DownloadStatus.values);
}

class DownloadJob extends DataClass implements Insertable<DownloadJob> {
  /// Primary key.
  final String id;

  /// Target server id.
  final String serverId;

  /// Remote file path.
  final String remotePath;

  /// Human-readable name when [remotePath] is an opaque id (Subsonic/Plex).
  final String? displayName;

  /// Destination local path.
  final String localPath;

  /// Job status.
  final DownloadStatus status;

  /// Progress from 0.0 to 1.0.
  final double progress;

  /// Optional error message.
  final String? errorMessage;

  /// Retry attempt count.
  final int retryCount;

  /// Creation timestamp (UTC milliseconds).
  final int createdAtMs;

  /// Update timestamp (UTC milliseconds).
  final int updatedAtMs;
  const DownloadJob({
    required this.id,
    required this.serverId,
    required this.remotePath,
    this.displayName,
    required this.localPath,
    required this.status,
    required this.progress,
    this.errorMessage,
    required this.retryCount,
    required this.createdAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['server_id'] = Variable<String>(serverId);
    map['remote_path'] = Variable<String>(remotePath);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['local_path'] = Variable<String>(localPath);
    {
      map['status'] = Variable<int>(
        $DownloadJobsTable.$converterstatus.toSql(status),
      );
    }
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  DownloadJobsCompanion toCompanion(bool nullToAbsent) {
    return DownloadJobsCompanion(
      id: Value(id),
      serverId: Value(serverId),
      remotePath: Value(remotePath),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      localPath: Value(localPath),
      status: Value(status),
      progress: Value(progress),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      retryCount: Value(retryCount),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory DownloadJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadJob(
      id: serializer.fromJson<String>(json['id']),
      serverId: serializer.fromJson<String>(json['serverId']),
      remotePath: serializer.fromJson<String>(json['remotePath']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      localPath: serializer.fromJson<String>(json['localPath']),
      status: $DownloadJobsTable.$converterstatus.fromJson(
        serializer.fromJson<int>(json['status']),
      ),
      progress: serializer.fromJson<double>(json['progress']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverId': serializer.toJson<String>(serverId),
      'remotePath': serializer.toJson<String>(remotePath),
      'displayName': serializer.toJson<String?>(displayName),
      'localPath': serializer.toJson<String>(localPath),
      'status': serializer.toJson<int>(
        $DownloadJobsTable.$converterstatus.toJson(status),
      ),
      'progress': serializer.toJson<double>(progress),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  DownloadJob copyWith({
    String? id,
    String? serverId,
    String? remotePath,
    Value<String?> displayName = const Value.absent(),
    String? localPath,
    DownloadStatus? status,
    double? progress,
    Value<String?> errorMessage = const Value.absent(),
    int? retryCount,
    int? createdAtMs,
    int? updatedAtMs,
  }) => DownloadJob(
    id: id ?? this.id,
    serverId: serverId ?? this.serverId,
    remotePath: remotePath ?? this.remotePath,
    displayName: displayName.present ? displayName.value : this.displayName,
    localPath: localPath ?? this.localPath,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    retryCount: retryCount ?? this.retryCount,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  DownloadJob copyWithCompanion(DownloadJobsCompanion data) {
    return DownloadJob(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      remotePath: data.remotePath.present
          ? data.remotePath.value
          : this.remotePath,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadJob(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('remotePath: $remotePath, ')
          ..write('displayName: $displayName, ')
          ..write('localPath: $localPath, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverId,
    remotePath,
    displayName,
    localPath,
    status,
    progress,
    errorMessage,
    retryCount,
    createdAtMs,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadJob &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.remotePath == this.remotePath &&
          other.displayName == this.displayName &&
          other.localPath == this.localPath &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.errorMessage == this.errorMessage &&
          other.retryCount == this.retryCount &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class DownloadJobsCompanion extends UpdateCompanion<DownloadJob> {
  final Value<String> id;
  final Value<String> serverId;
  final Value<String> remotePath;
  final Value<String?> displayName;
  final Value<String> localPath;
  final Value<DownloadStatus> status;
  final Value<double> progress;
  final Value<String?> errorMessage;
  final Value<int> retryCount;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const DownloadJobsCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.remotePath = const Value.absent(),
    this.displayName = const Value.absent(),
    this.localPath = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadJobsCompanion.insert({
    required String id,
    required String serverId,
    required String remotePath,
    this.displayName = const Value.absent(),
    required String localPath,
    required DownloadStatus status,
    this.progress = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       serverId = Value(serverId),
       remotePath = Value(remotePath),
       localPath = Value(localPath),
       status = Value(status),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<DownloadJob> custom({
    Expression<String>? id,
    Expression<String>? serverId,
    Expression<String>? remotePath,
    Expression<String>? displayName,
    Expression<String>? localPath,
    Expression<int>? status,
    Expression<double>? progress,
    Expression<String>? errorMessage,
    Expression<int>? retryCount,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (remotePath != null) 'remote_path': remotePath,
      if (displayName != null) 'display_name': displayName,
      if (localPath != null) 'local_path': localPath,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (errorMessage != null) 'error_message': errorMessage,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadJobsCompanion copyWith({
    Value<String>? id,
    Value<String>? serverId,
    Value<String>? remotePath,
    Value<String?>? displayName,
    Value<String>? localPath,
    Value<DownloadStatus>? status,
    Value<double>? progress,
    Value<String?>? errorMessage,
    Value<int>? retryCount,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return DownloadJobsCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      remotePath: remotePath ?? this.remotePath,
      displayName: displayName ?? this.displayName,
      localPath: localPath ?? this.localPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (remotePath.present) {
      map['remote_path'] = Variable<String>(remotePath.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(
        $DownloadJobsTable.$converterstatus.toSql(status.value),
      );
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadJobsCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('remotePath: $remotePath, ')
          ..write('displayName: $displayName, ')
          ..write('localPath: $localPath, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayerSettingsTable extends PlayerSettings
    with TableInfo<$PlayerSettingsTable, PlayerSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<VisualizerStyle, int>
  visualizerStyle =
      GeneratedColumn<int>(
        'visualizer_style',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(VisualizerStyle.bars.index),
      ).withConverter<VisualizerStyle>(
        $PlayerSettingsTable.$convertervisualizerStyle,
      );
  static const VerificationMeta _shuffleEnabledMeta = const VerificationMeta(
    'shuffleEnabled',
  );
  @override
  late final GeneratedColumn<bool> shuffleEnabled = GeneratedColumn<bool>(
    'shuffle_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shuffle_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RepeatMode, int> repeatMode =
      GeneratedColumn<int>(
        'repeat_mode',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(RepeatMode.off.index),
      ).withConverter<RepeatMode>($PlayerSettingsTable.$converterrepeatMode);
  @override
  late final GeneratedColumnWithTypeConverter<ThemePreference, int>
  themePreference =
      GeneratedColumn<int>(
        'theme_preference',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(ThemePreference.system.index),
      ).withConverter<ThemePreference>(
        $PlayerSettingsTable.$converterthemePreference,
      );
  @override
  late final GeneratedColumnWithTypeConverter<AppThemeScheme, int> themeScheme =
      GeneratedColumn<int>(
        'theme_scheme',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(AppThemeScheme.ember.index),
      ).withConverter<AppThemeScheme>(
        $PlayerSettingsTable.$converterthemeScheme,
      );
  static const VerificationMeta _localeOverrideMeta = const VerificationMeta(
    'localeOverride',
  );
  @override
  late final GeneratedColumn<String> localeOverride = GeneratedColumn<String>(
    'locale_override',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxConcurrentDownloadsMeta =
      const VerificationMeta('maxConcurrentDownloads');
  @override
  late final GeneratedColumn<int> maxConcurrentDownloads = GeneratedColumn<int>(
    'max_concurrent_downloads',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _resumePlaybackMeta = const VerificationMeta(
    'resumePlayback',
  );
  @override
  late final GeneratedColumn<bool> resumePlayback = GeneratedColumn<bool>(
    'resume_playback',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resume_playback" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _crossfadeMeta = const VerificationMeta(
    'crossfade',
  );
  @override
  late final GeneratedColumn<bool> crossfade = GeneratedColumn<bool>(
    'crossfade',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("crossfade" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _normalizeVolumeMeta = const VerificationMeta(
    'normalizeVolume',
  );
  @override
  late final GeneratedColumn<bool> normalizeVolume = GeneratedColumn<bool>(
    'normalize_volume',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("normalize_volume" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<NormalizationLevel, int>
  normalizationLevel =
      GeneratedColumn<int>(
        'normalization_level',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(NormalizationLevel.normal.index),
      ).withConverter<NormalizationLevel>(
        $PlayerSettingsTable.$converternormalizationLevel,
      );
  @override
  late final GeneratedColumnWithTypeConverter<AppDensity, int> density =
      GeneratedColumn<int>(
        'density',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(AppDensity.normal.index),
      ).withConverter<AppDensity>($PlayerSettingsTable.$converterdensity);
  @override
  late final GeneratedColumnWithTypeConverter<LayoutMode, int> layoutMode =
      GeneratedColumn<int>(
        'layout_mode',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(LayoutMode.list.index),
      ).withConverter<LayoutMode>($PlayerSettingsTable.$converterlayoutMode);
  @override
  late final GeneratedColumnWithTypeConverter<OrientationLock, int>
  orientationLock =
      GeneratedColumn<int>(
        'orientation_lock',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(OrientationLock.system.index),
      ).withConverter<OrientationLock>(
        $PlayerSettingsTable.$converterorientationLock,
      );
  @override
  late final GeneratedColumnWithTypeConverter<LibraryGroupingMode, int>
  libraryGrouping =
      GeneratedColumn<int>(
        'library_grouping',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(LibraryGroupingMode.artist.index),
      ).withConverter<LibraryGroupingMode>(
        $PlayerSettingsTable.$converterlibraryGrouping,
      );
  static const VerificationMeta _hideIncompatibleRemoteFilesMeta =
      const VerificationMeta('hideIncompatibleRemoteFiles');
  @override
  late final GeneratedColumn<bool> hideIncompatibleRemoteFiles =
      GeneratedColumn<bool>(
        'hide_incompatible_remote_files',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("hide_incompatible_remote_files" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _crashlyticsEnabledMeta =
      const VerificationMeta('crashlyticsEnabled');
  @override
  late final GeneratedColumn<bool> crashlyticsEnabled = GeneratedColumn<bool>(
    'crashlytics_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("crashlytics_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _crashlyticsPromptedMeta =
      const VerificationMeta('crashlyticsPrompted');
  @override
  late final GeneratedColumn<bool> crashlyticsPrompted = GeneratedColumn<bool>(
    'crashlytics_prompted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("crashlytics_prompted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoRegenerateMoodPlaylistsMeta =
      const VerificationMeta('autoRegenerateMoodPlaylists');
  @override
  late final GeneratedColumn<bool> autoRegenerateMoodPlaylists =
      GeneratedColumn<bool>(
        'auto_regenerate_mood_playlists',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_regenerate_mood_playlists" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  late final GeneratedColumnWithTypeConverter<AudioQuality, int>
  streamingQuality =
      GeneratedColumn<int>(
        'streaming_quality',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(AudioQuality.lossless.index),
      ).withConverter<AudioQuality>(
        $PlayerSettingsTable.$converterstreamingQuality,
      );
  @override
  late final GeneratedColumnWithTypeConverter<AudioQuality, int>
  downloadQuality = GeneratedColumn<int>(
    'download_quality',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: Constant(AudioQuality.lossless.index),
  ).withConverter<AudioQuality>($PlayerSettingsTable.$converterdownloadQuality);
  static const VerificationMeta _downloadOverWifiOnlyMeta =
      const VerificationMeta('downloadOverWifiOnly');
  @override
  late final GeneratedColumn<bool> downloadOverWifiOnly = GeneratedColumn<bool>(
    'download_over_wifi_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("download_over_wifi_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _downloadNotificationsEnabledMeta =
      const VerificationMeta('downloadNotificationsEnabled');
  @override
  late final GeneratedColumn<bool> downloadNotificationsEnabled =
      GeneratedColumn<bool>(
        'download_notifications_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("download_notifications_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  @override
  late final GeneratedColumnWithTypeConverter<DownloadNotificationStyle, int>
  downloadNotificationStyle =
      GeneratedColumn<int>(
        'download_notification_style',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(DownloadNotificationStyle.notifications.index),
      ).withConverter<DownloadNotificationStyle>(
        $PlayerSettingsTable.$converterdownloadNotificationStyle,
      );
  static const VerificationMeta _rssAutoCheckEnabledMeta =
      const VerificationMeta('rssAutoCheckEnabled');
  @override
  late final GeneratedColumn<bool> rssAutoCheckEnabled = GeneratedColumn<bool>(
    'rss_auto_check_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rss_auto_check_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RssCheckInterval, int>
  rssCheckInterval =
      GeneratedColumn<int>(
        'rss_check_interval',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(RssCheckInterval.fifteenMinutes.index),
      ).withConverter<RssCheckInterval>(
        $PlayerSettingsTable.$converterrssCheckInterval,
      );
  static const VerificationMeta _rssNotifyNewEpisodesEnabledMeta =
      const VerificationMeta('rssNotifyNewEpisodesEnabled');
  @override
  late final GeneratedColumn<bool> rssNotifyNewEpisodesEnabled =
      GeneratedColumn<bool>(
        'rss_notify_new_episodes_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("rss_notify_new_episodes_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _rssAutoDownloadNewEpisodesEnabledMeta =
      const VerificationMeta('rssAutoDownloadNewEpisodesEnabled');
  @override
  late final GeneratedColumn<bool> rssAutoDownloadNewEpisodesEnabled =
      GeneratedColumn<bool>(
        'rss_auto_download_new_episodes_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("rss_auto_download_new_episodes_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _rssPreferSkipRewindControlsMeta =
      const VerificationMeta('rssPreferSkipRewindControls');
  @override
  late final GeneratedColumn<bool> rssPreferSkipRewindControls =
      GeneratedColumn<bool>(
        'rss_prefer_skip_rewind_controls',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("rss_prefer_skip_rewind_controls" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _deleteCompletedPodcastDownloadsMeta =
      const VerificationMeta('deleteCompletedPodcastDownloads');
  @override
  late final GeneratedColumn<bool> deleteCompletedPodcastDownloads =
      GeneratedColumn<bool>(
        'delete_completed_podcast_downloads',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("delete_completed_podcast_downloads" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  late final GeneratedColumnWithTypeConverter<AutoOffloadDuration, int>
  autoOffloadDuration =
      GeneratedColumn<int>(
        'auto_offload_duration',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(AutoOffloadDuration.never.index),
      ).withConverter<AutoOffloadDuration>(
        $PlayerSettingsTable.$converterautoOffloadDuration,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DownloadStorageLimit, int>
  downloadStorageLimit =
      GeneratedColumn<int>(
        'download_storage_limit',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(DownloadStorageLimit.unlimited.index),
      ).withConverter<DownloadStorageLimit>(
        $PlayerSettingsTable.$converterdownloadStorageLimit,
      );
  static const VerificationMeta _equalizerEnabledMeta = const VerificationMeta(
    'equalizerEnabled',
  );
  @override
  late final GeneratedColumn<bool> equalizerEnabled = GeneratedColumn<bool>(
    'equalizer_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("equalizer_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _equalizerPresetMeta = const VerificationMeta(
    'equalizerPreset',
  );
  @override
  late final GeneratedColumn<String> equalizerPreset = GeneratedColumn<String>(
    'equalizer_preset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flat'),
  );
  static const VerificationMeta _equalizerBandsMeta = const VerificationMeta(
    'equalizerBands',
  );
  @override
  late final GeneratedColumn<String> equalizerBands = GeneratedColumn<String>(
    'equalizer_bands',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(
      '{"32":0.0,"64":0.0,"125":0.0,"250":0.0,"500":0.0,"1000":0.0,"2000":0.0,"4000":0.0,"8000":0.0,"16000":0.0}',
    ),
  );
  static const VerificationMeta _bassBoostMeta = const VerificationMeta(
    'bassBoost',
  );
  @override
  late final GeneratedColumn<double> bassBoost = GeneratedColumn<double>(
    'bass_boost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _trebleBoostMeta = const VerificationMeta(
    'trebleBoost',
  );
  @override
  late final GeneratedColumn<double> trebleBoost = GeneratedColumn<double>(
    'treble_boost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _customEqualizerPresetsMeta =
      const VerificationMeta('customEqualizerPresets');
  @override
  late final GeneratedColumn<String> customEqualizerPresets =
      GeneratedColumn<String>(
        'custom_equalizer_presets',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _offlineOnlyWhenNoWifiMeta =
      const VerificationMeta('offlineOnlyWhenNoWifi');
  @override
  late final GeneratedColumn<bool> offlineOnlyWhenNoWifi =
      GeneratedColumn<bool>(
        'offline_only_when_no_wifi',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("offline_only_when_no_wifi" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  late final GeneratedColumnWithTypeConverter<OfflineOnlyDuration, int>
  offlineOnlyDuration =
      GeneratedColumn<int>(
        'offline_only_duration',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(OfflineOnlyDuration.untilTurnedOff.index),
      ).withConverter<OfflineOnlyDuration>(
        $PlayerSettingsTable.$converterofflineOnlyDuration,
      );
  static const VerificationMeta _offlineOnlyExpiresAtMsMeta =
      const VerificationMeta('offlineOnlyExpiresAtMs');
  @override
  late final GeneratedColumn<int> offlineOnlyExpiresAtMs = GeneratedColumn<int>(
    'offline_only_expires_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFmEnabledMeta = const VerificationMeta(
    'lastFmEnabled',
  );
  @override
  late final GeneratedColumn<bool> lastFmEnabled = GeneratedColumn<bool>(
    'last_fm_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("last_fm_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _listenBrainzEnabledMeta =
      const VerificationMeta('listenBrainzEnabled');
  @override
  late final GeneratedColumn<bool> listenBrainzEnabled = GeneratedColumn<bool>(
    'listen_brainz_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("listen_brainz_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scrobblePodcastsMeta = const VerificationMeta(
    'scrobblePodcasts',
  );
  @override
  late final GeneratedColumn<bool> scrobblePodcasts = GeneratedColumn<bool>(
    'scrobble_podcasts',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scrobble_podcasts" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scrobbleWifiOnlyMeta = const VerificationMeta(
    'scrobbleWifiOnly',
  );
  @override
  late final GeneratedColumn<bool> scrobbleWifiOnly = GeneratedColumn<bool>(
    'scrobble_wifi_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scrobble_wifi_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    visualizerStyle,
    shuffleEnabled,
    repeatMode,
    themePreference,
    themeScheme,
    localeOverride,
    maxConcurrentDownloads,
    resumePlayback,
    crossfade,
    normalizeVolume,
    normalizationLevel,
    density,
    layoutMode,
    orientationLock,
    libraryGrouping,
    hideIncompatibleRemoteFiles,
    crashlyticsEnabled,
    crashlyticsPrompted,
    autoRegenerateMoodPlaylists,
    streamingQuality,
    downloadQuality,
    downloadOverWifiOnly,
    downloadNotificationsEnabled,
    downloadNotificationStyle,
    rssAutoCheckEnabled,
    rssCheckInterval,
    rssNotifyNewEpisodesEnabled,
    rssAutoDownloadNewEpisodesEnabled,
    rssPreferSkipRewindControls,
    deleteCompletedPodcastDownloads,
    autoOffloadDuration,
    downloadStorageLimit,
    equalizerEnabled,
    equalizerPreset,
    equalizerBands,
    bassBoost,
    trebleBoost,
    customEqualizerPresets,
    offlineOnlyWhenNoWifi,
    offlineOnlyDuration,
    offlineOnlyExpiresAtMs,
    lastFmEnabled,
    listenBrainzEnabled,
    scrobblePodcasts,
    scrobbleWifiOnly,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shuffle_enabled')) {
      context.handle(
        _shuffleEnabledMeta,
        shuffleEnabled.isAcceptableOrUnknown(
          data['shuffle_enabled']!,
          _shuffleEnabledMeta,
        ),
      );
    }
    if (data.containsKey('locale_override')) {
      context.handle(
        _localeOverrideMeta,
        localeOverride.isAcceptableOrUnknown(
          data['locale_override']!,
          _localeOverrideMeta,
        ),
      );
    }
    if (data.containsKey('max_concurrent_downloads')) {
      context.handle(
        _maxConcurrentDownloadsMeta,
        maxConcurrentDownloads.isAcceptableOrUnknown(
          data['max_concurrent_downloads']!,
          _maxConcurrentDownloadsMeta,
        ),
      );
    }
    if (data.containsKey('resume_playback')) {
      context.handle(
        _resumePlaybackMeta,
        resumePlayback.isAcceptableOrUnknown(
          data['resume_playback']!,
          _resumePlaybackMeta,
        ),
      );
    }
    if (data.containsKey('crossfade')) {
      context.handle(
        _crossfadeMeta,
        crossfade.isAcceptableOrUnknown(data['crossfade']!, _crossfadeMeta),
      );
    }
    if (data.containsKey('normalize_volume')) {
      context.handle(
        _normalizeVolumeMeta,
        normalizeVolume.isAcceptableOrUnknown(
          data['normalize_volume']!,
          _normalizeVolumeMeta,
        ),
      );
    }
    if (data.containsKey('hide_incompatible_remote_files')) {
      context.handle(
        _hideIncompatibleRemoteFilesMeta,
        hideIncompatibleRemoteFiles.isAcceptableOrUnknown(
          data['hide_incompatible_remote_files']!,
          _hideIncompatibleRemoteFilesMeta,
        ),
      );
    }
    if (data.containsKey('crashlytics_enabled')) {
      context.handle(
        _crashlyticsEnabledMeta,
        crashlyticsEnabled.isAcceptableOrUnknown(
          data['crashlytics_enabled']!,
          _crashlyticsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('crashlytics_prompted')) {
      context.handle(
        _crashlyticsPromptedMeta,
        crashlyticsPrompted.isAcceptableOrUnknown(
          data['crashlytics_prompted']!,
          _crashlyticsPromptedMeta,
        ),
      );
    }
    if (data.containsKey('auto_regenerate_mood_playlists')) {
      context.handle(
        _autoRegenerateMoodPlaylistsMeta,
        autoRegenerateMoodPlaylists.isAcceptableOrUnknown(
          data['auto_regenerate_mood_playlists']!,
          _autoRegenerateMoodPlaylistsMeta,
        ),
      );
    }
    if (data.containsKey('download_over_wifi_only')) {
      context.handle(
        _downloadOverWifiOnlyMeta,
        downloadOverWifiOnly.isAcceptableOrUnknown(
          data['download_over_wifi_only']!,
          _downloadOverWifiOnlyMeta,
        ),
      );
    }
    if (data.containsKey('download_notifications_enabled')) {
      context.handle(
        _downloadNotificationsEnabledMeta,
        downloadNotificationsEnabled.isAcceptableOrUnknown(
          data['download_notifications_enabled']!,
          _downloadNotificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('rss_auto_check_enabled')) {
      context.handle(
        _rssAutoCheckEnabledMeta,
        rssAutoCheckEnabled.isAcceptableOrUnknown(
          data['rss_auto_check_enabled']!,
          _rssAutoCheckEnabledMeta,
        ),
      );
    }
    if (data.containsKey('rss_notify_new_episodes_enabled')) {
      context.handle(
        _rssNotifyNewEpisodesEnabledMeta,
        rssNotifyNewEpisodesEnabled.isAcceptableOrUnknown(
          data['rss_notify_new_episodes_enabled']!,
          _rssNotifyNewEpisodesEnabledMeta,
        ),
      );
    }
    if (data.containsKey('rss_auto_download_new_episodes_enabled')) {
      context.handle(
        _rssAutoDownloadNewEpisodesEnabledMeta,
        rssAutoDownloadNewEpisodesEnabled.isAcceptableOrUnknown(
          data['rss_auto_download_new_episodes_enabled']!,
          _rssAutoDownloadNewEpisodesEnabledMeta,
        ),
      );
    }
    if (data.containsKey('rss_prefer_skip_rewind_controls')) {
      context.handle(
        _rssPreferSkipRewindControlsMeta,
        rssPreferSkipRewindControls.isAcceptableOrUnknown(
          data['rss_prefer_skip_rewind_controls']!,
          _rssPreferSkipRewindControlsMeta,
        ),
      );
    }
    if (data.containsKey('delete_completed_podcast_downloads')) {
      context.handle(
        _deleteCompletedPodcastDownloadsMeta,
        deleteCompletedPodcastDownloads.isAcceptableOrUnknown(
          data['delete_completed_podcast_downloads']!,
          _deleteCompletedPodcastDownloadsMeta,
        ),
      );
    }
    if (data.containsKey('equalizer_enabled')) {
      context.handle(
        _equalizerEnabledMeta,
        equalizerEnabled.isAcceptableOrUnknown(
          data['equalizer_enabled']!,
          _equalizerEnabledMeta,
        ),
      );
    }
    if (data.containsKey('equalizer_preset')) {
      context.handle(
        _equalizerPresetMeta,
        equalizerPreset.isAcceptableOrUnknown(
          data['equalizer_preset']!,
          _equalizerPresetMeta,
        ),
      );
    }
    if (data.containsKey('equalizer_bands')) {
      context.handle(
        _equalizerBandsMeta,
        equalizerBands.isAcceptableOrUnknown(
          data['equalizer_bands']!,
          _equalizerBandsMeta,
        ),
      );
    }
    if (data.containsKey('bass_boost')) {
      context.handle(
        _bassBoostMeta,
        bassBoost.isAcceptableOrUnknown(data['bass_boost']!, _bassBoostMeta),
      );
    }
    if (data.containsKey('treble_boost')) {
      context.handle(
        _trebleBoostMeta,
        trebleBoost.isAcceptableOrUnknown(
          data['treble_boost']!,
          _trebleBoostMeta,
        ),
      );
    }
    if (data.containsKey('custom_equalizer_presets')) {
      context.handle(
        _customEqualizerPresetsMeta,
        customEqualizerPresets.isAcceptableOrUnknown(
          data['custom_equalizer_presets']!,
          _customEqualizerPresetsMeta,
        ),
      );
    }
    if (data.containsKey('offline_only_when_no_wifi')) {
      context.handle(
        _offlineOnlyWhenNoWifiMeta,
        offlineOnlyWhenNoWifi.isAcceptableOrUnknown(
          data['offline_only_when_no_wifi']!,
          _offlineOnlyWhenNoWifiMeta,
        ),
      );
    }
    if (data.containsKey('offline_only_expires_at_ms')) {
      context.handle(
        _offlineOnlyExpiresAtMsMeta,
        offlineOnlyExpiresAtMs.isAcceptableOrUnknown(
          data['offline_only_expires_at_ms']!,
          _offlineOnlyExpiresAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_fm_enabled')) {
      context.handle(
        _lastFmEnabledMeta,
        lastFmEnabled.isAcceptableOrUnknown(
          data['last_fm_enabled']!,
          _lastFmEnabledMeta,
        ),
      );
    }
    if (data.containsKey('listen_brainz_enabled')) {
      context.handle(
        _listenBrainzEnabledMeta,
        listenBrainzEnabled.isAcceptableOrUnknown(
          data['listen_brainz_enabled']!,
          _listenBrainzEnabledMeta,
        ),
      );
    }
    if (data.containsKey('scrobble_podcasts')) {
      context.handle(
        _scrobblePodcastsMeta,
        scrobblePodcasts.isAcceptableOrUnknown(
          data['scrobble_podcasts']!,
          _scrobblePodcastsMeta,
        ),
      );
    }
    if (data.containsKey('scrobble_wifi_only')) {
      context.handle(
        _scrobbleWifiOnlyMeta,
        scrobbleWifiOnly.isAcceptableOrUnknown(
          data['scrobble_wifi_only']!,
          _scrobbleWifiOnlyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      visualizerStyle: $PlayerSettingsTable.$convertervisualizerStyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}visualizer_style'],
        )!,
      ),
      shuffleEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shuffle_enabled'],
      )!,
      repeatMode: $PlayerSettingsTable.$converterrepeatMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}repeat_mode'],
        )!,
      ),
      themePreference: $PlayerSettingsTable.$converterthemePreference.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}theme_preference'],
        )!,
      ),
      themeScheme: $PlayerSettingsTable.$converterthemeScheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}theme_scheme'],
        )!,
      ),
      localeOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_override'],
      ),
      maxConcurrentDownloads: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_concurrent_downloads'],
      )!,
      resumePlayback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resume_playback'],
      )!,
      crossfade: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}crossfade'],
      )!,
      normalizeVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}normalize_volume'],
      )!,
      normalizationLevel: $PlayerSettingsTable.$converternormalizationLevel
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}normalization_level'],
            )!,
          ),
      density: $PlayerSettingsTable.$converterdensity.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}density'],
        )!,
      ),
      layoutMode: $PlayerSettingsTable.$converterlayoutMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}layout_mode'],
        )!,
      ),
      orientationLock: $PlayerSettingsTable.$converterorientationLock.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}orientation_lock'],
        )!,
      ),
      libraryGrouping: $PlayerSettingsTable.$converterlibraryGrouping.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}library_grouping'],
        )!,
      ),
      hideIncompatibleRemoteFiles: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_incompatible_remote_files'],
      )!,
      crashlyticsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}crashlytics_enabled'],
      )!,
      crashlyticsPrompted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}crashlytics_prompted'],
      )!,
      autoRegenerateMoodPlaylists: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_regenerate_mood_playlists'],
      )!,
      streamingQuality: $PlayerSettingsTable.$converterstreamingQuality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}streaming_quality'],
        )!,
      ),
      downloadQuality: $PlayerSettingsTable.$converterdownloadQuality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}download_quality'],
        )!,
      ),
      downloadOverWifiOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}download_over_wifi_only'],
      )!,
      downloadNotificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}download_notifications_enabled'],
      )!,
      downloadNotificationStyle: $PlayerSettingsTable
          .$converterdownloadNotificationStyle
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}download_notification_style'],
            )!,
          ),
      rssAutoCheckEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rss_auto_check_enabled'],
      )!,
      rssCheckInterval: $PlayerSettingsTable.$converterrssCheckInterval.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}rss_check_interval'],
        )!,
      ),
      rssNotifyNewEpisodesEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rss_notify_new_episodes_enabled'],
      )!,
      rssAutoDownloadNewEpisodesEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rss_auto_download_new_episodes_enabled'],
      )!,
      rssPreferSkipRewindControls: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rss_prefer_skip_rewind_controls'],
      )!,
      deleteCompletedPodcastDownloads: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}delete_completed_podcast_downloads'],
      )!,
      autoOffloadDuration: $PlayerSettingsTable.$converterautoOffloadDuration
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}auto_offload_duration'],
            )!,
          ),
      downloadStorageLimit: $PlayerSettingsTable.$converterdownloadStorageLimit
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}download_storage_limit'],
            )!,
          ),
      equalizerEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}equalizer_enabled'],
      )!,
      equalizerPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equalizer_preset'],
      )!,
      equalizerBands: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equalizer_bands'],
      )!,
      bassBoost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bass_boost'],
      )!,
      trebleBoost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}treble_boost'],
      )!,
      customEqualizerPresets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_equalizer_presets'],
      )!,
      offlineOnlyWhenNoWifi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}offline_only_when_no_wifi'],
      )!,
      offlineOnlyDuration: $PlayerSettingsTable.$converterofflineOnlyDuration
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}offline_only_duration'],
            )!,
          ),
      offlineOnlyExpiresAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offline_only_expires_at_ms'],
      ),
      lastFmEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}last_fm_enabled'],
      )!,
      listenBrainzEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}listen_brainz_enabled'],
      )!,
      scrobblePodcasts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scrobble_podcasts'],
      )!,
      scrobbleWifiOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scrobble_wifi_only'],
      )!,
    );
  }

  @override
  $PlayerSettingsTable createAlias(String alias) {
    return $PlayerSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<VisualizerStyle, int, int>
  $convertervisualizerStyle = const EnumIndexConverter<VisualizerStyle>(
    VisualizerStyle.values,
  );
  static JsonTypeConverter2<RepeatMode, int, int> $converterrepeatMode =
      const EnumIndexConverter<RepeatMode>(RepeatMode.values);
  static JsonTypeConverter2<ThemePreference, int, int>
  $converterthemePreference = const EnumIndexConverter<ThemePreference>(
    ThemePreference.values,
  );
  static JsonTypeConverter2<AppThemeScheme, int, int> $converterthemeScheme =
      const EnumIndexConverter<AppThemeScheme>(AppThemeScheme.values);
  static JsonTypeConverter2<NormalizationLevel, int, int>
  $converternormalizationLevel = const EnumIndexConverter<NormalizationLevel>(
    NormalizationLevel.values,
  );
  static JsonTypeConverter2<AppDensity, int, int> $converterdensity =
      const EnumIndexConverter<AppDensity>(AppDensity.values);
  static JsonTypeConverter2<LayoutMode, int, int> $converterlayoutMode =
      const EnumIndexConverter<LayoutMode>(LayoutMode.values);
  static JsonTypeConverter2<OrientationLock, int, int>
  $converterorientationLock = const EnumIndexConverter<OrientationLock>(
    OrientationLock.values,
  );
  static JsonTypeConverter2<LibraryGroupingMode, int, int>
  $converterlibraryGrouping = const EnumIndexConverter<LibraryGroupingMode>(
    LibraryGroupingMode.values,
  );
  static JsonTypeConverter2<AudioQuality, int, int> $converterstreamingQuality =
      const EnumIndexConverter<AudioQuality>(AudioQuality.values);
  static JsonTypeConverter2<AudioQuality, int, int> $converterdownloadQuality =
      const EnumIndexConverter<AudioQuality>(AudioQuality.values);
  static JsonTypeConverter2<DownloadNotificationStyle, int, int>
  $converterdownloadNotificationStyle =
      const EnumIndexConverter<DownloadNotificationStyle>(
        DownloadNotificationStyle.values,
      );
  static JsonTypeConverter2<RssCheckInterval, int, int>
  $converterrssCheckInterval = const EnumIndexConverter<RssCheckInterval>(
    RssCheckInterval.values,
  );
  static JsonTypeConverter2<AutoOffloadDuration, int, int>
  $converterautoOffloadDuration = const EnumIndexConverter<AutoOffloadDuration>(
    AutoOffloadDuration.values,
  );
  static JsonTypeConverter2<DownloadStorageLimit, int, int>
  $converterdownloadStorageLimit =
      const EnumIndexConverter<DownloadStorageLimit>(
        DownloadStorageLimit.values,
      );
  static JsonTypeConverter2<OfflineOnlyDuration, int, int>
  $converterofflineOnlyDuration = const EnumIndexConverter<OfflineOnlyDuration>(
    OfflineOnlyDuration.values,
  );
}

class PlayerSetting extends DataClass implements Insertable<PlayerSetting> {
  /// Always `default` for the single settings row.
  final String id;

  /// Selected visualizer style.
  final VisualizerStyle visualizerStyle;

  /// Shuffle enabled.
  final bool shuffleEnabled;

  /// Repeat mode.
  final RepeatMode repeatMode;

  /// Theme preference.
  final ThemePreference themePreference;

  /// Named color scheme.
  final AppThemeScheme themeScheme;

  /// Optional locale override (BCP-47), null = device.
  final String? localeOverride;

  /// Maximum concurrent downloads (1-4).
  final int maxConcurrentDownloads;

  /// Resume playback.
  final bool resumePlayback;

  /// Crossfade.
  final bool crossfade;

  /// Normalize volume.
  final bool normalizeVolume;

  /// Loudness normalization target level (quiet, normal, loud).
  final NormalizationLevel normalizationLevel;

  /// UI Density preference.
  final AppDensity density;

  /// Browse layout mode preference.
  final LayoutMode layoutMode;

  /// Screen orientation lock preference.
  final OrientationLock orientationLock;

  /// Library artist grouping mode preference.
  final LibraryGroupingMode libraryGrouping;

  /// Hide incompatible files in remote browser.
  final bool hideIncompatibleRemoteFiles;

  /// Whether Firebase Crashlytics collection is enabled by user.
  final bool crashlyticsEnabled;

  /// Whether the user has been prompted for Crashlytics permission.
  final bool crashlyticsPrompted;

  /// Auto-regenerate mood playlists when new tracks are imported.
  final bool autoRegenerateMoodPlaylists;

  /// Preferred quality when streaming from Subsonic / Plex.
  final AudioQuality streamingQuality;

  /// Preferred quality when downloading from Subsonic / Plex.
  final AudioQuality downloadQuality;

  /// Restrict background downloads and background update checks to Wi-Fi only.
  final bool downloadOverWifiOnly;

  /// Whether download notifications / Live Activities are enabled.
  final bool downloadNotificationsEnabled;

  /// Style of download notifications (notifications vs Live Activities).
  final DownloadNotificationStyle downloadNotificationStyle;

  /// Check subscribed RSS feeds periodically in the background for new episodes.
  final bool rssAutoCheckEnabled;

  /// Frequency interval for background RSS feed checks.
  final RssCheckInterval rssCheckInterval;

  /// Show a notification when a new RSS episode is found.
  final bool rssNotifyNewEpisodesEnabled;

  /// Automatically download new RSS podcast episodes.
  final bool rssAutoDownloadNewEpisodesEnabled;

  /// Prefer 10-second skip/rewind controls over previous/next in lock screen
  /// and media center when playing RSS podcast episodes.
  final bool rssPreferSkipRewindControls;

  /// Delete downloaded podcast episodes from local device once completed.
  final bool deleteCompletedPodcastDownloads;

  /// Duration threshold for auto-offloading unplayed/inactive downloads.
  final AutoOffloadDuration autoOffloadDuration;

  /// Maximum local storage budget allowed for downloaded audio media.
  final DownloadStorageLimit downloadStorageLimit;

  /// Whether graphic equalizer is enabled.
  final bool equalizerEnabled;

  /// Active equalizer preset name ('flat', 'rock', etc.).
  final String equalizerPreset;

  /// Serialized 10-band gains in JSON format.
  final String equalizerBands;

  /// Bass boost gain in dB (0.0 to 12.0).
  final double bassBoost;

  /// Treble boost gain in dB (-12.0 to 12.0).
  final double trebleBoost;

  /// User-saved custom equalizer presets serialized as JSON.
  final String customEqualizerPresets;

  /// Restrict playback off Wi-Fi or in Airplane mode to downloaded tracks only.
  final bool offlineOnlyWhenNoWifi;

  /// Selected duration for how long [offlineOnlyWhenNoWifi] stays enabled.
  final OfflineOnlyDuration offlineOnlyDuration;

  /// UTC epoch milliseconds when [offlineOnlyWhenNoWifi] automatically turns off.
  final int? offlineOnlyExpiresAtMs;

  /// Whether Last.fm scrobbling is enabled.
  final bool lastFmEnabled;

  /// Whether ListenBrainz scrobbling is enabled.
  final bool listenBrainzEnabled;

  /// Whether to scrobble podcast episodes.
  final bool scrobblePodcasts;

  /// Restrict scrobble submissions to Wi-Fi only.
  final bool scrobbleWifiOnly;
  const PlayerSetting({
    required this.id,
    required this.visualizerStyle,
    required this.shuffleEnabled,
    required this.repeatMode,
    required this.themePreference,
    required this.themeScheme,
    this.localeOverride,
    required this.maxConcurrentDownloads,
    required this.resumePlayback,
    required this.crossfade,
    required this.normalizeVolume,
    required this.normalizationLevel,
    required this.density,
    required this.layoutMode,
    required this.orientationLock,
    required this.libraryGrouping,
    required this.hideIncompatibleRemoteFiles,
    required this.crashlyticsEnabled,
    required this.crashlyticsPrompted,
    required this.autoRegenerateMoodPlaylists,
    required this.streamingQuality,
    required this.downloadQuality,
    required this.downloadOverWifiOnly,
    required this.downloadNotificationsEnabled,
    required this.downloadNotificationStyle,
    required this.rssAutoCheckEnabled,
    required this.rssCheckInterval,
    required this.rssNotifyNewEpisodesEnabled,
    required this.rssAutoDownloadNewEpisodesEnabled,
    required this.rssPreferSkipRewindControls,
    required this.deleteCompletedPodcastDownloads,
    required this.autoOffloadDuration,
    required this.downloadStorageLimit,
    required this.equalizerEnabled,
    required this.equalizerPreset,
    required this.equalizerBands,
    required this.bassBoost,
    required this.trebleBoost,
    required this.customEqualizerPresets,
    required this.offlineOnlyWhenNoWifi,
    required this.offlineOnlyDuration,
    this.offlineOnlyExpiresAtMs,
    required this.lastFmEnabled,
    required this.listenBrainzEnabled,
    required this.scrobblePodcasts,
    required this.scrobbleWifiOnly,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['visualizer_style'] = Variable<int>(
        $PlayerSettingsTable.$convertervisualizerStyle.toSql(visualizerStyle),
      );
    }
    map['shuffle_enabled'] = Variable<bool>(shuffleEnabled);
    {
      map['repeat_mode'] = Variable<int>(
        $PlayerSettingsTable.$converterrepeatMode.toSql(repeatMode),
      );
    }
    {
      map['theme_preference'] = Variable<int>(
        $PlayerSettingsTable.$converterthemePreference.toSql(themePreference),
      );
    }
    {
      map['theme_scheme'] = Variable<int>(
        $PlayerSettingsTable.$converterthemeScheme.toSql(themeScheme),
      );
    }
    if (!nullToAbsent || localeOverride != null) {
      map['locale_override'] = Variable<String>(localeOverride);
    }
    map['max_concurrent_downloads'] = Variable<int>(maxConcurrentDownloads);
    map['resume_playback'] = Variable<bool>(resumePlayback);
    map['crossfade'] = Variable<bool>(crossfade);
    map['normalize_volume'] = Variable<bool>(normalizeVolume);
    {
      map['normalization_level'] = Variable<int>(
        $PlayerSettingsTable.$converternormalizationLevel.toSql(
          normalizationLevel,
        ),
      );
    }
    {
      map['density'] = Variable<int>(
        $PlayerSettingsTable.$converterdensity.toSql(density),
      );
    }
    {
      map['layout_mode'] = Variable<int>(
        $PlayerSettingsTable.$converterlayoutMode.toSql(layoutMode),
      );
    }
    {
      map['orientation_lock'] = Variable<int>(
        $PlayerSettingsTable.$converterorientationLock.toSql(orientationLock),
      );
    }
    {
      map['library_grouping'] = Variable<int>(
        $PlayerSettingsTable.$converterlibraryGrouping.toSql(libraryGrouping),
      );
    }
    map['hide_incompatible_remote_files'] = Variable<bool>(
      hideIncompatibleRemoteFiles,
    );
    map['crashlytics_enabled'] = Variable<bool>(crashlyticsEnabled);
    map['crashlytics_prompted'] = Variable<bool>(crashlyticsPrompted);
    map['auto_regenerate_mood_playlists'] = Variable<bool>(
      autoRegenerateMoodPlaylists,
    );
    {
      map['streaming_quality'] = Variable<int>(
        $PlayerSettingsTable.$converterstreamingQuality.toSql(streamingQuality),
      );
    }
    {
      map['download_quality'] = Variable<int>(
        $PlayerSettingsTable.$converterdownloadQuality.toSql(downloadQuality),
      );
    }
    map['download_over_wifi_only'] = Variable<bool>(downloadOverWifiOnly);
    map['download_notifications_enabled'] = Variable<bool>(
      downloadNotificationsEnabled,
    );
    {
      map['download_notification_style'] = Variable<int>(
        $PlayerSettingsTable.$converterdownloadNotificationStyle.toSql(
          downloadNotificationStyle,
        ),
      );
    }
    map['rss_auto_check_enabled'] = Variable<bool>(rssAutoCheckEnabled);
    {
      map['rss_check_interval'] = Variable<int>(
        $PlayerSettingsTable.$converterrssCheckInterval.toSql(rssCheckInterval),
      );
    }
    map['rss_notify_new_episodes_enabled'] = Variable<bool>(
      rssNotifyNewEpisodesEnabled,
    );
    map['rss_auto_download_new_episodes_enabled'] = Variable<bool>(
      rssAutoDownloadNewEpisodesEnabled,
    );
    map['rss_prefer_skip_rewind_controls'] = Variable<bool>(
      rssPreferSkipRewindControls,
    );
    map['delete_completed_podcast_downloads'] = Variable<bool>(
      deleteCompletedPodcastDownloads,
    );
    {
      map['auto_offload_duration'] = Variable<int>(
        $PlayerSettingsTable.$converterautoOffloadDuration.toSql(
          autoOffloadDuration,
        ),
      );
    }
    {
      map['download_storage_limit'] = Variable<int>(
        $PlayerSettingsTable.$converterdownloadStorageLimit.toSql(
          downloadStorageLimit,
        ),
      );
    }
    map['equalizer_enabled'] = Variable<bool>(equalizerEnabled);
    map['equalizer_preset'] = Variable<String>(equalizerPreset);
    map['equalizer_bands'] = Variable<String>(equalizerBands);
    map['bass_boost'] = Variable<double>(bassBoost);
    map['treble_boost'] = Variable<double>(trebleBoost);
    map['custom_equalizer_presets'] = Variable<String>(customEqualizerPresets);
    map['offline_only_when_no_wifi'] = Variable<bool>(offlineOnlyWhenNoWifi);
    {
      map['offline_only_duration'] = Variable<int>(
        $PlayerSettingsTable.$converterofflineOnlyDuration.toSql(
          offlineOnlyDuration,
        ),
      );
    }
    if (!nullToAbsent || offlineOnlyExpiresAtMs != null) {
      map['offline_only_expires_at_ms'] = Variable<int>(offlineOnlyExpiresAtMs);
    }
    map['last_fm_enabled'] = Variable<bool>(lastFmEnabled);
    map['listen_brainz_enabled'] = Variable<bool>(listenBrainzEnabled);
    map['scrobble_podcasts'] = Variable<bool>(scrobblePodcasts);
    map['scrobble_wifi_only'] = Variable<bool>(scrobbleWifiOnly);
    return map;
  }

  PlayerSettingsCompanion toCompanion(bool nullToAbsent) {
    return PlayerSettingsCompanion(
      id: Value(id),
      visualizerStyle: Value(visualizerStyle),
      shuffleEnabled: Value(shuffleEnabled),
      repeatMode: Value(repeatMode),
      themePreference: Value(themePreference),
      themeScheme: Value(themeScheme),
      localeOverride: localeOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(localeOverride),
      maxConcurrentDownloads: Value(maxConcurrentDownloads),
      resumePlayback: Value(resumePlayback),
      crossfade: Value(crossfade),
      normalizeVolume: Value(normalizeVolume),
      normalizationLevel: Value(normalizationLevel),
      density: Value(density),
      layoutMode: Value(layoutMode),
      orientationLock: Value(orientationLock),
      libraryGrouping: Value(libraryGrouping),
      hideIncompatibleRemoteFiles: Value(hideIncompatibleRemoteFiles),
      crashlyticsEnabled: Value(crashlyticsEnabled),
      crashlyticsPrompted: Value(crashlyticsPrompted),
      autoRegenerateMoodPlaylists: Value(autoRegenerateMoodPlaylists),
      streamingQuality: Value(streamingQuality),
      downloadQuality: Value(downloadQuality),
      downloadOverWifiOnly: Value(downloadOverWifiOnly),
      downloadNotificationsEnabled: Value(downloadNotificationsEnabled),
      downloadNotificationStyle: Value(downloadNotificationStyle),
      rssAutoCheckEnabled: Value(rssAutoCheckEnabled),
      rssCheckInterval: Value(rssCheckInterval),
      rssNotifyNewEpisodesEnabled: Value(rssNotifyNewEpisodesEnabled),
      rssAutoDownloadNewEpisodesEnabled: Value(
        rssAutoDownloadNewEpisodesEnabled,
      ),
      rssPreferSkipRewindControls: Value(rssPreferSkipRewindControls),
      deleteCompletedPodcastDownloads: Value(deleteCompletedPodcastDownloads),
      autoOffloadDuration: Value(autoOffloadDuration),
      downloadStorageLimit: Value(downloadStorageLimit),
      equalizerEnabled: Value(equalizerEnabled),
      equalizerPreset: Value(equalizerPreset),
      equalizerBands: Value(equalizerBands),
      bassBoost: Value(bassBoost),
      trebleBoost: Value(trebleBoost),
      customEqualizerPresets: Value(customEqualizerPresets),
      offlineOnlyWhenNoWifi: Value(offlineOnlyWhenNoWifi),
      offlineOnlyDuration: Value(offlineOnlyDuration),
      offlineOnlyExpiresAtMs: offlineOnlyExpiresAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(offlineOnlyExpiresAtMs),
      lastFmEnabled: Value(lastFmEnabled),
      listenBrainzEnabled: Value(listenBrainzEnabled),
      scrobblePodcasts: Value(scrobblePodcasts),
      scrobbleWifiOnly: Value(scrobbleWifiOnly),
    );
  }

  factory PlayerSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerSetting(
      id: serializer.fromJson<String>(json['id']),
      visualizerStyle: $PlayerSettingsTable.$convertervisualizerStyle.fromJson(
        serializer.fromJson<int>(json['visualizerStyle']),
      ),
      shuffleEnabled: serializer.fromJson<bool>(json['shuffleEnabled']),
      repeatMode: $PlayerSettingsTable.$converterrepeatMode.fromJson(
        serializer.fromJson<int>(json['repeatMode']),
      ),
      themePreference: $PlayerSettingsTable.$converterthemePreference.fromJson(
        serializer.fromJson<int>(json['themePreference']),
      ),
      themeScheme: $PlayerSettingsTable.$converterthemeScheme.fromJson(
        serializer.fromJson<int>(json['themeScheme']),
      ),
      localeOverride: serializer.fromJson<String?>(json['localeOverride']),
      maxConcurrentDownloads: serializer.fromJson<int>(
        json['maxConcurrentDownloads'],
      ),
      resumePlayback: serializer.fromJson<bool>(json['resumePlayback']),
      crossfade: serializer.fromJson<bool>(json['crossfade']),
      normalizeVolume: serializer.fromJson<bool>(json['normalizeVolume']),
      normalizationLevel: $PlayerSettingsTable.$converternormalizationLevel
          .fromJson(serializer.fromJson<int>(json['normalizationLevel'])),
      density: $PlayerSettingsTable.$converterdensity.fromJson(
        serializer.fromJson<int>(json['density']),
      ),
      layoutMode: $PlayerSettingsTable.$converterlayoutMode.fromJson(
        serializer.fromJson<int>(json['layoutMode']),
      ),
      orientationLock: $PlayerSettingsTable.$converterorientationLock.fromJson(
        serializer.fromJson<int>(json['orientationLock']),
      ),
      libraryGrouping: $PlayerSettingsTable.$converterlibraryGrouping.fromJson(
        serializer.fromJson<int>(json['libraryGrouping']),
      ),
      hideIncompatibleRemoteFiles: serializer.fromJson<bool>(
        json['hideIncompatibleRemoteFiles'],
      ),
      crashlyticsEnabled: serializer.fromJson<bool>(json['crashlyticsEnabled']),
      crashlyticsPrompted: serializer.fromJson<bool>(
        json['crashlyticsPrompted'],
      ),
      autoRegenerateMoodPlaylists: serializer.fromJson<bool>(
        json['autoRegenerateMoodPlaylists'],
      ),
      streamingQuality: $PlayerSettingsTable.$converterstreamingQuality
          .fromJson(serializer.fromJson<int>(json['streamingQuality'])),
      downloadQuality: $PlayerSettingsTable.$converterdownloadQuality.fromJson(
        serializer.fromJson<int>(json['downloadQuality']),
      ),
      downloadOverWifiOnly: serializer.fromJson<bool>(
        json['downloadOverWifiOnly'],
      ),
      downloadNotificationsEnabled: serializer.fromJson<bool>(
        json['downloadNotificationsEnabled'],
      ),
      downloadNotificationStyle: $PlayerSettingsTable
          .$converterdownloadNotificationStyle
          .fromJson(
            serializer.fromJson<int>(json['downloadNotificationStyle']),
          ),
      rssAutoCheckEnabled: serializer.fromJson<bool>(
        json['rssAutoCheckEnabled'],
      ),
      rssCheckInterval: $PlayerSettingsTable.$converterrssCheckInterval
          .fromJson(serializer.fromJson<int>(json['rssCheckInterval'])),
      rssNotifyNewEpisodesEnabled: serializer.fromJson<bool>(
        json['rssNotifyNewEpisodesEnabled'],
      ),
      rssAutoDownloadNewEpisodesEnabled: serializer.fromJson<bool>(
        json['rssAutoDownloadNewEpisodesEnabled'],
      ),
      rssPreferSkipRewindControls: serializer.fromJson<bool>(
        json['rssPreferSkipRewindControls'],
      ),
      deleteCompletedPodcastDownloads: serializer.fromJson<bool>(
        json['deleteCompletedPodcastDownloads'],
      ),
      autoOffloadDuration: $PlayerSettingsTable.$converterautoOffloadDuration
          .fromJson(serializer.fromJson<int>(json['autoOffloadDuration'])),
      downloadStorageLimit: $PlayerSettingsTable.$converterdownloadStorageLimit
          .fromJson(serializer.fromJson<int>(json['downloadStorageLimit'])),
      equalizerEnabled: serializer.fromJson<bool>(json['equalizerEnabled']),
      equalizerPreset: serializer.fromJson<String>(json['equalizerPreset']),
      equalizerBands: serializer.fromJson<String>(json['equalizerBands']),
      bassBoost: serializer.fromJson<double>(json['bassBoost']),
      trebleBoost: serializer.fromJson<double>(json['trebleBoost']),
      customEqualizerPresets: serializer.fromJson<String>(
        json['customEqualizerPresets'],
      ),
      offlineOnlyWhenNoWifi: serializer.fromJson<bool>(
        json['offlineOnlyWhenNoWifi'],
      ),
      offlineOnlyDuration: $PlayerSettingsTable.$converterofflineOnlyDuration
          .fromJson(serializer.fromJson<int>(json['offlineOnlyDuration'])),
      offlineOnlyExpiresAtMs: serializer.fromJson<int?>(
        json['offlineOnlyExpiresAtMs'],
      ),
      lastFmEnabled: serializer.fromJson<bool>(json['lastFmEnabled']),
      listenBrainzEnabled: serializer.fromJson<bool>(
        json['listenBrainzEnabled'],
      ),
      scrobblePodcasts: serializer.fromJson<bool>(json['scrobblePodcasts']),
      scrobbleWifiOnly: serializer.fromJson<bool>(json['scrobbleWifiOnly']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'visualizerStyle': serializer.toJson<int>(
        $PlayerSettingsTable.$convertervisualizerStyle.toJson(visualizerStyle),
      ),
      'shuffleEnabled': serializer.toJson<bool>(shuffleEnabled),
      'repeatMode': serializer.toJson<int>(
        $PlayerSettingsTable.$converterrepeatMode.toJson(repeatMode),
      ),
      'themePreference': serializer.toJson<int>(
        $PlayerSettingsTable.$converterthemePreference.toJson(themePreference),
      ),
      'themeScheme': serializer.toJson<int>(
        $PlayerSettingsTable.$converterthemeScheme.toJson(themeScheme),
      ),
      'localeOverride': serializer.toJson<String?>(localeOverride),
      'maxConcurrentDownloads': serializer.toJson<int>(maxConcurrentDownloads),
      'resumePlayback': serializer.toJson<bool>(resumePlayback),
      'crossfade': serializer.toJson<bool>(crossfade),
      'normalizeVolume': serializer.toJson<bool>(normalizeVolume),
      'normalizationLevel': serializer.toJson<int>(
        $PlayerSettingsTable.$converternormalizationLevel.toJson(
          normalizationLevel,
        ),
      ),
      'density': serializer.toJson<int>(
        $PlayerSettingsTable.$converterdensity.toJson(density),
      ),
      'layoutMode': serializer.toJson<int>(
        $PlayerSettingsTable.$converterlayoutMode.toJson(layoutMode),
      ),
      'orientationLock': serializer.toJson<int>(
        $PlayerSettingsTable.$converterorientationLock.toJson(orientationLock),
      ),
      'libraryGrouping': serializer.toJson<int>(
        $PlayerSettingsTable.$converterlibraryGrouping.toJson(libraryGrouping),
      ),
      'hideIncompatibleRemoteFiles': serializer.toJson<bool>(
        hideIncompatibleRemoteFiles,
      ),
      'crashlyticsEnabled': serializer.toJson<bool>(crashlyticsEnabled),
      'crashlyticsPrompted': serializer.toJson<bool>(crashlyticsPrompted),
      'autoRegenerateMoodPlaylists': serializer.toJson<bool>(
        autoRegenerateMoodPlaylists,
      ),
      'streamingQuality': serializer.toJson<int>(
        $PlayerSettingsTable.$converterstreamingQuality.toJson(
          streamingQuality,
        ),
      ),
      'downloadQuality': serializer.toJson<int>(
        $PlayerSettingsTable.$converterdownloadQuality.toJson(downloadQuality),
      ),
      'downloadOverWifiOnly': serializer.toJson<bool>(downloadOverWifiOnly),
      'downloadNotificationsEnabled': serializer.toJson<bool>(
        downloadNotificationsEnabled,
      ),
      'downloadNotificationStyle': serializer.toJson<int>(
        $PlayerSettingsTable.$converterdownloadNotificationStyle.toJson(
          downloadNotificationStyle,
        ),
      ),
      'rssAutoCheckEnabled': serializer.toJson<bool>(rssAutoCheckEnabled),
      'rssCheckInterval': serializer.toJson<int>(
        $PlayerSettingsTable.$converterrssCheckInterval.toJson(
          rssCheckInterval,
        ),
      ),
      'rssNotifyNewEpisodesEnabled': serializer.toJson<bool>(
        rssNotifyNewEpisodesEnabled,
      ),
      'rssAutoDownloadNewEpisodesEnabled': serializer.toJson<bool>(
        rssAutoDownloadNewEpisodesEnabled,
      ),
      'rssPreferSkipRewindControls': serializer.toJson<bool>(
        rssPreferSkipRewindControls,
      ),
      'deleteCompletedPodcastDownloads': serializer.toJson<bool>(
        deleteCompletedPodcastDownloads,
      ),
      'autoOffloadDuration': serializer.toJson<int>(
        $PlayerSettingsTable.$converterautoOffloadDuration.toJson(
          autoOffloadDuration,
        ),
      ),
      'downloadStorageLimit': serializer.toJson<int>(
        $PlayerSettingsTable.$converterdownloadStorageLimit.toJson(
          downloadStorageLimit,
        ),
      ),
      'equalizerEnabled': serializer.toJson<bool>(equalizerEnabled),
      'equalizerPreset': serializer.toJson<String>(equalizerPreset),
      'equalizerBands': serializer.toJson<String>(equalizerBands),
      'bassBoost': serializer.toJson<double>(bassBoost),
      'trebleBoost': serializer.toJson<double>(trebleBoost),
      'customEqualizerPresets': serializer.toJson<String>(
        customEqualizerPresets,
      ),
      'offlineOnlyWhenNoWifi': serializer.toJson<bool>(offlineOnlyWhenNoWifi),
      'offlineOnlyDuration': serializer.toJson<int>(
        $PlayerSettingsTable.$converterofflineOnlyDuration.toJson(
          offlineOnlyDuration,
        ),
      ),
      'offlineOnlyExpiresAtMs': serializer.toJson<int?>(offlineOnlyExpiresAtMs),
      'lastFmEnabled': serializer.toJson<bool>(lastFmEnabled),
      'listenBrainzEnabled': serializer.toJson<bool>(listenBrainzEnabled),
      'scrobblePodcasts': serializer.toJson<bool>(scrobblePodcasts),
      'scrobbleWifiOnly': serializer.toJson<bool>(scrobbleWifiOnly),
    };
  }

  PlayerSetting copyWith({
    String? id,
    VisualizerStyle? visualizerStyle,
    bool? shuffleEnabled,
    RepeatMode? repeatMode,
    ThemePreference? themePreference,
    AppThemeScheme? themeScheme,
    Value<String?> localeOverride = const Value.absent(),
    int? maxConcurrentDownloads,
    bool? resumePlayback,
    bool? crossfade,
    bool? normalizeVolume,
    NormalizationLevel? normalizationLevel,
    AppDensity? density,
    LayoutMode? layoutMode,
    OrientationLock? orientationLock,
    LibraryGroupingMode? libraryGrouping,
    bool? hideIncompatibleRemoteFiles,
    bool? crashlyticsEnabled,
    bool? crashlyticsPrompted,
    bool? autoRegenerateMoodPlaylists,
    AudioQuality? streamingQuality,
    AudioQuality? downloadQuality,
    bool? downloadOverWifiOnly,
    bool? downloadNotificationsEnabled,
    DownloadNotificationStyle? downloadNotificationStyle,
    bool? rssAutoCheckEnabled,
    RssCheckInterval? rssCheckInterval,
    bool? rssNotifyNewEpisodesEnabled,
    bool? rssAutoDownloadNewEpisodesEnabled,
    bool? rssPreferSkipRewindControls,
    bool? deleteCompletedPodcastDownloads,
    AutoOffloadDuration? autoOffloadDuration,
    DownloadStorageLimit? downloadStorageLimit,
    bool? equalizerEnabled,
    String? equalizerPreset,
    String? equalizerBands,
    double? bassBoost,
    double? trebleBoost,
    String? customEqualizerPresets,
    bool? offlineOnlyWhenNoWifi,
    OfflineOnlyDuration? offlineOnlyDuration,
    Value<int?> offlineOnlyExpiresAtMs = const Value.absent(),
    bool? lastFmEnabled,
    bool? listenBrainzEnabled,
    bool? scrobblePodcasts,
    bool? scrobbleWifiOnly,
  }) => PlayerSetting(
    id: id ?? this.id,
    visualizerStyle: visualizerStyle ?? this.visualizerStyle,
    shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
    repeatMode: repeatMode ?? this.repeatMode,
    themePreference: themePreference ?? this.themePreference,
    themeScheme: themeScheme ?? this.themeScheme,
    localeOverride: localeOverride.present
        ? localeOverride.value
        : this.localeOverride,
    maxConcurrentDownloads:
        maxConcurrentDownloads ?? this.maxConcurrentDownloads,
    resumePlayback: resumePlayback ?? this.resumePlayback,
    crossfade: crossfade ?? this.crossfade,
    normalizeVolume: normalizeVolume ?? this.normalizeVolume,
    normalizationLevel: normalizationLevel ?? this.normalizationLevel,
    density: density ?? this.density,
    layoutMode: layoutMode ?? this.layoutMode,
    orientationLock: orientationLock ?? this.orientationLock,
    libraryGrouping: libraryGrouping ?? this.libraryGrouping,
    hideIncompatibleRemoteFiles:
        hideIncompatibleRemoteFiles ?? this.hideIncompatibleRemoteFiles,
    crashlyticsEnabled: crashlyticsEnabled ?? this.crashlyticsEnabled,
    crashlyticsPrompted: crashlyticsPrompted ?? this.crashlyticsPrompted,
    autoRegenerateMoodPlaylists:
        autoRegenerateMoodPlaylists ?? this.autoRegenerateMoodPlaylists,
    streamingQuality: streamingQuality ?? this.streamingQuality,
    downloadQuality: downloadQuality ?? this.downloadQuality,
    downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
    downloadNotificationsEnabled:
        downloadNotificationsEnabled ?? this.downloadNotificationsEnabled,
    downloadNotificationStyle:
        downloadNotificationStyle ?? this.downloadNotificationStyle,
    rssAutoCheckEnabled: rssAutoCheckEnabled ?? this.rssAutoCheckEnabled,
    rssCheckInterval: rssCheckInterval ?? this.rssCheckInterval,
    rssNotifyNewEpisodesEnabled:
        rssNotifyNewEpisodesEnabled ?? this.rssNotifyNewEpisodesEnabled,
    rssAutoDownloadNewEpisodesEnabled:
        rssAutoDownloadNewEpisodesEnabled ??
        this.rssAutoDownloadNewEpisodesEnabled,
    rssPreferSkipRewindControls:
        rssPreferSkipRewindControls ?? this.rssPreferSkipRewindControls,
    deleteCompletedPodcastDownloads:
        deleteCompletedPodcastDownloads ?? this.deleteCompletedPodcastDownloads,
    autoOffloadDuration: autoOffloadDuration ?? this.autoOffloadDuration,
    downloadStorageLimit: downloadStorageLimit ?? this.downloadStorageLimit,
    equalizerEnabled: equalizerEnabled ?? this.equalizerEnabled,
    equalizerPreset: equalizerPreset ?? this.equalizerPreset,
    equalizerBands: equalizerBands ?? this.equalizerBands,
    bassBoost: bassBoost ?? this.bassBoost,
    trebleBoost: trebleBoost ?? this.trebleBoost,
    customEqualizerPresets:
        customEqualizerPresets ?? this.customEqualizerPresets,
    offlineOnlyWhenNoWifi: offlineOnlyWhenNoWifi ?? this.offlineOnlyWhenNoWifi,
    offlineOnlyDuration: offlineOnlyDuration ?? this.offlineOnlyDuration,
    offlineOnlyExpiresAtMs: offlineOnlyExpiresAtMs.present
        ? offlineOnlyExpiresAtMs.value
        : this.offlineOnlyExpiresAtMs,
    lastFmEnabled: lastFmEnabled ?? this.lastFmEnabled,
    listenBrainzEnabled: listenBrainzEnabled ?? this.listenBrainzEnabled,
    scrobblePodcasts: scrobblePodcasts ?? this.scrobblePodcasts,
    scrobbleWifiOnly: scrobbleWifiOnly ?? this.scrobbleWifiOnly,
  );
  PlayerSetting copyWithCompanion(PlayerSettingsCompanion data) {
    return PlayerSetting(
      id: data.id.present ? data.id.value : this.id,
      visualizerStyle: data.visualizerStyle.present
          ? data.visualizerStyle.value
          : this.visualizerStyle,
      shuffleEnabled: data.shuffleEnabled.present
          ? data.shuffleEnabled.value
          : this.shuffleEnabled,
      repeatMode: data.repeatMode.present
          ? data.repeatMode.value
          : this.repeatMode,
      themePreference: data.themePreference.present
          ? data.themePreference.value
          : this.themePreference,
      themeScheme: data.themeScheme.present
          ? data.themeScheme.value
          : this.themeScheme,
      localeOverride: data.localeOverride.present
          ? data.localeOverride.value
          : this.localeOverride,
      maxConcurrentDownloads: data.maxConcurrentDownloads.present
          ? data.maxConcurrentDownloads.value
          : this.maxConcurrentDownloads,
      resumePlayback: data.resumePlayback.present
          ? data.resumePlayback.value
          : this.resumePlayback,
      crossfade: data.crossfade.present ? data.crossfade.value : this.crossfade,
      normalizeVolume: data.normalizeVolume.present
          ? data.normalizeVolume.value
          : this.normalizeVolume,
      normalizationLevel: data.normalizationLevel.present
          ? data.normalizationLevel.value
          : this.normalizationLevel,
      density: data.density.present ? data.density.value : this.density,
      layoutMode: data.layoutMode.present
          ? data.layoutMode.value
          : this.layoutMode,
      orientationLock: data.orientationLock.present
          ? data.orientationLock.value
          : this.orientationLock,
      libraryGrouping: data.libraryGrouping.present
          ? data.libraryGrouping.value
          : this.libraryGrouping,
      hideIncompatibleRemoteFiles: data.hideIncompatibleRemoteFiles.present
          ? data.hideIncompatibleRemoteFiles.value
          : this.hideIncompatibleRemoteFiles,
      crashlyticsEnabled: data.crashlyticsEnabled.present
          ? data.crashlyticsEnabled.value
          : this.crashlyticsEnabled,
      crashlyticsPrompted: data.crashlyticsPrompted.present
          ? data.crashlyticsPrompted.value
          : this.crashlyticsPrompted,
      autoRegenerateMoodPlaylists: data.autoRegenerateMoodPlaylists.present
          ? data.autoRegenerateMoodPlaylists.value
          : this.autoRegenerateMoodPlaylists,
      streamingQuality: data.streamingQuality.present
          ? data.streamingQuality.value
          : this.streamingQuality,
      downloadQuality: data.downloadQuality.present
          ? data.downloadQuality.value
          : this.downloadQuality,
      downloadOverWifiOnly: data.downloadOverWifiOnly.present
          ? data.downloadOverWifiOnly.value
          : this.downloadOverWifiOnly,
      downloadNotificationsEnabled: data.downloadNotificationsEnabled.present
          ? data.downloadNotificationsEnabled.value
          : this.downloadNotificationsEnabled,
      downloadNotificationStyle: data.downloadNotificationStyle.present
          ? data.downloadNotificationStyle.value
          : this.downloadNotificationStyle,
      rssAutoCheckEnabled: data.rssAutoCheckEnabled.present
          ? data.rssAutoCheckEnabled.value
          : this.rssAutoCheckEnabled,
      rssCheckInterval: data.rssCheckInterval.present
          ? data.rssCheckInterval.value
          : this.rssCheckInterval,
      rssNotifyNewEpisodesEnabled: data.rssNotifyNewEpisodesEnabled.present
          ? data.rssNotifyNewEpisodesEnabled.value
          : this.rssNotifyNewEpisodesEnabled,
      rssAutoDownloadNewEpisodesEnabled:
          data.rssAutoDownloadNewEpisodesEnabled.present
          ? data.rssAutoDownloadNewEpisodesEnabled.value
          : this.rssAutoDownloadNewEpisodesEnabled,
      rssPreferSkipRewindControls: data.rssPreferSkipRewindControls.present
          ? data.rssPreferSkipRewindControls.value
          : this.rssPreferSkipRewindControls,
      deleteCompletedPodcastDownloads:
          data.deleteCompletedPodcastDownloads.present
          ? data.deleteCompletedPodcastDownloads.value
          : this.deleteCompletedPodcastDownloads,
      autoOffloadDuration: data.autoOffloadDuration.present
          ? data.autoOffloadDuration.value
          : this.autoOffloadDuration,
      downloadStorageLimit: data.downloadStorageLimit.present
          ? data.downloadStorageLimit.value
          : this.downloadStorageLimit,
      equalizerEnabled: data.equalizerEnabled.present
          ? data.equalizerEnabled.value
          : this.equalizerEnabled,
      equalizerPreset: data.equalizerPreset.present
          ? data.equalizerPreset.value
          : this.equalizerPreset,
      equalizerBands: data.equalizerBands.present
          ? data.equalizerBands.value
          : this.equalizerBands,
      bassBoost: data.bassBoost.present ? data.bassBoost.value : this.bassBoost,
      trebleBoost: data.trebleBoost.present
          ? data.trebleBoost.value
          : this.trebleBoost,
      customEqualizerPresets: data.customEqualizerPresets.present
          ? data.customEqualizerPresets.value
          : this.customEqualizerPresets,
      offlineOnlyWhenNoWifi: data.offlineOnlyWhenNoWifi.present
          ? data.offlineOnlyWhenNoWifi.value
          : this.offlineOnlyWhenNoWifi,
      offlineOnlyDuration: data.offlineOnlyDuration.present
          ? data.offlineOnlyDuration.value
          : this.offlineOnlyDuration,
      offlineOnlyExpiresAtMs: data.offlineOnlyExpiresAtMs.present
          ? data.offlineOnlyExpiresAtMs.value
          : this.offlineOnlyExpiresAtMs,
      lastFmEnabled: data.lastFmEnabled.present
          ? data.lastFmEnabled.value
          : this.lastFmEnabled,
      listenBrainzEnabled: data.listenBrainzEnabled.present
          ? data.listenBrainzEnabled.value
          : this.listenBrainzEnabled,
      scrobblePodcasts: data.scrobblePodcasts.present
          ? data.scrobblePodcasts.value
          : this.scrobblePodcasts,
      scrobbleWifiOnly: data.scrobbleWifiOnly.present
          ? data.scrobbleWifiOnly.value
          : this.scrobbleWifiOnly,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerSetting(')
          ..write('id: $id, ')
          ..write('visualizerStyle: $visualizerStyle, ')
          ..write('shuffleEnabled: $shuffleEnabled, ')
          ..write('repeatMode: $repeatMode, ')
          ..write('themePreference: $themePreference, ')
          ..write('themeScheme: $themeScheme, ')
          ..write('localeOverride: $localeOverride, ')
          ..write('maxConcurrentDownloads: $maxConcurrentDownloads, ')
          ..write('resumePlayback: $resumePlayback, ')
          ..write('crossfade: $crossfade, ')
          ..write('normalizeVolume: $normalizeVolume, ')
          ..write('normalizationLevel: $normalizationLevel, ')
          ..write('density: $density, ')
          ..write('layoutMode: $layoutMode, ')
          ..write('orientationLock: $orientationLock, ')
          ..write('libraryGrouping: $libraryGrouping, ')
          ..write('hideIncompatibleRemoteFiles: $hideIncompatibleRemoteFiles, ')
          ..write('crashlyticsEnabled: $crashlyticsEnabled, ')
          ..write('crashlyticsPrompted: $crashlyticsPrompted, ')
          ..write('autoRegenerateMoodPlaylists: $autoRegenerateMoodPlaylists, ')
          ..write('streamingQuality: $streamingQuality, ')
          ..write('downloadQuality: $downloadQuality, ')
          ..write('downloadOverWifiOnly: $downloadOverWifiOnly, ')
          ..write(
            'downloadNotificationsEnabled: $downloadNotificationsEnabled, ',
          )
          ..write('downloadNotificationStyle: $downloadNotificationStyle, ')
          ..write('rssAutoCheckEnabled: $rssAutoCheckEnabled, ')
          ..write('rssCheckInterval: $rssCheckInterval, ')
          ..write('rssNotifyNewEpisodesEnabled: $rssNotifyNewEpisodesEnabled, ')
          ..write(
            'rssAutoDownloadNewEpisodesEnabled: $rssAutoDownloadNewEpisodesEnabled, ',
          )
          ..write('rssPreferSkipRewindControls: $rssPreferSkipRewindControls, ')
          ..write(
            'deleteCompletedPodcastDownloads: $deleteCompletedPodcastDownloads, ',
          )
          ..write('autoOffloadDuration: $autoOffloadDuration, ')
          ..write('downloadStorageLimit: $downloadStorageLimit, ')
          ..write('equalizerEnabled: $equalizerEnabled, ')
          ..write('equalizerPreset: $equalizerPreset, ')
          ..write('equalizerBands: $equalizerBands, ')
          ..write('bassBoost: $bassBoost, ')
          ..write('trebleBoost: $trebleBoost, ')
          ..write('customEqualizerPresets: $customEqualizerPresets, ')
          ..write('offlineOnlyWhenNoWifi: $offlineOnlyWhenNoWifi, ')
          ..write('offlineOnlyDuration: $offlineOnlyDuration, ')
          ..write('offlineOnlyExpiresAtMs: $offlineOnlyExpiresAtMs, ')
          ..write('lastFmEnabled: $lastFmEnabled, ')
          ..write('listenBrainzEnabled: $listenBrainzEnabled, ')
          ..write('scrobblePodcasts: $scrobblePodcasts, ')
          ..write('scrobbleWifiOnly: $scrobbleWifiOnly')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    visualizerStyle,
    shuffleEnabled,
    repeatMode,
    themePreference,
    themeScheme,
    localeOverride,
    maxConcurrentDownloads,
    resumePlayback,
    crossfade,
    normalizeVolume,
    normalizationLevel,
    density,
    layoutMode,
    orientationLock,
    libraryGrouping,
    hideIncompatibleRemoteFiles,
    crashlyticsEnabled,
    crashlyticsPrompted,
    autoRegenerateMoodPlaylists,
    streamingQuality,
    downloadQuality,
    downloadOverWifiOnly,
    downloadNotificationsEnabled,
    downloadNotificationStyle,
    rssAutoCheckEnabled,
    rssCheckInterval,
    rssNotifyNewEpisodesEnabled,
    rssAutoDownloadNewEpisodesEnabled,
    rssPreferSkipRewindControls,
    deleteCompletedPodcastDownloads,
    autoOffloadDuration,
    downloadStorageLimit,
    equalizerEnabled,
    equalizerPreset,
    equalizerBands,
    bassBoost,
    trebleBoost,
    customEqualizerPresets,
    offlineOnlyWhenNoWifi,
    offlineOnlyDuration,
    offlineOnlyExpiresAtMs,
    lastFmEnabled,
    listenBrainzEnabled,
    scrobblePodcasts,
    scrobbleWifiOnly,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerSetting &&
          other.id == this.id &&
          other.visualizerStyle == this.visualizerStyle &&
          other.shuffleEnabled == this.shuffleEnabled &&
          other.repeatMode == this.repeatMode &&
          other.themePreference == this.themePreference &&
          other.themeScheme == this.themeScheme &&
          other.localeOverride == this.localeOverride &&
          other.maxConcurrentDownloads == this.maxConcurrentDownloads &&
          other.resumePlayback == this.resumePlayback &&
          other.crossfade == this.crossfade &&
          other.normalizeVolume == this.normalizeVolume &&
          other.normalizationLevel == this.normalizationLevel &&
          other.density == this.density &&
          other.layoutMode == this.layoutMode &&
          other.orientationLock == this.orientationLock &&
          other.libraryGrouping == this.libraryGrouping &&
          other.hideIncompatibleRemoteFiles ==
              this.hideIncompatibleRemoteFiles &&
          other.crashlyticsEnabled == this.crashlyticsEnabled &&
          other.crashlyticsPrompted == this.crashlyticsPrompted &&
          other.autoRegenerateMoodPlaylists ==
              this.autoRegenerateMoodPlaylists &&
          other.streamingQuality == this.streamingQuality &&
          other.downloadQuality == this.downloadQuality &&
          other.downloadOverWifiOnly == this.downloadOverWifiOnly &&
          other.downloadNotificationsEnabled ==
              this.downloadNotificationsEnabled &&
          other.downloadNotificationStyle == this.downloadNotificationStyle &&
          other.rssAutoCheckEnabled == this.rssAutoCheckEnabled &&
          other.rssCheckInterval == this.rssCheckInterval &&
          other.rssNotifyNewEpisodesEnabled ==
              this.rssNotifyNewEpisodesEnabled &&
          other.rssAutoDownloadNewEpisodesEnabled ==
              this.rssAutoDownloadNewEpisodesEnabled &&
          other.rssPreferSkipRewindControls ==
              this.rssPreferSkipRewindControls &&
          other.deleteCompletedPodcastDownloads ==
              this.deleteCompletedPodcastDownloads &&
          other.autoOffloadDuration == this.autoOffloadDuration &&
          other.downloadStorageLimit == this.downloadStorageLimit &&
          other.equalizerEnabled == this.equalizerEnabled &&
          other.equalizerPreset == this.equalizerPreset &&
          other.equalizerBands == this.equalizerBands &&
          other.bassBoost == this.bassBoost &&
          other.trebleBoost == this.trebleBoost &&
          other.customEqualizerPresets == this.customEqualizerPresets &&
          other.offlineOnlyWhenNoWifi == this.offlineOnlyWhenNoWifi &&
          other.offlineOnlyDuration == this.offlineOnlyDuration &&
          other.offlineOnlyExpiresAtMs == this.offlineOnlyExpiresAtMs &&
          other.lastFmEnabled == this.lastFmEnabled &&
          other.listenBrainzEnabled == this.listenBrainzEnabled &&
          other.scrobblePodcasts == this.scrobblePodcasts &&
          other.scrobbleWifiOnly == this.scrobbleWifiOnly);
}

class PlayerSettingsCompanion extends UpdateCompanion<PlayerSetting> {
  final Value<String> id;
  final Value<VisualizerStyle> visualizerStyle;
  final Value<bool> shuffleEnabled;
  final Value<RepeatMode> repeatMode;
  final Value<ThemePreference> themePreference;
  final Value<AppThemeScheme> themeScheme;
  final Value<String?> localeOverride;
  final Value<int> maxConcurrentDownloads;
  final Value<bool> resumePlayback;
  final Value<bool> crossfade;
  final Value<bool> normalizeVolume;
  final Value<NormalizationLevel> normalizationLevel;
  final Value<AppDensity> density;
  final Value<LayoutMode> layoutMode;
  final Value<OrientationLock> orientationLock;
  final Value<LibraryGroupingMode> libraryGrouping;
  final Value<bool> hideIncompatibleRemoteFiles;
  final Value<bool> crashlyticsEnabled;
  final Value<bool> crashlyticsPrompted;
  final Value<bool> autoRegenerateMoodPlaylists;
  final Value<AudioQuality> streamingQuality;
  final Value<AudioQuality> downloadQuality;
  final Value<bool> downloadOverWifiOnly;
  final Value<bool> downloadNotificationsEnabled;
  final Value<DownloadNotificationStyle> downloadNotificationStyle;
  final Value<bool> rssAutoCheckEnabled;
  final Value<RssCheckInterval> rssCheckInterval;
  final Value<bool> rssNotifyNewEpisodesEnabled;
  final Value<bool> rssAutoDownloadNewEpisodesEnabled;
  final Value<bool> rssPreferSkipRewindControls;
  final Value<bool> deleteCompletedPodcastDownloads;
  final Value<AutoOffloadDuration> autoOffloadDuration;
  final Value<DownloadStorageLimit> downloadStorageLimit;
  final Value<bool> equalizerEnabled;
  final Value<String> equalizerPreset;
  final Value<String> equalizerBands;
  final Value<double> bassBoost;
  final Value<double> trebleBoost;
  final Value<String> customEqualizerPresets;
  final Value<bool> offlineOnlyWhenNoWifi;
  final Value<OfflineOnlyDuration> offlineOnlyDuration;
  final Value<int?> offlineOnlyExpiresAtMs;
  final Value<bool> lastFmEnabled;
  final Value<bool> listenBrainzEnabled;
  final Value<bool> scrobblePodcasts;
  final Value<bool> scrobbleWifiOnly;
  final Value<int> rowid;
  const PlayerSettingsCompanion({
    this.id = const Value.absent(),
    this.visualizerStyle = const Value.absent(),
    this.shuffleEnabled = const Value.absent(),
    this.repeatMode = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.themeScheme = const Value.absent(),
    this.localeOverride = const Value.absent(),
    this.maxConcurrentDownloads = const Value.absent(),
    this.resumePlayback = const Value.absent(),
    this.crossfade = const Value.absent(),
    this.normalizeVolume = const Value.absent(),
    this.normalizationLevel = const Value.absent(),
    this.density = const Value.absent(),
    this.layoutMode = const Value.absent(),
    this.orientationLock = const Value.absent(),
    this.libraryGrouping = const Value.absent(),
    this.hideIncompatibleRemoteFiles = const Value.absent(),
    this.crashlyticsEnabled = const Value.absent(),
    this.crashlyticsPrompted = const Value.absent(),
    this.autoRegenerateMoodPlaylists = const Value.absent(),
    this.streamingQuality = const Value.absent(),
    this.downloadQuality = const Value.absent(),
    this.downloadOverWifiOnly = const Value.absent(),
    this.downloadNotificationsEnabled = const Value.absent(),
    this.downloadNotificationStyle = const Value.absent(),
    this.rssAutoCheckEnabled = const Value.absent(),
    this.rssCheckInterval = const Value.absent(),
    this.rssNotifyNewEpisodesEnabled = const Value.absent(),
    this.rssAutoDownloadNewEpisodesEnabled = const Value.absent(),
    this.rssPreferSkipRewindControls = const Value.absent(),
    this.deleteCompletedPodcastDownloads = const Value.absent(),
    this.autoOffloadDuration = const Value.absent(),
    this.downloadStorageLimit = const Value.absent(),
    this.equalizerEnabled = const Value.absent(),
    this.equalizerPreset = const Value.absent(),
    this.equalizerBands = const Value.absent(),
    this.bassBoost = const Value.absent(),
    this.trebleBoost = const Value.absent(),
    this.customEqualizerPresets = const Value.absent(),
    this.offlineOnlyWhenNoWifi = const Value.absent(),
    this.offlineOnlyDuration = const Value.absent(),
    this.offlineOnlyExpiresAtMs = const Value.absent(),
    this.lastFmEnabled = const Value.absent(),
    this.listenBrainzEnabled = const Value.absent(),
    this.scrobblePodcasts = const Value.absent(),
    this.scrobbleWifiOnly = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayerSettingsCompanion.insert({
    required String id,
    this.visualizerStyle = const Value.absent(),
    this.shuffleEnabled = const Value.absent(),
    this.repeatMode = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.themeScheme = const Value.absent(),
    this.localeOverride = const Value.absent(),
    this.maxConcurrentDownloads = const Value.absent(),
    this.resumePlayback = const Value.absent(),
    this.crossfade = const Value.absent(),
    this.normalizeVolume = const Value.absent(),
    this.normalizationLevel = const Value.absent(),
    this.density = const Value.absent(),
    this.layoutMode = const Value.absent(),
    this.orientationLock = const Value.absent(),
    this.libraryGrouping = const Value.absent(),
    this.hideIncompatibleRemoteFiles = const Value.absent(),
    this.crashlyticsEnabled = const Value.absent(),
    this.crashlyticsPrompted = const Value.absent(),
    this.autoRegenerateMoodPlaylists = const Value.absent(),
    this.streamingQuality = const Value.absent(),
    this.downloadQuality = const Value.absent(),
    this.downloadOverWifiOnly = const Value.absent(),
    this.downloadNotificationsEnabled = const Value.absent(),
    this.downloadNotificationStyle = const Value.absent(),
    this.rssAutoCheckEnabled = const Value.absent(),
    this.rssCheckInterval = const Value.absent(),
    this.rssNotifyNewEpisodesEnabled = const Value.absent(),
    this.rssAutoDownloadNewEpisodesEnabled = const Value.absent(),
    this.rssPreferSkipRewindControls = const Value.absent(),
    this.deleteCompletedPodcastDownloads = const Value.absent(),
    this.autoOffloadDuration = const Value.absent(),
    this.downloadStorageLimit = const Value.absent(),
    this.equalizerEnabled = const Value.absent(),
    this.equalizerPreset = const Value.absent(),
    this.equalizerBands = const Value.absent(),
    this.bassBoost = const Value.absent(),
    this.trebleBoost = const Value.absent(),
    this.customEqualizerPresets = const Value.absent(),
    this.offlineOnlyWhenNoWifi = const Value.absent(),
    this.offlineOnlyDuration = const Value.absent(),
    this.offlineOnlyExpiresAtMs = const Value.absent(),
    this.lastFmEnabled = const Value.absent(),
    this.listenBrainzEnabled = const Value.absent(),
    this.scrobblePodcasts = const Value.absent(),
    this.scrobbleWifiOnly = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<PlayerSetting> custom({
    Expression<String>? id,
    Expression<int>? visualizerStyle,
    Expression<bool>? shuffleEnabled,
    Expression<int>? repeatMode,
    Expression<int>? themePreference,
    Expression<int>? themeScheme,
    Expression<String>? localeOverride,
    Expression<int>? maxConcurrentDownloads,
    Expression<bool>? resumePlayback,
    Expression<bool>? crossfade,
    Expression<bool>? normalizeVolume,
    Expression<int>? normalizationLevel,
    Expression<int>? density,
    Expression<int>? layoutMode,
    Expression<int>? orientationLock,
    Expression<int>? libraryGrouping,
    Expression<bool>? hideIncompatibleRemoteFiles,
    Expression<bool>? crashlyticsEnabled,
    Expression<bool>? crashlyticsPrompted,
    Expression<bool>? autoRegenerateMoodPlaylists,
    Expression<int>? streamingQuality,
    Expression<int>? downloadQuality,
    Expression<bool>? downloadOverWifiOnly,
    Expression<bool>? downloadNotificationsEnabled,
    Expression<int>? downloadNotificationStyle,
    Expression<bool>? rssAutoCheckEnabled,
    Expression<int>? rssCheckInterval,
    Expression<bool>? rssNotifyNewEpisodesEnabled,
    Expression<bool>? rssAutoDownloadNewEpisodesEnabled,
    Expression<bool>? rssPreferSkipRewindControls,
    Expression<bool>? deleteCompletedPodcastDownloads,
    Expression<int>? autoOffloadDuration,
    Expression<int>? downloadStorageLimit,
    Expression<bool>? equalizerEnabled,
    Expression<String>? equalizerPreset,
    Expression<String>? equalizerBands,
    Expression<double>? bassBoost,
    Expression<double>? trebleBoost,
    Expression<String>? customEqualizerPresets,
    Expression<bool>? offlineOnlyWhenNoWifi,
    Expression<int>? offlineOnlyDuration,
    Expression<int>? offlineOnlyExpiresAtMs,
    Expression<bool>? lastFmEnabled,
    Expression<bool>? listenBrainzEnabled,
    Expression<bool>? scrobblePodcasts,
    Expression<bool>? scrobbleWifiOnly,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (visualizerStyle != null) 'visualizer_style': visualizerStyle,
      if (shuffleEnabled != null) 'shuffle_enabled': shuffleEnabled,
      if (repeatMode != null) 'repeat_mode': repeatMode,
      if (themePreference != null) 'theme_preference': themePreference,
      if (themeScheme != null) 'theme_scheme': themeScheme,
      if (localeOverride != null) 'locale_override': localeOverride,
      if (maxConcurrentDownloads != null)
        'max_concurrent_downloads': maxConcurrentDownloads,
      if (resumePlayback != null) 'resume_playback': resumePlayback,
      if (crossfade != null) 'crossfade': crossfade,
      if (normalizeVolume != null) 'normalize_volume': normalizeVolume,
      if (normalizationLevel != null) 'normalization_level': normalizationLevel,
      if (density != null) 'density': density,
      if (layoutMode != null) 'layout_mode': layoutMode,
      if (orientationLock != null) 'orientation_lock': orientationLock,
      if (libraryGrouping != null) 'library_grouping': libraryGrouping,
      if (hideIncompatibleRemoteFiles != null)
        'hide_incompatible_remote_files': hideIncompatibleRemoteFiles,
      if (crashlyticsEnabled != null) 'crashlytics_enabled': crashlyticsEnabled,
      if (crashlyticsPrompted != null)
        'crashlytics_prompted': crashlyticsPrompted,
      if (autoRegenerateMoodPlaylists != null)
        'auto_regenerate_mood_playlists': autoRegenerateMoodPlaylists,
      if (streamingQuality != null) 'streaming_quality': streamingQuality,
      if (downloadQuality != null) 'download_quality': downloadQuality,
      if (downloadOverWifiOnly != null)
        'download_over_wifi_only': downloadOverWifiOnly,
      if (downloadNotificationsEnabled != null)
        'download_notifications_enabled': downloadNotificationsEnabled,
      if (downloadNotificationStyle != null)
        'download_notification_style': downloadNotificationStyle,
      if (rssAutoCheckEnabled != null)
        'rss_auto_check_enabled': rssAutoCheckEnabled,
      if (rssCheckInterval != null) 'rss_check_interval': rssCheckInterval,
      if (rssNotifyNewEpisodesEnabled != null)
        'rss_notify_new_episodes_enabled': rssNotifyNewEpisodesEnabled,
      if (rssAutoDownloadNewEpisodesEnabled != null)
        'rss_auto_download_new_episodes_enabled':
            rssAutoDownloadNewEpisodesEnabled,
      if (rssPreferSkipRewindControls != null)
        'rss_prefer_skip_rewind_controls': rssPreferSkipRewindControls,
      if (deleteCompletedPodcastDownloads != null)
        'delete_completed_podcast_downloads': deleteCompletedPodcastDownloads,
      if (autoOffloadDuration != null)
        'auto_offload_duration': autoOffloadDuration,
      if (downloadStorageLimit != null)
        'download_storage_limit': downloadStorageLimit,
      if (equalizerEnabled != null) 'equalizer_enabled': equalizerEnabled,
      if (equalizerPreset != null) 'equalizer_preset': equalizerPreset,
      if (equalizerBands != null) 'equalizer_bands': equalizerBands,
      if (bassBoost != null) 'bass_boost': bassBoost,
      if (trebleBoost != null) 'treble_boost': trebleBoost,
      if (customEqualizerPresets != null)
        'custom_equalizer_presets': customEqualizerPresets,
      if (offlineOnlyWhenNoWifi != null)
        'offline_only_when_no_wifi': offlineOnlyWhenNoWifi,
      if (offlineOnlyDuration != null)
        'offline_only_duration': offlineOnlyDuration,
      if (offlineOnlyExpiresAtMs != null)
        'offline_only_expires_at_ms': offlineOnlyExpiresAtMs,
      if (lastFmEnabled != null) 'last_fm_enabled': lastFmEnabled,
      if (listenBrainzEnabled != null)
        'listen_brainz_enabled': listenBrainzEnabled,
      if (scrobblePodcasts != null) 'scrobble_podcasts': scrobblePodcasts,
      if (scrobbleWifiOnly != null) 'scrobble_wifi_only': scrobbleWifiOnly,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayerSettingsCompanion copyWith({
    Value<String>? id,
    Value<VisualizerStyle>? visualizerStyle,
    Value<bool>? shuffleEnabled,
    Value<RepeatMode>? repeatMode,
    Value<ThemePreference>? themePreference,
    Value<AppThemeScheme>? themeScheme,
    Value<String?>? localeOverride,
    Value<int>? maxConcurrentDownloads,
    Value<bool>? resumePlayback,
    Value<bool>? crossfade,
    Value<bool>? normalizeVolume,
    Value<NormalizationLevel>? normalizationLevel,
    Value<AppDensity>? density,
    Value<LayoutMode>? layoutMode,
    Value<OrientationLock>? orientationLock,
    Value<LibraryGroupingMode>? libraryGrouping,
    Value<bool>? hideIncompatibleRemoteFiles,
    Value<bool>? crashlyticsEnabled,
    Value<bool>? crashlyticsPrompted,
    Value<bool>? autoRegenerateMoodPlaylists,
    Value<AudioQuality>? streamingQuality,
    Value<AudioQuality>? downloadQuality,
    Value<bool>? downloadOverWifiOnly,
    Value<bool>? downloadNotificationsEnabled,
    Value<DownloadNotificationStyle>? downloadNotificationStyle,
    Value<bool>? rssAutoCheckEnabled,
    Value<RssCheckInterval>? rssCheckInterval,
    Value<bool>? rssNotifyNewEpisodesEnabled,
    Value<bool>? rssAutoDownloadNewEpisodesEnabled,
    Value<bool>? rssPreferSkipRewindControls,
    Value<bool>? deleteCompletedPodcastDownloads,
    Value<AutoOffloadDuration>? autoOffloadDuration,
    Value<DownloadStorageLimit>? downloadStorageLimit,
    Value<bool>? equalizerEnabled,
    Value<String>? equalizerPreset,
    Value<String>? equalizerBands,
    Value<double>? bassBoost,
    Value<double>? trebleBoost,
    Value<String>? customEqualizerPresets,
    Value<bool>? offlineOnlyWhenNoWifi,
    Value<OfflineOnlyDuration>? offlineOnlyDuration,
    Value<int?>? offlineOnlyExpiresAtMs,
    Value<bool>? lastFmEnabled,
    Value<bool>? listenBrainzEnabled,
    Value<bool>? scrobblePodcasts,
    Value<bool>? scrobbleWifiOnly,
    Value<int>? rowid,
  }) {
    return PlayerSettingsCompanion(
      id: id ?? this.id,
      visualizerStyle: visualizerStyle ?? this.visualizerStyle,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      themePreference: themePreference ?? this.themePreference,
      themeScheme: themeScheme ?? this.themeScheme,
      localeOverride: localeOverride ?? this.localeOverride,
      maxConcurrentDownloads:
          maxConcurrentDownloads ?? this.maxConcurrentDownloads,
      resumePlayback: resumePlayback ?? this.resumePlayback,
      crossfade: crossfade ?? this.crossfade,
      normalizeVolume: normalizeVolume ?? this.normalizeVolume,
      normalizationLevel: normalizationLevel ?? this.normalizationLevel,
      density: density ?? this.density,
      layoutMode: layoutMode ?? this.layoutMode,
      orientationLock: orientationLock ?? this.orientationLock,
      libraryGrouping: libraryGrouping ?? this.libraryGrouping,
      hideIncompatibleRemoteFiles:
          hideIncompatibleRemoteFiles ?? this.hideIncompatibleRemoteFiles,
      crashlyticsEnabled: crashlyticsEnabled ?? this.crashlyticsEnabled,
      crashlyticsPrompted: crashlyticsPrompted ?? this.crashlyticsPrompted,
      autoRegenerateMoodPlaylists:
          autoRegenerateMoodPlaylists ?? this.autoRegenerateMoodPlaylists,
      streamingQuality: streamingQuality ?? this.streamingQuality,
      downloadQuality: downloadQuality ?? this.downloadQuality,
      downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
      downloadNotificationsEnabled:
          downloadNotificationsEnabled ?? this.downloadNotificationsEnabled,
      downloadNotificationStyle:
          downloadNotificationStyle ?? this.downloadNotificationStyle,
      rssAutoCheckEnabled: rssAutoCheckEnabled ?? this.rssAutoCheckEnabled,
      rssCheckInterval: rssCheckInterval ?? this.rssCheckInterval,
      rssNotifyNewEpisodesEnabled:
          rssNotifyNewEpisodesEnabled ?? this.rssNotifyNewEpisodesEnabled,
      rssAutoDownloadNewEpisodesEnabled:
          rssAutoDownloadNewEpisodesEnabled ??
          this.rssAutoDownloadNewEpisodesEnabled,
      rssPreferSkipRewindControls:
          rssPreferSkipRewindControls ?? this.rssPreferSkipRewindControls,
      deleteCompletedPodcastDownloads:
          deleteCompletedPodcastDownloads ??
          this.deleteCompletedPodcastDownloads,
      autoOffloadDuration: autoOffloadDuration ?? this.autoOffloadDuration,
      downloadStorageLimit: downloadStorageLimit ?? this.downloadStorageLimit,
      equalizerEnabled: equalizerEnabled ?? this.equalizerEnabled,
      equalizerPreset: equalizerPreset ?? this.equalizerPreset,
      equalizerBands: equalizerBands ?? this.equalizerBands,
      bassBoost: bassBoost ?? this.bassBoost,
      trebleBoost: trebleBoost ?? this.trebleBoost,
      customEqualizerPresets:
          customEqualizerPresets ?? this.customEqualizerPresets,
      offlineOnlyWhenNoWifi:
          offlineOnlyWhenNoWifi ?? this.offlineOnlyWhenNoWifi,
      offlineOnlyDuration: offlineOnlyDuration ?? this.offlineOnlyDuration,
      offlineOnlyExpiresAtMs:
          offlineOnlyExpiresAtMs ?? this.offlineOnlyExpiresAtMs,
      lastFmEnabled: lastFmEnabled ?? this.lastFmEnabled,
      listenBrainzEnabled: listenBrainzEnabled ?? this.listenBrainzEnabled,
      scrobblePodcasts: scrobblePodcasts ?? this.scrobblePodcasts,
      scrobbleWifiOnly: scrobbleWifiOnly ?? this.scrobbleWifiOnly,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (visualizerStyle.present) {
      map['visualizer_style'] = Variable<int>(
        $PlayerSettingsTable.$convertervisualizerStyle.toSql(
          visualizerStyle.value,
        ),
      );
    }
    if (shuffleEnabled.present) {
      map['shuffle_enabled'] = Variable<bool>(shuffleEnabled.value);
    }
    if (repeatMode.present) {
      map['repeat_mode'] = Variable<int>(
        $PlayerSettingsTable.$converterrepeatMode.toSql(repeatMode.value),
      );
    }
    if (themePreference.present) {
      map['theme_preference'] = Variable<int>(
        $PlayerSettingsTable.$converterthemePreference.toSql(
          themePreference.value,
        ),
      );
    }
    if (themeScheme.present) {
      map['theme_scheme'] = Variable<int>(
        $PlayerSettingsTable.$converterthemeScheme.toSql(themeScheme.value),
      );
    }
    if (localeOverride.present) {
      map['locale_override'] = Variable<String>(localeOverride.value);
    }
    if (maxConcurrentDownloads.present) {
      map['max_concurrent_downloads'] = Variable<int>(
        maxConcurrentDownloads.value,
      );
    }
    if (resumePlayback.present) {
      map['resume_playback'] = Variable<bool>(resumePlayback.value);
    }
    if (crossfade.present) {
      map['crossfade'] = Variable<bool>(crossfade.value);
    }
    if (normalizeVolume.present) {
      map['normalize_volume'] = Variable<bool>(normalizeVolume.value);
    }
    if (normalizationLevel.present) {
      map['normalization_level'] = Variable<int>(
        $PlayerSettingsTable.$converternormalizationLevel.toSql(
          normalizationLevel.value,
        ),
      );
    }
    if (density.present) {
      map['density'] = Variable<int>(
        $PlayerSettingsTable.$converterdensity.toSql(density.value),
      );
    }
    if (layoutMode.present) {
      map['layout_mode'] = Variable<int>(
        $PlayerSettingsTable.$converterlayoutMode.toSql(layoutMode.value),
      );
    }
    if (orientationLock.present) {
      map['orientation_lock'] = Variable<int>(
        $PlayerSettingsTable.$converterorientationLock.toSql(
          orientationLock.value,
        ),
      );
    }
    if (libraryGrouping.present) {
      map['library_grouping'] = Variable<int>(
        $PlayerSettingsTable.$converterlibraryGrouping.toSql(
          libraryGrouping.value,
        ),
      );
    }
    if (hideIncompatibleRemoteFiles.present) {
      map['hide_incompatible_remote_files'] = Variable<bool>(
        hideIncompatibleRemoteFiles.value,
      );
    }
    if (crashlyticsEnabled.present) {
      map['crashlytics_enabled'] = Variable<bool>(crashlyticsEnabled.value);
    }
    if (crashlyticsPrompted.present) {
      map['crashlytics_prompted'] = Variable<bool>(crashlyticsPrompted.value);
    }
    if (autoRegenerateMoodPlaylists.present) {
      map['auto_regenerate_mood_playlists'] = Variable<bool>(
        autoRegenerateMoodPlaylists.value,
      );
    }
    if (streamingQuality.present) {
      map['streaming_quality'] = Variable<int>(
        $PlayerSettingsTable.$converterstreamingQuality.toSql(
          streamingQuality.value,
        ),
      );
    }
    if (downloadQuality.present) {
      map['download_quality'] = Variable<int>(
        $PlayerSettingsTable.$converterdownloadQuality.toSql(
          downloadQuality.value,
        ),
      );
    }
    if (downloadOverWifiOnly.present) {
      map['download_over_wifi_only'] = Variable<bool>(
        downloadOverWifiOnly.value,
      );
    }
    if (downloadNotificationsEnabled.present) {
      map['download_notifications_enabled'] = Variable<bool>(
        downloadNotificationsEnabled.value,
      );
    }
    if (downloadNotificationStyle.present) {
      map['download_notification_style'] = Variable<int>(
        $PlayerSettingsTable.$converterdownloadNotificationStyle.toSql(
          downloadNotificationStyle.value,
        ),
      );
    }
    if (rssAutoCheckEnabled.present) {
      map['rss_auto_check_enabled'] = Variable<bool>(rssAutoCheckEnabled.value);
    }
    if (rssCheckInterval.present) {
      map['rss_check_interval'] = Variable<int>(
        $PlayerSettingsTable.$converterrssCheckInterval.toSql(
          rssCheckInterval.value,
        ),
      );
    }
    if (rssNotifyNewEpisodesEnabled.present) {
      map['rss_notify_new_episodes_enabled'] = Variable<bool>(
        rssNotifyNewEpisodesEnabled.value,
      );
    }
    if (rssAutoDownloadNewEpisodesEnabled.present) {
      map['rss_auto_download_new_episodes_enabled'] = Variable<bool>(
        rssAutoDownloadNewEpisodesEnabled.value,
      );
    }
    if (rssPreferSkipRewindControls.present) {
      map['rss_prefer_skip_rewind_controls'] = Variable<bool>(
        rssPreferSkipRewindControls.value,
      );
    }
    if (deleteCompletedPodcastDownloads.present) {
      map['delete_completed_podcast_downloads'] = Variable<bool>(
        deleteCompletedPodcastDownloads.value,
      );
    }
    if (autoOffloadDuration.present) {
      map['auto_offload_duration'] = Variable<int>(
        $PlayerSettingsTable.$converterautoOffloadDuration.toSql(
          autoOffloadDuration.value,
        ),
      );
    }
    if (downloadStorageLimit.present) {
      map['download_storage_limit'] = Variable<int>(
        $PlayerSettingsTable.$converterdownloadStorageLimit.toSql(
          downloadStorageLimit.value,
        ),
      );
    }
    if (equalizerEnabled.present) {
      map['equalizer_enabled'] = Variable<bool>(equalizerEnabled.value);
    }
    if (equalizerPreset.present) {
      map['equalizer_preset'] = Variable<String>(equalizerPreset.value);
    }
    if (equalizerBands.present) {
      map['equalizer_bands'] = Variable<String>(equalizerBands.value);
    }
    if (bassBoost.present) {
      map['bass_boost'] = Variable<double>(bassBoost.value);
    }
    if (trebleBoost.present) {
      map['treble_boost'] = Variable<double>(trebleBoost.value);
    }
    if (customEqualizerPresets.present) {
      map['custom_equalizer_presets'] = Variable<String>(
        customEqualizerPresets.value,
      );
    }
    if (offlineOnlyWhenNoWifi.present) {
      map['offline_only_when_no_wifi'] = Variable<bool>(
        offlineOnlyWhenNoWifi.value,
      );
    }
    if (offlineOnlyDuration.present) {
      map['offline_only_duration'] = Variable<int>(
        $PlayerSettingsTable.$converterofflineOnlyDuration.toSql(
          offlineOnlyDuration.value,
        ),
      );
    }
    if (offlineOnlyExpiresAtMs.present) {
      map['offline_only_expires_at_ms'] = Variable<int>(
        offlineOnlyExpiresAtMs.value,
      );
    }
    if (lastFmEnabled.present) {
      map['last_fm_enabled'] = Variable<bool>(lastFmEnabled.value);
    }
    if (listenBrainzEnabled.present) {
      map['listen_brainz_enabled'] = Variable<bool>(listenBrainzEnabled.value);
    }
    if (scrobblePodcasts.present) {
      map['scrobble_podcasts'] = Variable<bool>(scrobblePodcasts.value);
    }
    if (scrobbleWifiOnly.present) {
      map['scrobble_wifi_only'] = Variable<bool>(scrobbleWifiOnly.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerSettingsCompanion(')
          ..write('id: $id, ')
          ..write('visualizerStyle: $visualizerStyle, ')
          ..write('shuffleEnabled: $shuffleEnabled, ')
          ..write('repeatMode: $repeatMode, ')
          ..write('themePreference: $themePreference, ')
          ..write('themeScheme: $themeScheme, ')
          ..write('localeOverride: $localeOverride, ')
          ..write('maxConcurrentDownloads: $maxConcurrentDownloads, ')
          ..write('resumePlayback: $resumePlayback, ')
          ..write('crossfade: $crossfade, ')
          ..write('normalizeVolume: $normalizeVolume, ')
          ..write('normalizationLevel: $normalizationLevel, ')
          ..write('density: $density, ')
          ..write('layoutMode: $layoutMode, ')
          ..write('orientationLock: $orientationLock, ')
          ..write('libraryGrouping: $libraryGrouping, ')
          ..write('hideIncompatibleRemoteFiles: $hideIncompatibleRemoteFiles, ')
          ..write('crashlyticsEnabled: $crashlyticsEnabled, ')
          ..write('crashlyticsPrompted: $crashlyticsPrompted, ')
          ..write('autoRegenerateMoodPlaylists: $autoRegenerateMoodPlaylists, ')
          ..write('streamingQuality: $streamingQuality, ')
          ..write('downloadQuality: $downloadQuality, ')
          ..write('downloadOverWifiOnly: $downloadOverWifiOnly, ')
          ..write(
            'downloadNotificationsEnabled: $downloadNotificationsEnabled, ',
          )
          ..write('downloadNotificationStyle: $downloadNotificationStyle, ')
          ..write('rssAutoCheckEnabled: $rssAutoCheckEnabled, ')
          ..write('rssCheckInterval: $rssCheckInterval, ')
          ..write('rssNotifyNewEpisodesEnabled: $rssNotifyNewEpisodesEnabled, ')
          ..write(
            'rssAutoDownloadNewEpisodesEnabled: $rssAutoDownloadNewEpisodesEnabled, ',
          )
          ..write('rssPreferSkipRewindControls: $rssPreferSkipRewindControls, ')
          ..write(
            'deleteCompletedPodcastDownloads: $deleteCompletedPodcastDownloads, ',
          )
          ..write('autoOffloadDuration: $autoOffloadDuration, ')
          ..write('downloadStorageLimit: $downloadStorageLimit, ')
          ..write('equalizerEnabled: $equalizerEnabled, ')
          ..write('equalizerPreset: $equalizerPreset, ')
          ..write('equalizerBands: $equalizerBands, ')
          ..write('bassBoost: $bassBoost, ')
          ..write('trebleBoost: $trebleBoost, ')
          ..write('customEqualizerPresets: $customEqualizerPresets, ')
          ..write('offlineOnlyWhenNoWifi: $offlineOnlyWhenNoWifi, ')
          ..write('offlineOnlyDuration: $offlineOnlyDuration, ')
          ..write('offlineOnlyExpiresAtMs: $offlineOnlyExpiresAtMs, ')
          ..write('lastFmEnabled: $lastFmEnabled, ')
          ..write('listenBrainzEnabled: $listenBrainzEnabled, ')
          ..write('scrobblePodcasts: $scrobblePodcasts, ')
          ..write('scrobbleWifiOnly: $scrobbleWifiOnly, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtistMetadataTable extends ArtistMetadata
    with TableInfo<$ArtistMetadataTable, ArtistMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtistMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artistNameMeta = const VerificationMeta(
    'artistName',
  );
  @override
  late final GeneratedColumn<String> artistName = GeneratedColumn<String>(
    'artist_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkUrlMeta = const VerificationMeta(
    'linkUrl',
  );
  @override
  late final GeneratedColumn<String> linkUrl = GeneratedColumn<String>(
    'link_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [artistName, linkUrl, bio];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artist_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtistMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('artist_name')) {
      context.handle(
        _artistNameMeta,
        artistName.isAcceptableOrUnknown(data['artist_name']!, _artistNameMeta),
      );
    } else if (isInserting) {
      context.missing(_artistNameMeta);
    }
    if (data.containsKey('link_url')) {
      context.handle(
        _linkUrlMeta,
        linkUrl.isAcceptableOrUnknown(data['link_url']!, _linkUrlMeta),
      );
    }
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artistName};
  @override
  ArtistMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtistMetadataData(
      artistName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_name'],
      )!,
      linkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_url'],
      ),
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      ),
    );
  }

  @override
  $ArtistMetadataTable createAlias(String alias) {
    return $ArtistMetadataTable(attachedDatabase, alias);
  }
}

class ArtistMetadataData extends DataClass
    implements Insertable<ArtistMetadataData> {
  /// Artist name (unique key).
  final String artistName;

  /// URL.
  final String? linkUrl;

  /// Scraping retrieved bio text.
  final String? bio;
  const ArtistMetadataData({required this.artistName, this.linkUrl, this.bio});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['artist_name'] = Variable<String>(artistName);
    if (!nullToAbsent || linkUrl != null) {
      map['link_url'] = Variable<String>(linkUrl);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    return map;
  }

  ArtistMetadataCompanion toCompanion(bool nullToAbsent) {
    return ArtistMetadataCompanion(
      artistName: Value(artistName),
      linkUrl: linkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(linkUrl),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
    );
  }

  factory ArtistMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtistMetadataData(
      artistName: serializer.fromJson<String>(json['artistName']),
      linkUrl: serializer.fromJson<String?>(json['linkUrl']),
      bio: serializer.fromJson<String?>(json['bio']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'artistName': serializer.toJson<String>(artistName),
      'linkUrl': serializer.toJson<String?>(linkUrl),
      'bio': serializer.toJson<String?>(bio),
    };
  }

  ArtistMetadataData copyWith({
    String? artistName,
    Value<String?> linkUrl = const Value.absent(),
    Value<String?> bio = const Value.absent(),
  }) => ArtistMetadataData(
    artistName: artistName ?? this.artistName,
    linkUrl: linkUrl.present ? linkUrl.value : this.linkUrl,
    bio: bio.present ? bio.value : this.bio,
  );
  ArtistMetadataData copyWithCompanion(ArtistMetadataCompanion data) {
    return ArtistMetadataData(
      artistName: data.artistName.present
          ? data.artistName.value
          : this.artistName,
      linkUrl: data.linkUrl.present ? data.linkUrl.value : this.linkUrl,
      bio: data.bio.present ? data.bio.value : this.bio,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtistMetadataData(')
          ..write('artistName: $artistName, ')
          ..write('linkUrl: $linkUrl, ')
          ..write('bio: $bio')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(artistName, linkUrl, bio);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtistMetadataData &&
          other.artistName == this.artistName &&
          other.linkUrl == this.linkUrl &&
          other.bio == this.bio);
}

class ArtistMetadataCompanion extends UpdateCompanion<ArtistMetadataData> {
  final Value<String> artistName;
  final Value<String?> linkUrl;
  final Value<String?> bio;
  final Value<int> rowid;
  const ArtistMetadataCompanion({
    this.artistName = const Value.absent(),
    this.linkUrl = const Value.absent(),
    this.bio = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtistMetadataCompanion.insert({
    required String artistName,
    this.linkUrl = const Value.absent(),
    this.bio = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : artistName = Value(artistName);
  static Insertable<ArtistMetadataData> custom({
    Expression<String>? artistName,
    Expression<String>? linkUrl,
    Expression<String>? bio,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (artistName != null) 'artist_name': artistName,
      if (linkUrl != null) 'link_url': linkUrl,
      if (bio != null) 'bio': bio,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtistMetadataCompanion copyWith({
    Value<String>? artistName,
    Value<String?>? linkUrl,
    Value<String?>? bio,
    Value<int>? rowid,
  }) {
    return ArtistMetadataCompanion(
      artistName: artistName ?? this.artistName,
      linkUrl: linkUrl ?? this.linkUrl,
      bio: bio ?? this.bio,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (artistName.present) {
      map['artist_name'] = Variable<String>(artistName.value);
    }
    if (linkUrl.present) {
      map['link_url'] = Variable<String>(linkUrl.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtistMetadataCompanion(')
          ..write('artistName: $artistName, ')
          ..write('linkUrl: $linkUrl, ')
          ..write('bio: $bio, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GenresTable extends Genres with TableInfo<$GenresTable, Genre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GenresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'genres';
  @override
  VerificationContext validateIntegrity(
    Insertable<Genre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Genre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Genre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $GenresTable createAlias(String alias) {
    return $GenresTable(attachedDatabase, alias);
  }
}

class Genre extends DataClass implements Insertable<Genre> {
  /// Primary key (normalized lowercase string, e.g. 'metal').
  final String id;

  /// Display name of the genre (e.g. 'Metal').
  final String name;
  const Genre({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  GenresCompanion toCompanion(bool nullToAbsent) {
    return GenresCompanion(id: Value(id), name: Value(name));
  }

  factory Genre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Genre(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Genre copyWith({String? id, String? name}) =>
      Genre(id: id ?? this.id, name: name ?? this.name);
  Genre copyWithCompanion(GenresCompanion data) {
    return Genre(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Genre(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Genre && other.id == this.id && other.name == this.name);
}

class GenresCompanion extends UpdateCompanion<Genre> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const GenresCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GenresCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Genre> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GenresCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return GenresCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GenresCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackGenresTable extends TrackGenres
    with TableInfo<$TrackGenresTable, TrackGenre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackGenresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _genreIdMeta = const VerificationMeta(
    'genreId',
  );
  @override
  late final GeneratedColumn<String> genreId = GeneratedColumn<String>(
    'genre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES genres (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, genreId, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_genres';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackGenre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('genre_id')) {
      context.handle(
        _genreIdMeta,
        genreId.isAcceptableOrUnknown(data['genre_id']!, _genreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_genreIdMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, genreId};
  @override
  TrackGenre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackGenre(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      genreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_id'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $TrackGenresTable createAlias(String alias) {
    return $TrackGenresTable(attachedDatabase, alias);
  }
}

class TrackGenre extends DataClass implements Insertable<TrackGenre> {
  /// Track reference.
  final String trackId;

  /// Genre reference.
  final String genreId;

  /// Ranking / vote count (0 for file metadata, >0 for MusicBrainz vote count).
  final int count;
  const TrackGenre({
    required this.trackId,
    required this.genreId,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['genre_id'] = Variable<String>(genreId);
    map['count'] = Variable<int>(count);
    return map;
  }

  TrackGenresCompanion toCompanion(bool nullToAbsent) {
    return TrackGenresCompanion(
      trackId: Value(trackId),
      genreId: Value(genreId),
      count: Value(count),
    );
  }

  factory TrackGenre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackGenre(
      trackId: serializer.fromJson<String>(json['trackId']),
      genreId: serializer.fromJson<String>(json['genreId']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'genreId': serializer.toJson<String>(genreId),
      'count': serializer.toJson<int>(count),
    };
  }

  TrackGenre copyWith({String? trackId, String? genreId, int? count}) =>
      TrackGenre(
        trackId: trackId ?? this.trackId,
        genreId: genreId ?? this.genreId,
        count: count ?? this.count,
      );
  TrackGenre copyWithCompanion(TrackGenresCompanion data) {
    return TrackGenre(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      genreId: data.genreId.present ? data.genreId.value : this.genreId,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackGenre(')
          ..write('trackId: $trackId, ')
          ..write('genreId: $genreId, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, genreId, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackGenre &&
          other.trackId == this.trackId &&
          other.genreId == this.genreId &&
          other.count == this.count);
}

class TrackGenresCompanion extends UpdateCompanion<TrackGenre> {
  final Value<String> trackId;
  final Value<String> genreId;
  final Value<int> count;
  final Value<int> rowid;
  const TrackGenresCompanion({
    this.trackId = const Value.absent(),
    this.genreId = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackGenresCompanion.insert({
    required String trackId,
    required String genreId,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       genreId = Value(genreId);
  static Insertable<TrackGenre> custom({
    Expression<String>? trackId,
    Expression<String>? genreId,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (genreId != null) 'genre_id': genreId,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackGenresCompanion copyWith({
    Value<String>? trackId,
    Value<String>? genreId,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return TrackGenresCompanion(
      trackId: trackId ?? this.trackId,
      genreId: genreId ?? this.genreId,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (genreId.present) {
      map['genre_id'] = Variable<String>(genreId.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackGenresCompanion(')
          ..write('trackId: $trackId, ')
          ..write('genreId: $genreId, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtworksTable extends Artworks with TableInfo<$ArtworksTable, Artwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourcePathMeta = const VerificationMeta(
    'sourcePath',
  );
  @override
  late final GeneratedColumn<String> sourcePath = GeneratedColumn<String>(
    'source_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smallPathMeta = const VerificationMeta(
    'smallPath',
  );
  @override
  late final GeneratedColumn<String> smallPath = GeneratedColumn<String>(
    'small_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediumPathMeta = const VerificationMeta(
    'mediumPath',
  );
  @override
  late final GeneratedColumn<String> mediumPath = GeneratedColumn<String>(
    'medium_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _largePathMeta = const VerificationMeta(
    'largePath',
  );
  @override
  late final GeneratedColumn<String> largePath = GeneratedColumn<String>(
    'large_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourcePath,
    smallPath,
    mediumPath,
    largePath,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Artwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_path')) {
      context.handle(
        _sourcePathMeta,
        sourcePath.isAcceptableOrUnknown(data['source_path']!, _sourcePathMeta),
      );
    } else if (isInserting) {
      context.missing(_sourcePathMeta);
    }
    if (data.containsKey('small_path')) {
      context.handle(
        _smallPathMeta,
        smallPath.isAcceptableOrUnknown(data['small_path']!, _smallPathMeta),
      );
    }
    if (data.containsKey('medium_path')) {
      context.handle(
        _mediumPathMeta,
        mediumPath.isAcceptableOrUnknown(data['medium_path']!, _mediumPathMeta),
      );
    }
    if (data.containsKey('large_path')) {
      context.handle(
        _largePathMeta,
        largePath.isAcceptableOrUnknown(data['large_path']!, _largePathMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Artwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Artwork(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourcePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_path'],
      )!,
      smallPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}small_path'],
      ),
      mediumPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medium_path'],
      ),
      largePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}large_path'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $ArtworksTable createAlias(String alias) {
    return $ArtworksTable(attachedDatabase, alias);
  }
}

class Artwork extends DataClass implements Insertable<Artwork> {
  /// Primary key.
  final String id;

  /// Original extracted / imported image path.
  final String sourcePath;

  /// 128x128 thumbnail path.
  final String? smallPath;

  /// 512×512 thumbnail path.
  final String? mediumPath;

  /// 2048×2048 high-res thumbnail path.
  final String? largePath;

  /// Creation timestamp (UTC milliseconds).
  final int createdAtMs;
  const Artwork({
    required this.id,
    required this.sourcePath,
    this.smallPath,
    this.mediumPath,
    this.largePath,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_path'] = Variable<String>(sourcePath);
    if (!nullToAbsent || smallPath != null) {
      map['small_path'] = Variable<String>(smallPath);
    }
    if (!nullToAbsent || mediumPath != null) {
      map['medium_path'] = Variable<String>(mediumPath);
    }
    if (!nullToAbsent || largePath != null) {
      map['large_path'] = Variable<String>(largePath);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  ArtworksCompanion toCompanion(bool nullToAbsent) {
    return ArtworksCompanion(
      id: Value(id),
      sourcePath: Value(sourcePath),
      smallPath: smallPath == null && nullToAbsent
          ? const Value.absent()
          : Value(smallPath),
      mediumPath: mediumPath == null && nullToAbsent
          ? const Value.absent()
          : Value(mediumPath),
      largePath: largePath == null && nullToAbsent
          ? const Value.absent()
          : Value(largePath),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory Artwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Artwork(
      id: serializer.fromJson<String>(json['id']),
      sourcePath: serializer.fromJson<String>(json['sourcePath']),
      smallPath: serializer.fromJson<String?>(json['smallPath']),
      mediumPath: serializer.fromJson<String?>(json['mediumPath']),
      largePath: serializer.fromJson<String?>(json['largePath']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourcePath': serializer.toJson<String>(sourcePath),
      'smallPath': serializer.toJson<String?>(smallPath),
      'mediumPath': serializer.toJson<String?>(mediumPath),
      'largePath': serializer.toJson<String?>(largePath),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  Artwork copyWith({
    String? id,
    String? sourcePath,
    Value<String?> smallPath = const Value.absent(),
    Value<String?> mediumPath = const Value.absent(),
    Value<String?> largePath = const Value.absent(),
    int? createdAtMs,
  }) => Artwork(
    id: id ?? this.id,
    sourcePath: sourcePath ?? this.sourcePath,
    smallPath: smallPath.present ? smallPath.value : this.smallPath,
    mediumPath: mediumPath.present ? mediumPath.value : this.mediumPath,
    largePath: largePath.present ? largePath.value : this.largePath,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  Artwork copyWithCompanion(ArtworksCompanion data) {
    return Artwork(
      id: data.id.present ? data.id.value : this.id,
      sourcePath: data.sourcePath.present
          ? data.sourcePath.value
          : this.sourcePath,
      smallPath: data.smallPath.present ? data.smallPath.value : this.smallPath,
      mediumPath: data.mediumPath.present
          ? data.mediumPath.value
          : this.mediumPath,
      largePath: data.largePath.present ? data.largePath.value : this.largePath,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Artwork(')
          ..write('id: $id, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('smallPath: $smallPath, ')
          ..write('mediumPath: $mediumPath, ')
          ..write('largePath: $largePath, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourcePath,
    smallPath,
    mediumPath,
    largePath,
    createdAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Artwork &&
          other.id == this.id &&
          other.sourcePath == this.sourcePath &&
          other.smallPath == this.smallPath &&
          other.mediumPath == this.mediumPath &&
          other.largePath == this.largePath &&
          other.createdAtMs == this.createdAtMs);
}

class ArtworksCompanion extends UpdateCompanion<Artwork> {
  final Value<String> id;
  final Value<String> sourcePath;
  final Value<String?> smallPath;
  final Value<String?> mediumPath;
  final Value<String?> largePath;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const ArtworksCompanion({
    this.id = const Value.absent(),
    this.sourcePath = const Value.absent(),
    this.smallPath = const Value.absent(),
    this.mediumPath = const Value.absent(),
    this.largePath = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtworksCompanion.insert({
    required String id,
    required String sourcePath,
    this.smallPath = const Value.absent(),
    this.mediumPath = const Value.absent(),
    this.largePath = const Value.absent(),
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourcePath = Value(sourcePath),
       createdAtMs = Value(createdAtMs);
  static Insertable<Artwork> custom({
    Expression<String>? id,
    Expression<String>? sourcePath,
    Expression<String>? smallPath,
    Expression<String>? mediumPath,
    Expression<String>? largePath,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourcePath != null) 'source_path': sourcePath,
      if (smallPath != null) 'small_path': smallPath,
      if (mediumPath != null) 'medium_path': mediumPath,
      if (largePath != null) 'large_path': largePath,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtworksCompanion copyWith({
    Value<String>? id,
    Value<String>? sourcePath,
    Value<String?>? smallPath,
    Value<String?>? mediumPath,
    Value<String?>? largePath,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return ArtworksCompanion(
      id: id ?? this.id,
      sourcePath: sourcePath ?? this.sourcePath,
      smallPath: smallPath ?? this.smallPath,
      mediumPath: mediumPath ?? this.mediumPath,
      largePath: largePath ?? this.largePath,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourcePath.present) {
      map['source_path'] = Variable<String>(sourcePath.value);
    }
    if (smallPath.present) {
      map['small_path'] = Variable<String>(smallPath.value);
    }
    if (mediumPath.present) {
      map['medium_path'] = Variable<String>(mediumPath.value);
    }
    if (largePath.present) {
      map['large_path'] = Variable<String>(largePath.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtworksCompanion(')
          ..write('id: $id, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('smallPath: $smallPath, ')
          ..write('mediumPath: $mediumPath, ')
          ..write('largePath: $largePath, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtistArtworksTable extends ArtistArtworks
    with TableInfo<$ArtistArtworksTable, ArtistArtwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtistArtworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<String> artworkId = GeneratedColumn<String>(
    'artwork_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artworks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _primaryMeta = const VerificationMeta(
    'primary',
  );
  @override
  late final GeneratedColumn<bool> primary = GeneratedColumn<bool>(
    'primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [artistId, artworkId, primary];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artist_artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtistArtwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artworkIdMeta);
    }
    if (data.containsKey('primary')) {
      context.handle(
        _primaryMeta,
        primary.isAcceptableOrUnknown(data['primary']!, _primaryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artistId, artworkId};
  @override
  ArtistArtwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtistArtwork(
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      )!,
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_id'],
      )!,
      primary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}primary'],
      )!,
    );
  }

  @override
  $ArtistArtworksTable createAlias(String alias) {
    return $ArtistArtworksTable(attachedDatabase, alias);
  }
}

class ArtistArtwork extends DataClass implements Insertable<ArtistArtwork> {
  /// Artist reference.
  final String artistId;

  /// Artwork reference.
  final String artworkId;

  /// Whether this artwork is the primary photo displayed for the artist.
  final bool primary;
  const ArtistArtwork({
    required this.artistId,
    required this.artworkId,
    required this.primary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['artist_id'] = Variable<String>(artistId);
    map['artwork_id'] = Variable<String>(artworkId);
    map['primary'] = Variable<bool>(primary);
    return map;
  }

  ArtistArtworksCompanion toCompanion(bool nullToAbsent) {
    return ArtistArtworksCompanion(
      artistId: Value(artistId),
      artworkId: Value(artworkId),
      primary: Value(primary),
    );
  }

  factory ArtistArtwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtistArtwork(
      artistId: serializer.fromJson<String>(json['artistId']),
      artworkId: serializer.fromJson<String>(json['artworkId']),
      primary: serializer.fromJson<bool>(json['primary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'artistId': serializer.toJson<String>(artistId),
      'artworkId': serializer.toJson<String>(artworkId),
      'primary': serializer.toJson<bool>(primary),
    };
  }

  ArtistArtwork copyWith({
    String? artistId,
    String? artworkId,
    bool? primary,
  }) => ArtistArtwork(
    artistId: artistId ?? this.artistId,
    artworkId: artworkId ?? this.artworkId,
    primary: primary ?? this.primary,
  );
  ArtistArtwork copyWithCompanion(ArtistArtworksCompanion data) {
    return ArtistArtwork(
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
      primary: data.primary.present ? data.primary.value : this.primary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtistArtwork(')
          ..write('artistId: $artistId, ')
          ..write('artworkId: $artworkId, ')
          ..write('primary: $primary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(artistId, artworkId, primary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtistArtwork &&
          other.artistId == this.artistId &&
          other.artworkId == this.artworkId &&
          other.primary == this.primary);
}

class ArtistArtworksCompanion extends UpdateCompanion<ArtistArtwork> {
  final Value<String> artistId;
  final Value<String> artworkId;
  final Value<bool> primary;
  final Value<int> rowid;
  const ArtistArtworksCompanion({
    this.artistId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.primary = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtistArtworksCompanion.insert({
    required String artistId,
    required String artworkId,
    this.primary = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : artistId = Value(artistId),
       artworkId = Value(artworkId);
  static Insertable<ArtistArtwork> custom({
    Expression<String>? artistId,
    Expression<String>? artworkId,
    Expression<bool>? primary,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (artistId != null) 'artist_id': artistId,
      if (artworkId != null) 'artwork_id': artworkId,
      if (primary != null) 'primary': primary,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtistArtworksCompanion copyWith({
    Value<String>? artistId,
    Value<String>? artworkId,
    Value<bool>? primary,
    Value<int>? rowid,
  }) {
    return ArtistArtworksCompanion(
      artistId: artistId ?? this.artistId,
      artworkId: artworkId ?? this.artworkId,
      primary: primary ?? this.primary,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (artworkId.present) {
      map['artwork_id'] = Variable<String>(artworkId.value);
    }
    if (primary.present) {
      map['primary'] = Variable<bool>(primary.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtistArtworksCompanion(')
          ..write('artistId: $artistId, ')
          ..write('artworkId: $artworkId, ')
          ..write('primary: $primary, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumArtworksTable extends AlbumArtworks
    with TableInfo<$AlbumArtworksTable, AlbumArtwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumArtworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES albums (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<String> artworkId = GeneratedColumn<String>(
    'artwork_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artworks (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [albumId, artworkId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumArtwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artworkIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId};
  @override
  AlbumArtwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumArtwork(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_id'],
      )!,
    );
  }

  @override
  $AlbumArtworksTable createAlias(String alias) {
    return $AlbumArtworksTable(attachedDatabase, alias);
  }
}

class AlbumArtwork extends DataClass implements Insertable<AlbumArtwork> {
  /// Album reference — also serves as primary key (one artwork per album).
  final String albumId;

  /// Artwork reference.
  final String artworkId;
  const AlbumArtwork({required this.albumId, required this.artworkId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['artwork_id'] = Variable<String>(artworkId);
    return map;
  }

  AlbumArtworksCompanion toCompanion(bool nullToAbsent) {
    return AlbumArtworksCompanion(
      albumId: Value(albumId),
      artworkId: Value(artworkId),
    );
  }

  factory AlbumArtwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumArtwork(
      albumId: serializer.fromJson<String>(json['albumId']),
      artworkId: serializer.fromJson<String>(json['artworkId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'albumId': serializer.toJson<String>(albumId),
      'artworkId': serializer.toJson<String>(artworkId),
    };
  }

  AlbumArtwork copyWith({String? albumId, String? artworkId}) => AlbumArtwork(
    albumId: albumId ?? this.albumId,
    artworkId: artworkId ?? this.artworkId,
  );
  AlbumArtwork copyWithCompanion(AlbumArtworksCompanion data) {
    return AlbumArtwork(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtwork(')
          ..write('albumId: $albumId, ')
          ..write('artworkId: $artworkId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumId, artworkId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumArtwork &&
          other.albumId == this.albumId &&
          other.artworkId == this.artworkId);
}

class AlbumArtworksCompanion extends UpdateCompanion<AlbumArtwork> {
  final Value<String> albumId;
  final Value<String> artworkId;
  final Value<int> rowid;
  const AlbumArtworksCompanion({
    this.albumId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumArtworksCompanion.insert({
    required String albumId,
    required String artworkId,
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       artworkId = Value(artworkId);
  static Insertable<AlbumArtwork> custom({
    Expression<String>? albumId,
    Expression<String>? artworkId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (artworkId != null) 'artwork_id': artworkId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumArtworksCompanion copyWith({
    Value<String>? albumId,
    Value<String>? artworkId,
    Value<int>? rowid,
  }) {
    return AlbumArtworksCompanion(
      albumId: albumId ?? this.albumId,
      artworkId: artworkId ?? this.artworkId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (artworkId.present) {
      map['artwork_id'] = Variable<String>(artworkId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtworksCompanion(')
          ..write('albumId: $albumId, ')
          ..write('artworkId: $artworkId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackArtworksTable extends TrackArtworks
    with TableInfo<$TrackArtworksTable, TrackArtwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackArtworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<String> artworkId = GeneratedColumn<String>(
    'artwork_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artworks (id) ON DELETE NO ACTION',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PictureType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(PictureType.coverFront.index),
      ).withConverter<PictureType>($TrackArtworksTable.$convertertype);
  @override
  List<GeneratedColumn> get $columns => [trackId, artworkId, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackArtwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artworkIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, type};
  @override
  TrackArtwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackArtwork(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_id'],
      )!,
      type: $TrackArtworksTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
    );
  }

  @override
  $TrackArtworksTable createAlias(String alias) {
    return $TrackArtworksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PictureType, int, int> $convertertype =
      const EnumIndexConverter<PictureType>(PictureType.values);
}

class TrackArtwork extends DataClass implements Insertable<TrackArtwork> {
  /// Track reference.
  final String trackId;

  /// Artwork reference.
  final String artworkId;

  /// Picture type from ID3 APIC specification (e.g. 3 = front cover, 4 = back cover).
  /// Values match https://exiftool.org/TagNames/ID3.html#PictureType
  final PictureType type;
  const TrackArtwork({
    required this.trackId,
    required this.artworkId,
    required this.type,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['artwork_id'] = Variable<String>(artworkId);
    {
      map['type'] = Variable<int>(
        $TrackArtworksTable.$convertertype.toSql(type),
      );
    }
    return map;
  }

  TrackArtworksCompanion toCompanion(bool nullToAbsent) {
    return TrackArtworksCompanion(
      trackId: Value(trackId),
      artworkId: Value(artworkId),
      type: Value(type),
    );
  }

  factory TrackArtwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackArtwork(
      trackId: serializer.fromJson<String>(json['trackId']),
      artworkId: serializer.fromJson<String>(json['artworkId']),
      type: $TrackArtworksTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'artworkId': serializer.toJson<String>(artworkId),
      'type': serializer.toJson<int>(
        $TrackArtworksTable.$convertertype.toJson(type),
      ),
    };
  }

  TrackArtwork copyWith({
    String? trackId,
    String? artworkId,
    PictureType? type,
  }) => TrackArtwork(
    trackId: trackId ?? this.trackId,
    artworkId: artworkId ?? this.artworkId,
    type: type ?? this.type,
  );
  TrackArtwork copyWithCompanion(TrackArtworksCompanion data) {
    return TrackArtwork(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackArtwork(')
          ..write('trackId: $trackId, ')
          ..write('artworkId: $artworkId, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, artworkId, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackArtwork &&
          other.trackId == this.trackId &&
          other.artworkId == this.artworkId &&
          other.type == this.type);
}

class TrackArtworksCompanion extends UpdateCompanion<TrackArtwork> {
  final Value<String> trackId;
  final Value<String> artworkId;
  final Value<PictureType> type;
  final Value<int> rowid;
  const TrackArtworksCompanion({
    this.trackId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackArtworksCompanion.insert({
    required String trackId,
    required String artworkId,
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       artworkId = Value(artworkId);
  static Insertable<TrackArtwork> custom({
    Expression<String>? trackId,
    Expression<String>? artworkId,
    Expression<int>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (artworkId != null) 'artwork_id': artworkId,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackArtworksCompanion copyWith({
    Value<String>? trackId,
    Value<String>? artworkId,
    Value<PictureType>? type,
    Value<int>? rowid,
  }) {
    return TrackArtworksCompanion(
      trackId: trackId ?? this.trackId,
      artworkId: artworkId ?? this.artworkId,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (artworkId.present) {
      map['artwork_id'] = Variable<String>(artworkId.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $TrackArtworksTable.$convertertype.toSql(type.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackArtworksCompanion(')
          ..write('trackId: $trackId, ')
          ..write('artworkId: $artworkId, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumArtistsTable extends AlbumArtists
    with TableInfo<$AlbumArtistsTable, AlbumArtist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumArtistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES albums (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [albumId, artistId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_artists';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumArtist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId, artistId};
  @override
  AlbumArtist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumArtist(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $AlbumArtistsTable createAlias(String alias) {
    return $AlbumArtistsTable(attachedDatabase, alias);
  }
}

class AlbumArtist extends DataClass implements Insertable<AlbumArtist> {
  /// Album reference.
  final String albumId;

  /// Artist reference.
  final String artistId;

  /// Display order / ranking (0 = primary album artist, 1 = second, etc.).
  final int position;
  const AlbumArtist({
    required this.albumId,
    required this.artistId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['artist_id'] = Variable<String>(artistId);
    map['position'] = Variable<int>(position);
    return map;
  }

  AlbumArtistsCompanion toCompanion(bool nullToAbsent) {
    return AlbumArtistsCompanion(
      albumId: Value(albumId),
      artistId: Value(artistId),
      position: Value(position),
    );
  }

  factory AlbumArtist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumArtist(
      albumId: serializer.fromJson<String>(json['albumId']),
      artistId: serializer.fromJson<String>(json['artistId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'albumId': serializer.toJson<String>(albumId),
      'artistId': serializer.toJson<String>(artistId),
      'position': serializer.toJson<int>(position),
    };
  }

  AlbumArtist copyWith({String? albumId, String? artistId, int? position}) =>
      AlbumArtist(
        albumId: albumId ?? this.albumId,
        artistId: artistId ?? this.artistId,
        position: position ?? this.position,
      );
  AlbumArtist copyWithCompanion(AlbumArtistsCompanion data) {
    return AlbumArtist(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtist(')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumId, artistId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumArtist &&
          other.albumId == this.albumId &&
          other.artistId == this.artistId &&
          other.position == this.position);
}

class AlbumArtistsCompanion extends UpdateCompanion<AlbumArtist> {
  final Value<String> albumId;
  final Value<String> artistId;
  final Value<int> position;
  final Value<int> rowid;
  const AlbumArtistsCompanion({
    this.albumId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumArtistsCompanion.insert({
    required String albumId,
    required String artistId,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       artistId = Value(artistId);
  static Insertable<AlbumArtist> custom({
    Expression<String>? albumId,
    Expression<String>? artistId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (artistId != null) 'artist_id': artistId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumArtistsCompanion copyWith({
    Value<String>? albumId,
    Value<String>? artistId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return AlbumArtistsCompanion(
      albumId: albumId ?? this.albumId,
      artistId: artistId ?? this.artistId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtistsCompanion(')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackArtistsTable extends TrackArtists
    with TableInfo<$TrackArtistsTable, TrackArtist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackArtistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _isAlbumArtistMeta = const VerificationMeta(
    'isAlbumArtist',
  );
  @override
  late final GeneratedColumn<bool> isAlbumArtist = GeneratedColumn<bool>(
    'is_album_artist',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_album_artist" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    trackId,
    artistId,
    isAlbumArtist,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_artists';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackArtist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('is_album_artist')) {
      context.handle(
        _isAlbumArtistMeta,
        isAlbumArtist.isAcceptableOrUnknown(
          data['is_album_artist']!,
          _isAlbumArtistMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, artistId};
  @override
  TrackArtist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackArtist(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      )!,
      isAlbumArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_album_artist'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TrackArtistsTable createAlias(String alias) {
    return $TrackArtistsTable(attachedDatabase, alias);
  }
}

class TrackArtist extends DataClass implements Insertable<TrackArtist> {
  /// Track reference.
  final String trackId;

  /// Artist reference.
  final String artistId;

  /// Whether this artist is an album artist for this track's album.
  final bool isAlbumArtist;

  /// Display order / ranking (0 = primary, 1 = second, etc.).
  final int position;
  const TrackArtist({
    required this.trackId,
    required this.artistId,
    required this.isAlbumArtist,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['artist_id'] = Variable<String>(artistId);
    map['is_album_artist'] = Variable<bool>(isAlbumArtist);
    map['position'] = Variable<int>(position);
    return map;
  }

  TrackArtistsCompanion toCompanion(bool nullToAbsent) {
    return TrackArtistsCompanion(
      trackId: Value(trackId),
      artistId: Value(artistId),
      isAlbumArtist: Value(isAlbumArtist),
      position: Value(position),
    );
  }

  factory TrackArtist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackArtist(
      trackId: serializer.fromJson<String>(json['trackId']),
      artistId: serializer.fromJson<String>(json['artistId']),
      isAlbumArtist: serializer.fromJson<bool>(json['isAlbumArtist']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'artistId': serializer.toJson<String>(artistId),
      'isAlbumArtist': serializer.toJson<bool>(isAlbumArtist),
      'position': serializer.toJson<int>(position),
    };
  }

  TrackArtist copyWith({
    String? trackId,
    String? artistId,
    bool? isAlbumArtist,
    int? position,
  }) => TrackArtist(
    trackId: trackId ?? this.trackId,
    artistId: artistId ?? this.artistId,
    isAlbumArtist: isAlbumArtist ?? this.isAlbumArtist,
    position: position ?? this.position,
  );
  TrackArtist copyWithCompanion(TrackArtistsCompanion data) {
    return TrackArtist(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      isAlbumArtist: data.isAlbumArtist.present
          ? data.isAlbumArtist.value
          : this.isAlbumArtist,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackArtist(')
          ..write('trackId: $trackId, ')
          ..write('artistId: $artistId, ')
          ..write('isAlbumArtist: $isAlbumArtist, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, artistId, isAlbumArtist, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackArtist &&
          other.trackId == this.trackId &&
          other.artistId == this.artistId &&
          other.isAlbumArtist == this.isAlbumArtist &&
          other.position == this.position);
}

class TrackArtistsCompanion extends UpdateCompanion<TrackArtist> {
  final Value<String> trackId;
  final Value<String> artistId;
  final Value<bool> isAlbumArtist;
  final Value<int> position;
  final Value<int> rowid;
  const TrackArtistsCompanion({
    this.trackId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.isAlbumArtist = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackArtistsCompanion.insert({
    required String trackId,
    required String artistId,
    this.isAlbumArtist = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       artistId = Value(artistId);
  static Insertable<TrackArtist> custom({
    Expression<String>? trackId,
    Expression<String>? artistId,
    Expression<bool>? isAlbumArtist,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (artistId != null) 'artist_id': artistId,
      if (isAlbumArtist != null) 'is_album_artist': isAlbumArtist,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackArtistsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? artistId,
    Value<bool>? isAlbumArtist,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TrackArtistsCompanion(
      trackId: trackId ?? this.trackId,
      artistId: artistId ?? this.artistId,
      isAlbumArtist: isAlbumArtist ?? this.isAlbumArtist,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (isAlbumArtist.present) {
      map['is_album_artist'] = Variable<bool>(isAlbumArtist.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackArtistsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('artistId: $artistId, ')
          ..write('isAlbumArtist: $isAlbumArtist, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistArtworksTable extends PlaylistArtworks
    with TableInfo<$PlaylistArtworksTable, PlaylistArtwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistArtworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<String> artworkId = GeneratedColumn<String>(
    'artwork_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artworks (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [playlistId, artworkId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistArtwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artworkIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId, artworkId};
  @override
  PlaylistArtwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistArtwork(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_id'],
      )!,
    );
  }

  @override
  $PlaylistArtworksTable createAlias(String alias) {
    return $PlaylistArtworksTable(attachedDatabase, alias);
  }
}

class PlaylistArtwork extends DataClass implements Insertable<PlaylistArtwork> {
  /// Playlist reference.
  final String playlistId;

  /// Artwork reference.
  final String artworkId;
  const PlaylistArtwork({required this.playlistId, required this.artworkId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['artwork_id'] = Variable<String>(artworkId);
    return map;
  }

  PlaylistArtworksCompanion toCompanion(bool nullToAbsent) {
    return PlaylistArtworksCompanion(
      playlistId: Value(playlistId),
      artworkId: Value(artworkId),
    );
  }

  factory PlaylistArtwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistArtwork(
      playlistId: serializer.fromJson<String>(json['playlistId']),
      artworkId: serializer.fromJson<String>(json['artworkId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlistId': serializer.toJson<String>(playlistId),
      'artworkId': serializer.toJson<String>(artworkId),
    };
  }

  PlaylistArtwork copyWith({String? playlistId, String? artworkId}) =>
      PlaylistArtwork(
        playlistId: playlistId ?? this.playlistId,
        artworkId: artworkId ?? this.artworkId,
      );
  PlaylistArtwork copyWithCompanion(PlaylistArtworksCompanion data) {
    return PlaylistArtwork(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistArtwork(')
          ..write('playlistId: $playlistId, ')
          ..write('artworkId: $artworkId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(playlistId, artworkId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistArtwork &&
          other.playlistId == this.playlistId &&
          other.artworkId == this.artworkId);
}

class PlaylistArtworksCompanion extends UpdateCompanion<PlaylistArtwork> {
  final Value<String> playlistId;
  final Value<String> artworkId;
  final Value<int> rowid;
  const PlaylistArtworksCompanion({
    this.playlistId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistArtworksCompanion.insert({
    required String playlistId,
    required String artworkId,
    this.rowid = const Value.absent(),
  }) : playlistId = Value(playlistId),
       artworkId = Value(artworkId);
  static Insertable<PlaylistArtwork> custom({
    Expression<String>? playlistId,
    Expression<String>? artworkId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (artworkId != null) 'artwork_id': artworkId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistArtworksCompanion copyWith({
    Value<String>? playlistId,
    Value<String>? artworkId,
    Value<int>? rowid,
  }) {
    return PlaylistArtworksCompanion(
      playlistId: playlistId ?? this.playlistId,
      artworkId: artworkId ?? this.artworkId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (artworkId.present) {
      map['artwork_id'] = Variable<String>(artworkId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistArtworksCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('artworkId: $artworkId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagTypesTable extends TagTypes with TableInfo<$TagTypesTable, TagType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isStandardMeta = const VerificationMeta(
    'isStandard',
  );
  @override
  late final GeneratedColumn<bool> isStandard = GeneratedColumn<bool>(
    'is_standard',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_standard" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, displayName, isStandard];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('is_standard')) {
      context.handle(
        _isStandardMeta,
        isStandard.isAcceptableOrUnknown(data['is_standard']!, _isStandardMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagType(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      isStandard: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_standard'],
      )!,
    );
  }

  @override
  $TagTypesTable createAlias(String alias) {
    return $TagTypesTable(attachedDatabase, alias);
  }
}

class TagType extends DataClass implements Insertable<TagType> {
  /// Tag field name in UPPER_SNAKE_CASE, e.g. 'TITLE', 'BPM'. Primary key.
  final String id;

  /// Human-readable label shown in the tag editor, e.g. 'Title'.
  final String displayName;

  /// True when the tag originates from the mp3tag standard mapping table.
  final bool isStandard;
  const TagType({
    required this.id,
    required this.displayName,
    required this.isStandard,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['is_standard'] = Variable<bool>(isStandard);
    return map;
  }

  TagTypesCompanion toCompanion(bool nullToAbsent) {
    return TagTypesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      isStandard: Value(isStandard),
    );
  }

  factory TagType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagType(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      isStandard: serializer.fromJson<bool>(json['isStandard']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'isStandard': serializer.toJson<bool>(isStandard),
    };
  }

  TagType copyWith({String? id, String? displayName, bool? isStandard}) =>
      TagType(
        id: id ?? this.id,
        displayName: displayName ?? this.displayName,
        isStandard: isStandard ?? this.isStandard,
      );
  TagType copyWithCompanion(TagTypesCompanion data) {
    return TagType(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      isStandard: data.isStandard.present
          ? data.isStandard.value
          : this.isStandard,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagType(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('isStandard: $isStandard')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayName, isStandard);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagType &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.isStandard == this.isStandard);
}

class TagTypesCompanion extends UpdateCompanion<TagType> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<bool> isStandard;
  final Value<int> rowid;
  const TagTypesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.isStandard = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagTypesCompanion.insert({
    required String id,
    required String displayName,
    this.isStandard = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName);
  static Insertable<TagType> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<bool>? isStandard,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (isStandard != null) 'is_standard': isStandard,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<bool>? isStandard,
    Value<int>? rowid,
  }) {
    return TagTypesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      isStandard: isStandard ?? this.isStandard,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (isStandard.present) {
      map['is_standard'] = Variable<bool>(isStandard.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagTypesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('isStandard: $isStandard, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackTagsTable extends TrackTags
    with TableInfo<$TrackTagsTable, TrackTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagTypeIdMeta = const VerificationMeta(
    'tagTypeId',
  );
  @override
  late final GeneratedColumn<String> tagTypeId = GeneratedColumn<String>(
    'tag_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tag_types (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, tagTypeId, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('tag_type_id')) {
      context.handle(
        _tagTypeIdMeta,
        tagTypeId.isAcceptableOrUnknown(data['tag_type_id']!, _tagTypeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagTypeIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, tagTypeId};
  @override
  TrackTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackTag(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      tagTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_type_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $TrackTagsTable createAlias(String alias) {
    return $TrackTagsTable(attachedDatabase, alias);
  }
}

class TrackTag extends DataClass implements Insertable<TrackTag> {
  /// Track reference.
  final String trackId;

  /// Tag type reference.
  final String tagTypeId;

  /// Raw string value of the tag for this track.
  final String value;
  const TrackTag({
    required this.trackId,
    required this.tagTypeId,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['tag_type_id'] = Variable<String>(tagTypeId);
    map['value'] = Variable<String>(value);
    return map;
  }

  TrackTagsCompanion toCompanion(bool nullToAbsent) {
    return TrackTagsCompanion(
      trackId: Value(trackId),
      tagTypeId: Value(tagTypeId),
      value: Value(value),
    );
  }

  factory TrackTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackTag(
      trackId: serializer.fromJson<String>(json['trackId']),
      tagTypeId: serializer.fromJson<String>(json['tagTypeId']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'tagTypeId': serializer.toJson<String>(tagTypeId),
      'value': serializer.toJson<String>(value),
    };
  }

  TrackTag copyWith({String? trackId, String? tagTypeId, String? value}) =>
      TrackTag(
        trackId: trackId ?? this.trackId,
        tagTypeId: tagTypeId ?? this.tagTypeId,
        value: value ?? this.value,
      );
  TrackTag copyWithCompanion(TrackTagsCompanion data) {
    return TrackTag(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      tagTypeId: data.tagTypeId.present ? data.tagTypeId.value : this.tagTypeId,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackTag(')
          ..write('trackId: $trackId, ')
          ..write('tagTypeId: $tagTypeId, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, tagTypeId, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackTag &&
          other.trackId == this.trackId &&
          other.tagTypeId == this.tagTypeId &&
          other.value == this.value);
}

class TrackTagsCompanion extends UpdateCompanion<TrackTag> {
  final Value<String> trackId;
  final Value<String> tagTypeId;
  final Value<String> value;
  final Value<int> rowid;
  const TrackTagsCompanion({
    this.trackId = const Value.absent(),
    this.tagTypeId = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackTagsCompanion.insert({
    required String trackId,
    required String tagTypeId,
    required String value,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       tagTypeId = Value(tagTypeId),
       value = Value(value);
  static Insertable<TrackTag> custom({
    Expression<String>? trackId,
    Expression<String>? tagTypeId,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (tagTypeId != null) 'tag_type_id': tagTypeId,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackTagsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? tagTypeId,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return TrackTagsCompanion(
      trackId: trackId ?? this.trackId,
      tagTypeId: tagTypeId ?? this.tagTypeId,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (tagTypeId.present) {
      map['tag_type_id'] = Variable<String>(tagTypeId.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackTagsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('tagTypeId: $tagTypeId, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GenreMoodWeightsTable extends GenreMoodWeights
    with TableInfo<$GenreMoodWeightsTable, GenreMoodWeight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GenreMoodWeightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _genreNameMeta = const VerificationMeta(
    'genreName',
  );
  @override
  late final GeneratedColumn<String> genreName = GeneratedColumn<String>(
    'genre_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [genreName, mood, weight];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'genre_mood_weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<GenreMoodWeight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('genre_name')) {
      context.handle(
        _genreNameMeta,
        genreName.isAcceptableOrUnknown(data['genre_name']!, _genreNameMeta),
      );
    } else if (isInserting) {
      context.missing(_genreNameMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    } else if (isInserting) {
      context.missing(_moodMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {genreName, mood};
  @override
  GenreMoodWeight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GenreMoodWeight(
      genreName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_name'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
    );
  }

  @override
  $GenreMoodWeightsTable createAlias(String alias) {
    return $GenreMoodWeightsTable(attachedDatabase, alias);
  }
}

class GenreMoodWeight extends DataClass implements Insertable<GenreMoodWeight> {
  /// Genre name (lowercase).
  final String genreName;

  /// Mood identifier.
  final String mood;

  /// Weight value (0.0 to 1.0).
  final double weight;
  const GenreMoodWeight({
    required this.genreName,
    required this.mood,
    required this.weight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['genre_name'] = Variable<String>(genreName);
    map['mood'] = Variable<String>(mood);
    map['weight'] = Variable<double>(weight);
    return map;
  }

  GenreMoodWeightsCompanion toCompanion(bool nullToAbsent) {
    return GenreMoodWeightsCompanion(
      genreName: Value(genreName),
      mood: Value(mood),
      weight: Value(weight),
    );
  }

  factory GenreMoodWeight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GenreMoodWeight(
      genreName: serializer.fromJson<String>(json['genreName']),
      mood: serializer.fromJson<String>(json['mood']),
      weight: serializer.fromJson<double>(json['weight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'genreName': serializer.toJson<String>(genreName),
      'mood': serializer.toJson<String>(mood),
      'weight': serializer.toJson<double>(weight),
    };
  }

  GenreMoodWeight copyWith({String? genreName, String? mood, double? weight}) =>
      GenreMoodWeight(
        genreName: genreName ?? this.genreName,
        mood: mood ?? this.mood,
        weight: weight ?? this.weight,
      );
  GenreMoodWeight copyWithCompanion(GenreMoodWeightsCompanion data) {
    return GenreMoodWeight(
      genreName: data.genreName.present ? data.genreName.value : this.genreName,
      mood: data.mood.present ? data.mood.value : this.mood,
      weight: data.weight.present ? data.weight.value : this.weight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GenreMoodWeight(')
          ..write('genreName: $genreName, ')
          ..write('mood: $mood, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(genreName, mood, weight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GenreMoodWeight &&
          other.genreName == this.genreName &&
          other.mood == this.mood &&
          other.weight == this.weight);
}

class GenreMoodWeightsCompanion extends UpdateCompanion<GenreMoodWeight> {
  final Value<String> genreName;
  final Value<String> mood;
  final Value<double> weight;
  final Value<int> rowid;
  const GenreMoodWeightsCompanion({
    this.genreName = const Value.absent(),
    this.mood = const Value.absent(),
    this.weight = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GenreMoodWeightsCompanion.insert({
    required String genreName,
    required String mood,
    required double weight,
    this.rowid = const Value.absent(),
  }) : genreName = Value(genreName),
       mood = Value(mood),
       weight = Value(weight);
  static Insertable<GenreMoodWeight> custom({
    Expression<String>? genreName,
    Expression<String>? mood,
    Expression<double>? weight,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (genreName != null) 'genre_name': genreName,
      if (mood != null) 'mood': mood,
      if (weight != null) 'weight': weight,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GenreMoodWeightsCompanion copyWith({
    Value<String>? genreName,
    Value<String>? mood,
    Value<double>? weight,
    Value<int>? rowid,
  }) {
    return GenreMoodWeightsCompanion(
      genreName: genreName ?? this.genreName,
      mood: mood ?? this.mood,
      weight: weight ?? this.weight,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (genreName.present) {
      map['genre_name'] = Variable<String>(genreName.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GenreMoodWeightsCompanion(')
          ..write('genreName: $genreName, ')
          ..write('mood: $mood, ')
          ..write('weight: $weight, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackMoodScoresTable extends TrackMoodScores
    with TableInfo<$TrackMoodScoresTable, TrackMoodScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackMoodScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _analyzedAtMsMeta = const VerificationMeta(
    'analyzedAtMs',
  );
  @override
  late final GeneratedColumn<int> analyzedAtMs = GeneratedColumn<int>(
    'analyzed_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, mood, score, analyzedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_mood_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackMoodScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    } else if (isInserting) {
      context.missing(_moodMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('analyzed_at_ms')) {
      context.handle(
        _analyzedAtMsMeta,
        analyzedAtMs.isAcceptableOrUnknown(
          data['analyzed_at_ms']!,
          _analyzedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_analyzedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, mood};
  @override
  TrackMoodScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackMoodScore(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      analyzedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}analyzed_at_ms'],
      )!,
    );
  }

  @override
  $TrackMoodScoresTable createAlias(String alias) {
    return $TrackMoodScoresTable(attachedDatabase, alias);
  }
}

class TrackMoodScore extends DataClass implements Insertable<TrackMoodScore> {
  /// Track reference.
  final String trackId;

  /// Mood identifier (one of [kMoods]).
  final String mood;

  /// Normalized mood score (0.0 to 1.0).
  final double score;

  /// Timestamp when the track was analyzed (UTC milliseconds).
  final int analyzedAtMs;
  const TrackMoodScore({
    required this.trackId,
    required this.mood,
    required this.score,
    required this.analyzedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['mood'] = Variable<String>(mood);
    map['score'] = Variable<double>(score);
    map['analyzed_at_ms'] = Variable<int>(analyzedAtMs);
    return map;
  }

  TrackMoodScoresCompanion toCompanion(bool nullToAbsent) {
    return TrackMoodScoresCompanion(
      trackId: Value(trackId),
      mood: Value(mood),
      score: Value(score),
      analyzedAtMs: Value(analyzedAtMs),
    );
  }

  factory TrackMoodScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackMoodScore(
      trackId: serializer.fromJson<String>(json['trackId']),
      mood: serializer.fromJson<String>(json['mood']),
      score: serializer.fromJson<double>(json['score']),
      analyzedAtMs: serializer.fromJson<int>(json['analyzedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'mood': serializer.toJson<String>(mood),
      'score': serializer.toJson<double>(score),
      'analyzedAtMs': serializer.toJson<int>(analyzedAtMs),
    };
  }

  TrackMoodScore copyWith({
    String? trackId,
    String? mood,
    double? score,
    int? analyzedAtMs,
  }) => TrackMoodScore(
    trackId: trackId ?? this.trackId,
    mood: mood ?? this.mood,
    score: score ?? this.score,
    analyzedAtMs: analyzedAtMs ?? this.analyzedAtMs,
  );
  TrackMoodScore copyWithCompanion(TrackMoodScoresCompanion data) {
    return TrackMoodScore(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      mood: data.mood.present ? data.mood.value : this.mood,
      score: data.score.present ? data.score.value : this.score,
      analyzedAtMs: data.analyzedAtMs.present
          ? data.analyzedAtMs.value
          : this.analyzedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackMoodScore(')
          ..write('trackId: $trackId, ')
          ..write('mood: $mood, ')
          ..write('score: $score, ')
          ..write('analyzedAtMs: $analyzedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, mood, score, analyzedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackMoodScore &&
          other.trackId == this.trackId &&
          other.mood == this.mood &&
          other.score == this.score &&
          other.analyzedAtMs == this.analyzedAtMs);
}

class TrackMoodScoresCompanion extends UpdateCompanion<TrackMoodScore> {
  final Value<String> trackId;
  final Value<String> mood;
  final Value<double> score;
  final Value<int> analyzedAtMs;
  final Value<int> rowid;
  const TrackMoodScoresCompanion({
    this.trackId = const Value.absent(),
    this.mood = const Value.absent(),
    this.score = const Value.absent(),
    this.analyzedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackMoodScoresCompanion.insert({
    required String trackId,
    required String mood,
    required double score,
    required int analyzedAtMs,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       mood = Value(mood),
       score = Value(score),
       analyzedAtMs = Value(analyzedAtMs);
  static Insertable<TrackMoodScore> custom({
    Expression<String>? trackId,
    Expression<String>? mood,
    Expression<double>? score,
    Expression<int>? analyzedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (mood != null) 'mood': mood,
      if (score != null) 'score': score,
      if (analyzedAtMs != null) 'analyzed_at_ms': analyzedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackMoodScoresCompanion copyWith({
    Value<String>? trackId,
    Value<String>? mood,
    Value<double>? score,
    Value<int>? analyzedAtMs,
    Value<int>? rowid,
  }) {
    return TrackMoodScoresCompanion(
      trackId: trackId ?? this.trackId,
      mood: mood ?? this.mood,
      score: score ?? this.score,
      analyzedAtMs: analyzedAtMs ?? this.analyzedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (analyzedAtMs.present) {
      map['analyzed_at_ms'] = Variable<int>(analyzedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackMoodScoresCompanion(')
          ..write('trackId: $trackId, ')
          ..write('mood: $mood, ')
          ..write('score: $score, ')
          ..write('analyzedAtMs: $analyzedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RssFeedsTable extends RssFeeds with TableInfo<$RssFeedsTable, RssFeed> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RssFeedsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFetchedAtMsMeta = const VerificationMeta(
    'lastFetchedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastFetchedAtMs = GeneratedColumn<int>(
    'last_fetched_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<RssEpisodeSortOption, int>
  sortBy = GeneratedColumn<int>(
    'sort_by',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: Constant(RssEpisodeSortOption.releaseDateDesc.index),
  ).withConverter<RssEpisodeSortOption>($RssFeedsTable.$convertersortBy);
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
    'last_modified',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _autoDownloadEnabledMeta =
      const VerificationMeta('autoDownloadEnabled');
  @override
  late final GeneratedColumn<bool> autoDownloadEnabled = GeneratedColumn<bool>(
    'auto_download_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_download_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    url,
    description,
    imageUrl,
    author,
    link,
    lastFetchedAtMs,
    createdAtMs,
    sortBy,
    etag,
    lastModified,
    notificationsEnabled,
    autoDownloadEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rss_feeds';
  @override
  VerificationContext validateIntegrity(
    Insertable<RssFeed> instance, {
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
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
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
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    if (data.containsKey('last_fetched_at_ms')) {
      context.handle(
        _lastFetchedAtMsMeta,
        lastFetchedAtMs.isAcceptableOrUnknown(
          data['last_fetched_at_ms']!,
          _lastFetchedAtMsMeta,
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
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('auto_download_enabled')) {
      context.handle(
        _autoDownloadEnabledMeta,
        autoDownloadEnabled.isAcceptableOrUnknown(
          data['auto_download_enabled']!,
          _autoDownloadEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RssFeed map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RssFeed(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
      lastFetchedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_fetched_at_ms'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      sortBy: $RssFeedsTable.$convertersortBy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}sort_by'],
        )!,
      ),
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_modified'],
      ),
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      autoDownloadEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_download_enabled'],
      )!,
    );
  }

  @override
  $RssFeedsTable createAlias(String alias) {
    return $RssFeedsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RssEpisodeSortOption, int, int> $convertersortBy =
      const EnumIndexConverter<RssEpisodeSortOption>(
        RssEpisodeSortOption.values,
      );
}

class RssFeed extends DataClass implements Insertable<RssFeed> {
  /// Primary key.
  final String id;

  /// Feed/Channel title.
  final String title;

  /// Feed XML source URL.
  final String url;

  /// Optional description summary.
  final String? description;

  /// Cover artwork image URL.
  final String? imageUrl;

  /// Podcast author / publisher.
  final String? author;

  /// Podcast external website link.
  final String? link;

  /// Timestamp when feed items were last updated (UTC ms).
  final int? lastFetchedAtMs;

  /// Creation timestamp (UTC ms).
  final int createdAtMs;

  /// Saved episode sort option for this feed.
  final RssEpisodeSortOption sortBy;

  /// HTTP ETag response header from the last fetch.
  final String? etag;

  /// HTTP Last-Modified response header from the last fetch.
  final String? lastModified;

  /// Whether notifications are enabled for this feed.
  final bool notificationsEnabled;

  /// Whether auto-downloads are enabled for this feed.
  final bool autoDownloadEnabled;
  const RssFeed({
    required this.id,
    required this.title,
    required this.url,
    this.description,
    this.imageUrl,
    this.author,
    this.link,
    this.lastFetchedAtMs,
    required this.createdAtMs,
    required this.sortBy,
    this.etag,
    this.lastModified,
    required this.notificationsEnabled,
    required this.autoDownloadEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    if (!nullToAbsent || lastFetchedAtMs != null) {
      map['last_fetched_at_ms'] = Variable<int>(lastFetchedAtMs);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    {
      map['sort_by'] = Variable<int>(
        $RssFeedsTable.$convertersortBy.toSql(sortBy),
      );
    }
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['auto_download_enabled'] = Variable<bool>(autoDownloadEnabled);
    return map;
  }

  RssFeedsCompanion toCompanion(bool nullToAbsent) {
    return RssFeedsCompanion(
      id: Value(id),
      title: Value(title),
      url: Value(url),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
      lastFetchedAtMs: lastFetchedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFetchedAtMs),
      createdAtMs: Value(createdAtMs),
      sortBy: Value(sortBy),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified: lastModified == null && nullToAbsent
          ? const Value.absent()
          : Value(lastModified),
      notificationsEnabled: Value(notificationsEnabled),
      autoDownloadEnabled: Value(autoDownloadEnabled),
    );
  }

  factory RssFeed.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RssFeed(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String>(json['url']),
      description: serializer.fromJson<String?>(json['description']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      author: serializer.fromJson<String?>(json['author']),
      link: serializer.fromJson<String?>(json['link']),
      lastFetchedAtMs: serializer.fromJson<int?>(json['lastFetchedAtMs']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      sortBy: $RssFeedsTable.$convertersortBy.fromJson(
        serializer.fromJson<int>(json['sortBy']),
      ),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      autoDownloadEnabled: serializer.fromJson<bool>(
        json['autoDownloadEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String>(url),
      'description': serializer.toJson<String?>(description),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'author': serializer.toJson<String?>(author),
      'link': serializer.toJson<String?>(link),
      'lastFetchedAtMs': serializer.toJson<int?>(lastFetchedAtMs),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'sortBy': serializer.toJson<int>(
        $RssFeedsTable.$convertersortBy.toJson(sortBy),
      ),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'autoDownloadEnabled': serializer.toJson<bool>(autoDownloadEnabled),
    };
  }

  RssFeed copyWith({
    String? id,
    String? title,
    String? url,
    Value<String?> description = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> author = const Value.absent(),
    Value<String?> link = const Value.absent(),
    Value<int?> lastFetchedAtMs = const Value.absent(),
    int? createdAtMs,
    RssEpisodeSortOption? sortBy,
    Value<String?> etag = const Value.absent(),
    Value<String?> lastModified = const Value.absent(),
    bool? notificationsEnabled,
    bool? autoDownloadEnabled,
  }) => RssFeed(
    id: id ?? this.id,
    title: title ?? this.title,
    url: url ?? this.url,
    description: description.present ? description.value : this.description,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    author: author.present ? author.value : this.author,
    link: link.present ? link.value : this.link,
    lastFetchedAtMs: lastFetchedAtMs.present
        ? lastFetchedAtMs.value
        : this.lastFetchedAtMs,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    sortBy: sortBy ?? this.sortBy,
    etag: etag.present ? etag.value : this.etag,
    lastModified: lastModified.present ? lastModified.value : this.lastModified,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    autoDownloadEnabled: autoDownloadEnabled ?? this.autoDownloadEnabled,
  );
  RssFeed copyWithCompanion(RssFeedsCompanion data) {
    return RssFeed(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      description: data.description.present
          ? data.description.value
          : this.description,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      author: data.author.present ? data.author.value : this.author,
      link: data.link.present ? data.link.value : this.link,
      lastFetchedAtMs: data.lastFetchedAtMs.present
          ? data.lastFetchedAtMs.value
          : this.lastFetchedAtMs,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      sortBy: data.sortBy.present ? data.sortBy.value : this.sortBy,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified: data.lastModified.present
          ? data.lastModified.value
          : this.lastModified,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      autoDownloadEnabled: data.autoDownloadEnabled.present
          ? data.autoDownloadEnabled.value
          : this.autoDownloadEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RssFeed(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('description: $description, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('author: $author, ')
          ..write('link: $link, ')
          ..write('lastFetchedAtMs: $lastFetchedAtMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('sortBy: $sortBy, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('autoDownloadEnabled: $autoDownloadEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    url,
    description,
    imageUrl,
    author,
    link,
    lastFetchedAtMs,
    createdAtMs,
    sortBy,
    etag,
    lastModified,
    notificationsEnabled,
    autoDownloadEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RssFeed &&
          other.id == this.id &&
          other.title == this.title &&
          other.url == this.url &&
          other.description == this.description &&
          other.imageUrl == this.imageUrl &&
          other.author == this.author &&
          other.link == this.link &&
          other.lastFetchedAtMs == this.lastFetchedAtMs &&
          other.createdAtMs == this.createdAtMs &&
          other.sortBy == this.sortBy &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.autoDownloadEnabled == this.autoDownloadEnabled);
}

class RssFeedsCompanion extends UpdateCompanion<RssFeed> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> url;
  final Value<String?> description;
  final Value<String?> imageUrl;
  final Value<String?> author;
  final Value<String?> link;
  final Value<int?> lastFetchedAtMs;
  final Value<int> createdAtMs;
  final Value<RssEpisodeSortOption> sortBy;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<bool> notificationsEnabled;
  final Value<bool> autoDownloadEnabled;
  final Value<int> rowid;
  const RssFeedsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.description = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.link = const Value.absent(),
    this.lastFetchedAtMs = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.sortBy = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.autoDownloadEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RssFeedsCompanion.insert({
    required String id,
    required String title,
    required String url,
    this.description = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.link = const Value.absent(),
    this.lastFetchedAtMs = const Value.absent(),
    required int createdAtMs,
    this.sortBy = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.autoDownloadEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       url = Value(url),
       createdAtMs = Value(createdAtMs);
  static Insertable<RssFeed> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? url,
    Expression<String>? description,
    Expression<String>? imageUrl,
    Expression<String>? author,
    Expression<String>? link,
    Expression<int>? lastFetchedAtMs,
    Expression<int>? createdAtMs,
    Expression<int>? sortBy,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? autoDownloadEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (description != null) 'description': description,
      if (imageUrl != null) 'image_url': imageUrl,
      if (author != null) 'author': author,
      if (link != null) 'link': link,
      if (lastFetchedAtMs != null) 'last_fetched_at_ms': lastFetchedAtMs,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (sortBy != null) 'sort_by': sortBy,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (autoDownloadEnabled != null)
        'auto_download_enabled': autoDownloadEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RssFeedsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? url,
    Value<String?>? description,
    Value<String?>? imageUrl,
    Value<String?>? author,
    Value<String?>? link,
    Value<int?>? lastFetchedAtMs,
    Value<int>? createdAtMs,
    Value<RssEpisodeSortOption>? sortBy,
    Value<String?>? etag,
    Value<String?>? lastModified,
    Value<bool>? notificationsEnabled,
    Value<bool>? autoDownloadEnabled,
    Value<int>? rowid,
  }) {
    return RssFeedsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      author: author ?? this.author,
      link: link ?? this.link,
      lastFetchedAtMs: lastFetchedAtMs ?? this.lastFetchedAtMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      sortBy: sortBy ?? this.sortBy,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoDownloadEnabled: autoDownloadEnabled ?? this.autoDownloadEnabled,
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
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (lastFetchedAtMs.present) {
      map['last_fetched_at_ms'] = Variable<int>(lastFetchedAtMs.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (sortBy.present) {
      map['sort_by'] = Variable<int>(
        $RssFeedsTable.$convertersortBy.toSql(sortBy.value),
      );
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (autoDownloadEnabled.present) {
      map['auto_download_enabled'] = Variable<bool>(autoDownloadEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RssFeedsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('description: $description, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('author: $author, ')
          ..write('link: $link, ')
          ..write('lastFetchedAtMs: $lastFetchedAtMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('sortBy: $sortBy, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('autoDownloadEnabled: $autoDownloadEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RssEpisodesTable extends RssEpisodes
    with TableInfo<$RssEpisodesTable, RssEpisode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RssEpisodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feedIdMeta = const VerificationMeta('feedId');
  @override
  late final GeneratedColumn<String> feedId = GeneratedColumn<String>(
    'feed_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rss_feeds (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pubDateMsMeta = const VerificationMeta(
    'pubDateMs',
  );
  @override
  late final GeneratedColumn<int> pubDateMs = GeneratedColumn<int>(
    'pub_date_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isListenedMeta = const VerificationMeta(
    'isListened',
  );
  @override
  late final GeneratedColumn<bool> isListened = GeneratedColumn<bool>(
    'is_listened',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_listened" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _playPositionMsMeta = const VerificationMeta(
    'playPositionMs',
  );
  @override
  late final GeneratedColumn<int> playPositionMs = GeneratedColumn<int>(
    'play_position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _isExplicitMeta = const VerificationMeta(
    'isExplicit',
  );
  @override
  late final GeneratedColumn<bool> isExplicit = GeneratedColumn<bool>(
    'is_explicit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_explicit" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isNewMeta = const VerificationMeta('isNew');
  @override
  late final GeneratedColumn<bool> isNew = GeneratedColumn<bool>(
    'is_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_new" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isDownloadedMeta = const VerificationMeta(
    'isDownloaded',
  );
  @override
  late final GeneratedColumn<bool> isDownloaded = GeneratedColumn<bool>(
    'is_downloaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_downloaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastListenedAtMsMeta = const VerificationMeta(
    'lastListenedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastListenedAtMs = GeneratedColumn<int>(
    'last_listened_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    feedId,
    title,
    description,
    audioUrl,
    pubDateMs,
    durationMs,
    imageUrl,
    isListened,
    playPositionMs,
    createdAtMs,
    isExplicit,
    isNew,
    isDownloaded,
    isHidden,
    lastListenedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rss_episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RssEpisode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('feed_id')) {
      context.handle(
        _feedIdMeta,
        feedId.isAcceptableOrUnknown(data['feed_id']!, _feedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_feedIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_audioUrlMeta);
    }
    if (data.containsKey('pub_date_ms')) {
      context.handle(
        _pubDateMsMeta,
        pubDateMs.isAcceptableOrUnknown(data['pub_date_ms']!, _pubDateMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('is_listened')) {
      context.handle(
        _isListenedMeta,
        isListened.isAcceptableOrUnknown(data['is_listened']!, _isListenedMeta),
      );
    }
    if (data.containsKey('play_position_ms')) {
      context.handle(
        _playPositionMsMeta,
        playPositionMs.isAcceptableOrUnknown(
          data['play_position_ms']!,
          _playPositionMsMeta,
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
    if (data.containsKey('is_explicit')) {
      context.handle(
        _isExplicitMeta,
        isExplicit.isAcceptableOrUnknown(data['is_explicit']!, _isExplicitMeta),
      );
    }
    if (data.containsKey('is_new')) {
      context.handle(
        _isNewMeta,
        isNew.isAcceptableOrUnknown(data['is_new']!, _isNewMeta),
      );
    }
    if (data.containsKey('is_downloaded')) {
      context.handle(
        _isDownloadedMeta,
        isDownloaded.isAcceptableOrUnknown(
          data['is_downloaded']!,
          _isDownloadedMeta,
        ),
      );
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('last_listened_at_ms')) {
      context.handle(
        _lastListenedAtMsMeta,
        lastListenedAtMs.isAcceptableOrUnknown(
          data['last_listened_at_ms']!,
          _lastListenedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RssEpisode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RssEpisode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      feedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feed_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      )!,
      pubDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pub_date_ms'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      isListened: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_listened'],
      )!,
      playPositionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}play_position_ms'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      isExplicit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_explicit'],
      )!,
      isNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_new'],
      )!,
      isDownloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_downloaded'],
      )!,
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
      lastListenedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_listened_at_ms'],
      ),
    );
  }

  @override
  $RssEpisodesTable createAlias(String alias) {
    return $RssEpisodesTable(attachedDatabase, alias);
  }
}

class RssEpisode extends DataClass implements Insertable<RssEpisode> {
  /// Primary key.
  final String id;

  /// Parent RSS feed ID.
  final String feedId;

  /// Episode title.
  final String title;

  /// Episode description/summary text.
  final String? description;

  /// Direct audio media stream URL.
  final String audioUrl;

  /// Publication timestamp (UTC ms).
  final int? pubDateMs;

  /// Duration in milliseconds.
  final int durationMs;

  /// Episode artwork URL.
  final String? imageUrl;

  /// Whether episode has been played.
  final bool isListened;

  /// Play position in milliseconds.
  final int playPositionMs;

  /// Entry creation timestamp (UTC ms).
  final int createdAtMs;

  /// Whether episode is marked as explicit.
  final bool isExplicit;

  /// Whether episode is newly added and unplayed.
  final bool isNew;

  /// Whether episode is downloaded locally.
  final bool isDownloaded;

  /// Whether episode is hidden by user.
  final bool isHidden;

  /// Timestamp when the episode was last listened to (UTC milliseconds).
  final int? lastListenedAtMs;
  const RssEpisode({
    required this.id,
    required this.feedId,
    required this.title,
    this.description,
    required this.audioUrl,
    this.pubDateMs,
    required this.durationMs,
    this.imageUrl,
    required this.isListened,
    required this.playPositionMs,
    required this.createdAtMs,
    required this.isExplicit,
    required this.isNew,
    required this.isDownloaded,
    required this.isHidden,
    this.lastListenedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['feed_id'] = Variable<String>(feedId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['audio_url'] = Variable<String>(audioUrl);
    if (!nullToAbsent || pubDateMs != null) {
      map['pub_date_ms'] = Variable<int>(pubDateMs);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['is_listened'] = Variable<bool>(isListened);
    map['play_position_ms'] = Variable<int>(playPositionMs);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['is_explicit'] = Variable<bool>(isExplicit);
    map['is_new'] = Variable<bool>(isNew);
    map['is_downloaded'] = Variable<bool>(isDownloaded);
    map['is_hidden'] = Variable<bool>(isHidden);
    if (!nullToAbsent || lastListenedAtMs != null) {
      map['last_listened_at_ms'] = Variable<int>(lastListenedAtMs);
    }
    return map;
  }

  RssEpisodesCompanion toCompanion(bool nullToAbsent) {
    return RssEpisodesCompanion(
      id: Value(id),
      feedId: Value(feedId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      audioUrl: Value(audioUrl),
      pubDateMs: pubDateMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pubDateMs),
      durationMs: Value(durationMs),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      isListened: Value(isListened),
      playPositionMs: Value(playPositionMs),
      createdAtMs: Value(createdAtMs),
      isExplicit: Value(isExplicit),
      isNew: Value(isNew),
      isDownloaded: Value(isDownloaded),
      isHidden: Value(isHidden),
      lastListenedAtMs: lastListenedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastListenedAtMs),
    );
  }

  factory RssEpisode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RssEpisode(
      id: serializer.fromJson<String>(json['id']),
      feedId: serializer.fromJson<String>(json['feedId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      audioUrl: serializer.fromJson<String>(json['audioUrl']),
      pubDateMs: serializer.fromJson<int?>(json['pubDateMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      isListened: serializer.fromJson<bool>(json['isListened']),
      playPositionMs: serializer.fromJson<int>(json['playPositionMs']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      isExplicit: serializer.fromJson<bool>(json['isExplicit']),
      isNew: serializer.fromJson<bool>(json['isNew']),
      isDownloaded: serializer.fromJson<bool>(json['isDownloaded']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      lastListenedAtMs: serializer.fromJson<int?>(json['lastListenedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'feedId': serializer.toJson<String>(feedId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'audioUrl': serializer.toJson<String>(audioUrl),
      'pubDateMs': serializer.toJson<int?>(pubDateMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'isListened': serializer.toJson<bool>(isListened),
      'playPositionMs': serializer.toJson<int>(playPositionMs),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'isExplicit': serializer.toJson<bool>(isExplicit),
      'isNew': serializer.toJson<bool>(isNew),
      'isDownloaded': serializer.toJson<bool>(isDownloaded),
      'isHidden': serializer.toJson<bool>(isHidden),
      'lastListenedAtMs': serializer.toJson<int?>(lastListenedAtMs),
    };
  }

  RssEpisode copyWith({
    String? id,
    String? feedId,
    String? title,
    Value<String?> description = const Value.absent(),
    String? audioUrl,
    Value<int?> pubDateMs = const Value.absent(),
    int? durationMs,
    Value<String?> imageUrl = const Value.absent(),
    bool? isListened,
    int? playPositionMs,
    int? createdAtMs,
    bool? isExplicit,
    bool? isNew,
    bool? isDownloaded,
    bool? isHidden,
    Value<int?> lastListenedAtMs = const Value.absent(),
  }) => RssEpisode(
    id: id ?? this.id,
    feedId: feedId ?? this.feedId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    audioUrl: audioUrl ?? this.audioUrl,
    pubDateMs: pubDateMs.present ? pubDateMs.value : this.pubDateMs,
    durationMs: durationMs ?? this.durationMs,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    isListened: isListened ?? this.isListened,
    playPositionMs: playPositionMs ?? this.playPositionMs,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    isExplicit: isExplicit ?? this.isExplicit,
    isNew: isNew ?? this.isNew,
    isDownloaded: isDownloaded ?? this.isDownloaded,
    isHidden: isHidden ?? this.isHidden,
    lastListenedAtMs: lastListenedAtMs.present
        ? lastListenedAtMs.value
        : this.lastListenedAtMs,
  );
  RssEpisode copyWithCompanion(RssEpisodesCompanion data) {
    return RssEpisode(
      id: data.id.present ? data.id.value : this.id,
      feedId: data.feedId.present ? data.feedId.value : this.feedId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
      pubDateMs: data.pubDateMs.present ? data.pubDateMs.value : this.pubDateMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      isListened: data.isListened.present
          ? data.isListened.value
          : this.isListened,
      playPositionMs: data.playPositionMs.present
          ? data.playPositionMs.value
          : this.playPositionMs,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      isExplicit: data.isExplicit.present
          ? data.isExplicit.value
          : this.isExplicit,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      isDownloaded: data.isDownloaded.present
          ? data.isDownloaded.value
          : this.isDownloaded,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      lastListenedAtMs: data.lastListenedAtMs.present
          ? data.lastListenedAtMs.value
          : this.lastListenedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RssEpisode(')
          ..write('id: $id, ')
          ..write('feedId: $feedId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('pubDateMs: $pubDateMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isListened: $isListened, ')
          ..write('playPositionMs: $playPositionMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('isExplicit: $isExplicit, ')
          ..write('isNew: $isNew, ')
          ..write('isDownloaded: $isDownloaded, ')
          ..write('isHidden: $isHidden, ')
          ..write('lastListenedAtMs: $lastListenedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    feedId,
    title,
    description,
    audioUrl,
    pubDateMs,
    durationMs,
    imageUrl,
    isListened,
    playPositionMs,
    createdAtMs,
    isExplicit,
    isNew,
    isDownloaded,
    isHidden,
    lastListenedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RssEpisode &&
          other.id == this.id &&
          other.feedId == this.feedId &&
          other.title == this.title &&
          other.description == this.description &&
          other.audioUrl == this.audioUrl &&
          other.pubDateMs == this.pubDateMs &&
          other.durationMs == this.durationMs &&
          other.imageUrl == this.imageUrl &&
          other.isListened == this.isListened &&
          other.playPositionMs == this.playPositionMs &&
          other.createdAtMs == this.createdAtMs &&
          other.isExplicit == this.isExplicit &&
          other.isNew == this.isNew &&
          other.isDownloaded == this.isDownloaded &&
          other.isHidden == this.isHidden &&
          other.lastListenedAtMs == this.lastListenedAtMs);
}

class RssEpisodesCompanion extends UpdateCompanion<RssEpisode> {
  final Value<String> id;
  final Value<String> feedId;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> audioUrl;
  final Value<int?> pubDateMs;
  final Value<int> durationMs;
  final Value<String?> imageUrl;
  final Value<bool> isListened;
  final Value<int> playPositionMs;
  final Value<int> createdAtMs;
  final Value<bool> isExplicit;
  final Value<bool> isNew;
  final Value<bool> isDownloaded;
  final Value<bool> isHidden;
  final Value<int?> lastListenedAtMs;
  final Value<int> rowid;
  const RssEpisodesCompanion({
    this.id = const Value.absent(),
    this.feedId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.pubDateMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isListened = const Value.absent(),
    this.playPositionMs = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.isExplicit = const Value.absent(),
    this.isNew = const Value.absent(),
    this.isDownloaded = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.lastListenedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RssEpisodesCompanion.insert({
    required String id,
    required String feedId,
    required String title,
    this.description = const Value.absent(),
    required String audioUrl,
    this.pubDateMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isListened = const Value.absent(),
    this.playPositionMs = const Value.absent(),
    required int createdAtMs,
    this.isExplicit = const Value.absent(),
    this.isNew = const Value.absent(),
    this.isDownloaded = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.lastListenedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       feedId = Value(feedId),
       title = Value(title),
       audioUrl = Value(audioUrl),
       createdAtMs = Value(createdAtMs);
  static Insertable<RssEpisode> custom({
    Expression<String>? id,
    Expression<String>? feedId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? audioUrl,
    Expression<int>? pubDateMs,
    Expression<int>? durationMs,
    Expression<String>? imageUrl,
    Expression<bool>? isListened,
    Expression<int>? playPositionMs,
    Expression<int>? createdAtMs,
    Expression<bool>? isExplicit,
    Expression<bool>? isNew,
    Expression<bool>? isDownloaded,
    Expression<bool>? isHidden,
    Expression<int>? lastListenedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (feedId != null) 'feed_id': feedId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (pubDateMs != null) 'pub_date_ms': pubDateMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (imageUrl != null) 'image_url': imageUrl,
      if (isListened != null) 'is_listened': isListened,
      if (playPositionMs != null) 'play_position_ms': playPositionMs,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (isExplicit != null) 'is_explicit': isExplicit,
      if (isNew != null) 'is_new': isNew,
      if (isDownloaded != null) 'is_downloaded': isDownloaded,
      if (isHidden != null) 'is_hidden': isHidden,
      if (lastListenedAtMs != null) 'last_listened_at_ms': lastListenedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RssEpisodesCompanion copyWith({
    Value<String>? id,
    Value<String>? feedId,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? audioUrl,
    Value<int?>? pubDateMs,
    Value<int>? durationMs,
    Value<String?>? imageUrl,
    Value<bool>? isListened,
    Value<int>? playPositionMs,
    Value<int>? createdAtMs,
    Value<bool>? isExplicit,
    Value<bool>? isNew,
    Value<bool>? isDownloaded,
    Value<bool>? isHidden,
    Value<int?>? lastListenedAtMs,
    Value<int>? rowid,
  }) {
    return RssEpisodesCompanion(
      id: id ?? this.id,
      feedId: feedId ?? this.feedId,
      title: title ?? this.title,
      description: description ?? this.description,
      audioUrl: audioUrl ?? this.audioUrl,
      pubDateMs: pubDateMs ?? this.pubDateMs,
      durationMs: durationMs ?? this.durationMs,
      imageUrl: imageUrl ?? this.imageUrl,
      isListened: isListened ?? this.isListened,
      playPositionMs: playPositionMs ?? this.playPositionMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      isExplicit: isExplicit ?? this.isExplicit,
      isNew: isNew ?? this.isNew,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isHidden: isHidden ?? this.isHidden,
      lastListenedAtMs: lastListenedAtMs ?? this.lastListenedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (feedId.present) {
      map['feed_id'] = Variable<String>(feedId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (pubDateMs.present) {
      map['pub_date_ms'] = Variable<int>(pubDateMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (isListened.present) {
      map['is_listened'] = Variable<bool>(isListened.value);
    }
    if (playPositionMs.present) {
      map['play_position_ms'] = Variable<int>(playPositionMs.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (isExplicit.present) {
      map['is_explicit'] = Variable<bool>(isExplicit.value);
    }
    if (isNew.present) {
      map['is_new'] = Variable<bool>(isNew.value);
    }
    if (isDownloaded.present) {
      map['is_downloaded'] = Variable<bool>(isDownloaded.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (lastListenedAtMs.present) {
      map['last_listened_at_ms'] = Variable<int>(lastListenedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RssEpisodesCompanion(')
          ..write('id: $id, ')
          ..write('feedId: $feedId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('pubDateMs: $pubDateMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isListened: $isListened, ')
          ..write('playPositionMs: $playPositionMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('isExplicit: $isExplicit, ')
          ..write('isNew: $isNew, ')
          ..write('isDownloaded: $isDownloaded, ')
          ..write('isHidden: $isHidden, ')
          ..write('lastListenedAtMs: $lastListenedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingScrobblesTable extends PendingScrobbles
    with TableInfo<$PendingScrobblesTable, PendingScrobble> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingScrobblesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta(
    'service',
  );
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackTitleMeta = const VerificationMeta(
    'trackTitle',
  );
  @override
  late final GeneratedColumn<String> trackTitle = GeneratedColumn<String>(
    'track_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistNameMeta = const VerificationMeta(
    'artistName',
  );
  @override
  late final GeneratedColumn<String> artistName = GeneratedColumn<String>(
    'artist_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumNameMeta = const VerificationMeta(
    'albumName',
  );
  @override
  late final GeneratedColumn<String> albumName = GeneratedColumn<String>(
    'album_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMsMeta = const VerificationMeta(
    'timestampMs',
  );
  @override
  late final GeneratedColumn<int> timestampMs = GeneratedColumn<int>(
    'timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    service,
    trackTitle,
    artistName,
    albumName,
    durationMs,
    timestampMs,
    createdAtMs,
    retryCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_scrobbles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingScrobble> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('track_title')) {
      context.handle(
        _trackTitleMeta,
        trackTitle.isAcceptableOrUnknown(data['track_title']!, _trackTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_trackTitleMeta);
    }
    if (data.containsKey('artist_name')) {
      context.handle(
        _artistNameMeta,
        artistName.isAcceptableOrUnknown(data['artist_name']!, _artistNameMeta),
      );
    } else if (isInserting) {
      context.missing(_artistNameMeta);
    }
    if (data.containsKey('album_name')) {
      context.handle(
        _albumNameMeta,
        albumName.isAcceptableOrUnknown(data['album_name']!, _albumNameMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('timestamp_ms')) {
      context.handle(
        _timestampMsMeta,
        timestampMs.isAcceptableOrUnknown(
          data['timestamp_ms']!,
          _timestampMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampMsMeta);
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
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingScrobble map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingScrobble(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      service: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      trackTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_title'],
      )!,
      artistName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_name'],
      )!,
      albumName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_name'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      timestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_ms'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
    );
  }

  @override
  $PendingScrobblesTable createAlias(String alias) {
    return $PendingScrobblesTable(attachedDatabase, alias);
  }
}

class PendingScrobble extends DataClass implements Insertable<PendingScrobble> {
  /// Unique scrobble id.
  final String id;

  /// Target service: 'lastfm' or 'listenbrainz'.
  final String service;

  /// Track title.
  final String trackTitle;

  /// Artist name.
  final String artistName;

  /// Album name (optional).
  final String? albumName;

  /// Duration in milliseconds.
  final int durationMs;

  /// Timestamp when playback began in milliseconds since epoch.
  final int timestampMs;

  /// Created at timestamp in milliseconds since epoch.
  final int createdAtMs;

  /// Retry attempt count.
  final int retryCount;
  const PendingScrobble({
    required this.id,
    required this.service,
    required this.trackTitle,
    required this.artistName,
    this.albumName,
    required this.durationMs,
    required this.timestampMs,
    required this.createdAtMs,
    required this.retryCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service'] = Variable<String>(service);
    map['track_title'] = Variable<String>(trackTitle);
    map['artist_name'] = Variable<String>(artistName);
    if (!nullToAbsent || albumName != null) {
      map['album_name'] = Variable<String>(albumName);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['timestamp_ms'] = Variable<int>(timestampMs);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['retry_count'] = Variable<int>(retryCount);
    return map;
  }

  PendingScrobblesCompanion toCompanion(bool nullToAbsent) {
    return PendingScrobblesCompanion(
      id: Value(id),
      service: Value(service),
      trackTitle: Value(trackTitle),
      artistName: Value(artistName),
      albumName: albumName == null && nullToAbsent
          ? const Value.absent()
          : Value(albumName),
      durationMs: Value(durationMs),
      timestampMs: Value(timestampMs),
      createdAtMs: Value(createdAtMs),
      retryCount: Value(retryCount),
    );
  }

  factory PendingScrobble.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingScrobble(
      id: serializer.fromJson<String>(json['id']),
      service: serializer.fromJson<String>(json['service']),
      trackTitle: serializer.fromJson<String>(json['trackTitle']),
      artistName: serializer.fromJson<String>(json['artistName']),
      albumName: serializer.fromJson<String?>(json['albumName']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      timestampMs: serializer.fromJson<int>(json['timestampMs']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'service': serializer.toJson<String>(service),
      'trackTitle': serializer.toJson<String>(trackTitle),
      'artistName': serializer.toJson<String>(artistName),
      'albumName': serializer.toJson<String?>(albumName),
      'durationMs': serializer.toJson<int>(durationMs),
      'timestampMs': serializer.toJson<int>(timestampMs),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'retryCount': serializer.toJson<int>(retryCount),
    };
  }

  PendingScrobble copyWith({
    String? id,
    String? service,
    String? trackTitle,
    String? artistName,
    Value<String?> albumName = const Value.absent(),
    int? durationMs,
    int? timestampMs,
    int? createdAtMs,
    int? retryCount,
  }) => PendingScrobble(
    id: id ?? this.id,
    service: service ?? this.service,
    trackTitle: trackTitle ?? this.trackTitle,
    artistName: artistName ?? this.artistName,
    albumName: albumName.present ? albumName.value : this.albumName,
    durationMs: durationMs ?? this.durationMs,
    timestampMs: timestampMs ?? this.timestampMs,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    retryCount: retryCount ?? this.retryCount,
  );
  PendingScrobble copyWithCompanion(PendingScrobblesCompanion data) {
    return PendingScrobble(
      id: data.id.present ? data.id.value : this.id,
      service: data.service.present ? data.service.value : this.service,
      trackTitle: data.trackTitle.present
          ? data.trackTitle.value
          : this.trackTitle,
      artistName: data.artistName.present
          ? data.artistName.value
          : this.artistName,
      albumName: data.albumName.present ? data.albumName.value : this.albumName,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      timestampMs: data.timestampMs.present
          ? data.timestampMs.value
          : this.timestampMs,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingScrobble(')
          ..write('id: $id, ')
          ..write('service: $service, ')
          ..write('trackTitle: $trackTitle, ')
          ..write('artistName: $artistName, ')
          ..write('albumName: $albumName, ')
          ..write('durationMs: $durationMs, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    service,
    trackTitle,
    artistName,
    albumName,
    durationMs,
    timestampMs,
    createdAtMs,
    retryCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingScrobble &&
          other.id == this.id &&
          other.service == this.service &&
          other.trackTitle == this.trackTitle &&
          other.artistName == this.artistName &&
          other.albumName == this.albumName &&
          other.durationMs == this.durationMs &&
          other.timestampMs == this.timestampMs &&
          other.createdAtMs == this.createdAtMs &&
          other.retryCount == this.retryCount);
}

class PendingScrobblesCompanion extends UpdateCompanion<PendingScrobble> {
  final Value<String> id;
  final Value<String> service;
  final Value<String> trackTitle;
  final Value<String> artistName;
  final Value<String?> albumName;
  final Value<int> durationMs;
  final Value<int> timestampMs;
  final Value<int> createdAtMs;
  final Value<int> retryCount;
  final Value<int> rowid;
  const PendingScrobblesCompanion({
    this.id = const Value.absent(),
    this.service = const Value.absent(),
    this.trackTitle = const Value.absent(),
    this.artistName = const Value.absent(),
    this.albumName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.timestampMs = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingScrobblesCompanion.insert({
    required String id,
    required String service,
    required String trackTitle,
    required String artistName,
    this.albumName = const Value.absent(),
    required int durationMs,
    required int timestampMs,
    required int createdAtMs,
    this.retryCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       service = Value(service),
       trackTitle = Value(trackTitle),
       artistName = Value(artistName),
       durationMs = Value(durationMs),
       timestampMs = Value(timestampMs),
       createdAtMs = Value(createdAtMs);
  static Insertable<PendingScrobble> custom({
    Expression<String>? id,
    Expression<String>? service,
    Expression<String>? trackTitle,
    Expression<String>? artistName,
    Expression<String>? albumName,
    Expression<int>? durationMs,
    Expression<int>? timestampMs,
    Expression<int>? createdAtMs,
    Expression<int>? retryCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (service != null) 'service': service,
      if (trackTitle != null) 'track_title': trackTitle,
      if (artistName != null) 'artist_name': artistName,
      if (albumName != null) 'album_name': albumName,
      if (durationMs != null) 'duration_ms': durationMs,
      if (timestampMs != null) 'timestamp_ms': timestampMs,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (retryCount != null) 'retry_count': retryCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingScrobblesCompanion copyWith({
    Value<String>? id,
    Value<String>? service,
    Value<String>? trackTitle,
    Value<String>? artistName,
    Value<String?>? albumName,
    Value<int>? durationMs,
    Value<int>? timestampMs,
    Value<int>? createdAtMs,
    Value<int>? retryCount,
    Value<int>? rowid,
  }) {
    return PendingScrobblesCompanion(
      id: id ?? this.id,
      service: service ?? this.service,
      trackTitle: trackTitle ?? this.trackTitle,
      artistName: artistName ?? this.artistName,
      albumName: albumName ?? this.albumName,
      durationMs: durationMs ?? this.durationMs,
      timestampMs: timestampMs ?? this.timestampMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      retryCount: retryCount ?? this.retryCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (trackTitle.present) {
      map['track_title'] = Variable<String>(trackTitle.value);
    }
    if (artistName.present) {
      map['artist_name'] = Variable<String>(artistName.value);
    }
    if (albumName.present) {
      map['album_name'] = Variable<String>(albumName.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (timestampMs.present) {
      map['timestamp_ms'] = Variable<int>(timestampMs.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingScrobblesCompanion(')
          ..write('id: $id, ')
          ..write('service: $service, ')
          ..write('trackTitle: $trackTitle, ')
          ..write('artistName: $artistName, ')
          ..write('albumName: $albumName, ')
          ..write('durationMs: $durationMs, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('retryCount: $retryCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ArtistsTable artists = $ArtistsTable(this);
  late final $AlbumsTable albums = $AlbumsTable(this);
  late final $TracksTable tracks = $TracksTable(this);
  late final $PlaylistsTable playlists = $PlaylistsTable(this);
  late final $PlaylistItemsTable playlistItems = $PlaylistItemsTable(this);
  late final $RemoteServersTable remoteServers = $RemoteServersTable(this);
  late final $DownloadJobsTable downloadJobs = $DownloadJobsTable(this);
  late final $PlayerSettingsTable playerSettings = $PlayerSettingsTable(this);
  late final $ArtistMetadataTable artistMetadata = $ArtistMetadataTable(this);
  late final $GenresTable genres = $GenresTable(this);
  late final $TrackGenresTable trackGenres = $TrackGenresTable(this);
  late final $ArtworksTable artworks = $ArtworksTable(this);
  late final $ArtistArtworksTable artistArtworks = $ArtistArtworksTable(this);
  late final $AlbumArtworksTable albumArtworks = $AlbumArtworksTable(this);
  late final $TrackArtworksTable trackArtworks = $TrackArtworksTable(this);
  late final $AlbumArtistsTable albumArtists = $AlbumArtistsTable(this);
  late final $TrackArtistsTable trackArtists = $TrackArtistsTable(this);
  late final $PlaylistArtworksTable playlistArtworks = $PlaylistArtworksTable(
    this,
  );
  late final $TagTypesTable tagTypes = $TagTypesTable(this);
  late final $TrackTagsTable trackTags = $TrackTagsTable(this);
  late final $GenreMoodWeightsTable genreMoodWeights = $GenreMoodWeightsTable(
    this,
  );
  late final $TrackMoodScoresTable trackMoodScores = $TrackMoodScoresTable(
    this,
  );
  late final $RssFeedsTable rssFeeds = $RssFeedsTable(this);
  late final $RssEpisodesTable rssEpisodes = $RssEpisodesTable(this);
  late final $PendingScrobblesTable pendingScrobbles = $PendingScrobblesTable(
    this,
  );
  Selectable<TracksWithDetailsResult> tracksWithDetails() {
    return customSelect(
      'SELECT t.id, t.path, t.title, t.artist_id, t.album_id, t.music_brainz_id, t.duration_ms, t.format, t.source, t.remote_path, t.checksum, t.created_at_ms, t.delete_at_ms, t.track_number, t.disc_number, t.is_explicit, t.is_new, t.play_count, t.skip_count, t.bitrate, t.sample_rate, t.is_corrupted, t.is_favorite, t.last_played_at_ms, COALESCE(NULLIF(t.display_artist, \'\'), a.name) AS artist_name, a.music_brainz_id AS artist_music_brainz_id, al.title AS album_title, al.music_brainz_id AS album_music_brainz_id, al.year AS album_year, COALESCE(NULLIF(al.display_artist, \'\'), NULLIF(alb_a.name, \'\'), a.name) AS album_artist_name, alb_a.music_brainz_id AS album_artist_music_brainz_id, COALESCE(aw.source_path, alaw.source_path) AS artwork_source_path, COALESCE(aw.small_path, alaw.small_path) AS artwork_small_path, COALESCE(aw.medium_path, alaw.medium_path) AS artwork_medium_path, COALESCE(aw.large_path, alaw.large_path) AS artwork_large_path FROM tracks AS t LEFT JOIN artists AS a ON a.id = t.artist_id LEFT JOIN albums AS al ON al.id = t.album_id LEFT JOIN artists AS alb_a ON alb_a.id = al.artist_id LEFT JOIN track_artworks AS ta ON ta.track_id = t.id AND ta.type = 3 LEFT JOIN artworks AS aw ON aw.id = ta.artwork_id LEFT JOIN album_artworks AS ala ON ala.album_id = t.album_id LEFT JOIN artworks AS alaw ON alaw.id = ala.artwork_id',
      variables: [],
      readsFrom: {
        this.tracks,
        this.artists,
        this.albums,
        this.artworks,
        this.trackArtworks,
        this.albumArtworks,
      },
    ).map(
      (QueryRow row) => TracksWithDetailsResult(
        id: row.read<String>('id'),
        path: row.read<String>('path'),
        title: row.read<String>('title'),
        artistId: row.readNullable<String>('artist_id'),
        albumId: row.readNullable<String>('album_id'),
        musicBrainzId: row.readNullable<String>('music_brainz_id'),
        durationMs: row.read<int>('duration_ms'),
        format: row.read<String>('format'),
        source: $TracksTable.$convertersource.fromSql(row.read<int>('source')),
        remotePath: row.readNullable<String>('remote_path'),
        checksum: row.readNullable<String>('checksum'),
        createdAtMs: row.read<int>('created_at_ms'),
        deleteAtMs: row.readNullable<int>('delete_at_ms'),
        trackNumber: row.readNullable<int>('track_number'),
        discNumber: row.readNullable<int>('disc_number'),
        isExplicit: row.read<bool>('is_explicit'),
        isNew: row.read<bool>('is_new'),
        playCount: row.read<int>('play_count'),
        skipCount: row.read<int>('skip_count'),
        bitrate: row.readNullable<int>('bitrate'),
        sampleRate: row.readNullable<int>('sample_rate'),
        isCorrupted: row.read<bool>('is_corrupted'),
        isFavorite: row.read<bool>('is_favorite'),
        lastPlayedAtMs: row.readNullable<int>('last_played_at_ms'),
        artistName: row.readNullable<String>('artist_name'),
        artistMusicBrainzId: row.readNullable<String>('artist_music_brainz_id'),
        albumTitle: row.readNullable<String>('album_title'),
        albumMusicBrainzId: row.readNullable<String>('album_music_brainz_id'),
        albumYear: row.readNullable<int>('album_year'),
        albumArtistName: row.readNullable<String>('album_artist_name'),
        albumArtistMusicBrainzId: row.readNullable<String>(
          'album_artist_music_brainz_id',
        ),
        artworkSourcePath: row.readNullable<String>('artwork_source_path'),
        artworkSmallPath: row.readNullable<String>('artwork_small_path'),
        artworkMediumPath: row.readNullable<String>('artwork_medium_path'),
        artworkLargePath: row.readNullable<String>('artwork_large_path'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    artists,
    albums,
    tracks,
    playlists,
    playlistItems,
    remoteServers,
    downloadJobs,
    playerSettings,
    artistMetadata,
    genres,
    trackGenres,
    artworks,
    artistArtworks,
    albumArtworks,
    trackArtworks,
    albumArtists,
    trackArtists,
    playlistArtworks,
    tagTypes,
    trackTags,
    genreMoodWeights,
    trackMoodScores,
    rssFeeds,
    rssEpisodes,
    pendingScrobbles,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_genres', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'genres',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_genres', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('artist_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artworks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('artist_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'albums',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('album_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artworks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('album_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'albums',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('album_artists', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('album_artists', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_artists', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_artists', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artworks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag_types',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_mood_scores', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'rss_feeds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rss_episodes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ArtistsTableCreateCompanionBuilder =
    ArtistsCompanion Function({
      required String id,
      required String name,
      Value<String?> musicBrainzId,
      Value<String?> linkUrl,
      Value<String?> bio,
      Value<bool> isFavorite,
      Value<int> rowid,
    });
typedef $$ArtistsTableUpdateCompanionBuilder =
    ArtistsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> musicBrainzId,
      Value<String?> linkUrl,
      Value<String?> bio,
      Value<bool> isFavorite,
      Value<int> rowid,
    });

final class $$ArtistsTableReferences
    extends BaseReferences<_$AppDatabase, $ArtistsTable, Artist> {
  $$ArtistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AlbumsTable, List<Album>> _albumsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.albums,
    aliasName: 'artists__id__albums__artist_id',
  );

  $$AlbumsTableProcessedTableManager get albumsRefs {
    final manager = $$AlbumsTableTableManager(
      $_db,
      $_db.albums,
    ).filter((f) => f.artistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_albumsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TracksTable, List<Track>> _tracksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tracks,
    aliasName: 'artists__id__tracks__artist_id',
  );

  $$TracksTableProcessedTableManager get tracksRefs {
    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.artistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ArtistArtworksTable, List<ArtistArtwork>>
  _artistArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.artistArtworks,
    aliasName: 'artists__id__artist_artworks__artist_id',
  );

  $$ArtistArtworksTableProcessedTableManager get artistArtworksRefs {
    final manager = $$ArtistArtworksTableTableManager(
      $_db,
      $_db.artistArtworks,
    ).filter((f) => f.artistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_artistArtworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlbumArtistsTable, List<AlbumArtist>>
  _albumArtistsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.albumArtists,
    aliasName: 'artists__id__album_artists__artist_id',
  );

  $$AlbumArtistsTableProcessedTableManager get albumArtistsRefs {
    final manager = $$AlbumArtistsTableTableManager(
      $_db,
      $_db.albumArtists,
    ).filter((f) => f.artistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_albumArtistsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackArtistsTable, List<TrackArtist>>
  _trackArtistsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackArtists,
    aliasName: 'artists__id__track_artists__artist_id',
  );

  $$TrackArtistsTableProcessedTableManager get trackArtistsRefs {
    final manager = $$TrackArtistsTableTableManager(
      $_db,
      $_db.trackArtists,
    ).filter((f) => f.artistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackArtistsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ArtistsTableFilterComposer
    extends Composer<_$AppDatabase, $ArtistsTable> {
  $$ArtistsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkUrl => $composableBuilder(
    column: $table.linkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> albumsRefs(
    Expression<bool> Function($$AlbumsTableFilterComposer f) f,
  ) {
    final $$AlbumsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableFilterComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tracksRefs(
    Expression<bool> Function($$TracksTableFilterComposer f) f,
  ) {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> artistArtworksRefs(
    Expression<bool> Function($$ArtistArtworksTableFilterComposer f) f,
  ) {
    final $$ArtistArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.artistArtworks,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistArtworksTableFilterComposer(
            $db: $db,
            $table: $db.artistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> albumArtistsRefs(
    Expression<bool> Function($$AlbumArtistsTableFilterComposer f) f,
  ) {
    final $$AlbumArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtists,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtistsTableFilterComposer(
            $db: $db,
            $table: $db.albumArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackArtistsRefs(
    Expression<bool> Function($$TrackArtistsTableFilterComposer f) f,
  ) {
    final $$TrackArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtists,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtistsTableFilterComposer(
            $db: $db,
            $table: $db.trackArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArtistsTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtistsTable> {
  $$ArtistsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkUrl => $composableBuilder(
    column: $table.linkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtistsTable> {
  $$ArtistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkUrl =>
      $composableBuilder(column: $table.linkUrl, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  Expression<T> albumsRefs<T extends Object>(
    Expression<T> Function($$AlbumsTableAnnotationComposer a) f,
  ) {
    final $$AlbumsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableAnnotationComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tracksRefs<T extends Object>(
    Expression<T> Function($$TracksTableAnnotationComposer a) f,
  ) {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> artistArtworksRefs<T extends Object>(
    Expression<T> Function($$ArtistArtworksTableAnnotationComposer a) f,
  ) {
    final $$ArtistArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.artistArtworks,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.artistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> albumArtistsRefs<T extends Object>(
    Expression<T> Function($$AlbumArtistsTableAnnotationComposer a) f,
  ) {
    final $$AlbumArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtists,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.albumArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackArtistsRefs<T extends Object>(
    Expression<T> Function($$TrackArtistsTableAnnotationComposer a) f,
  ) {
    final $$TrackArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtists,
      getReferencedColumn: (t) => t.artistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.trackArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArtistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtistsTable,
          Artist,
          $$ArtistsTableFilterComposer,
          $$ArtistsTableOrderingComposer,
          $$ArtistsTableAnnotationComposer,
          $$ArtistsTableCreateCompanionBuilder,
          $$ArtistsTableUpdateCompanionBuilder,
          (Artist, $$ArtistsTableReferences),
          Artist,
          PrefetchHooks Function({
            bool albumsRefs,
            bool tracksRefs,
            bool artistArtworksRefs,
            bool albumArtistsRefs,
            bool trackArtistsRefs,
          })
        > {
  $$ArtistsTableTableManager(_$AppDatabase db, $ArtistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> musicBrainzId = const Value.absent(),
                Value<String?> linkUrl = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistsCompanion(
                id: id,
                name: name,
                musicBrainzId: musicBrainzId,
                linkUrl: linkUrl,
                bio: bio,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> musicBrainzId = const Value.absent(),
                Value<String?> linkUrl = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistsCompanion.insert(
                id: id,
                name: name,
                musicBrainzId: musicBrainzId,
                linkUrl: linkUrl,
                bio: bio,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArtistsTable, Artist>(table),
                  $$ArtistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                albumsRefs = false,
                tracksRefs = false,
                artistArtworksRefs = false,
                albumArtistsRefs = false,
                trackArtistsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (albumsRefs) db.albums,
                    if (tracksRefs) db.tracks,
                    if (artistArtworksRefs) db.artistArtworks,
                    if (albumArtistsRefs) db.albumArtists,
                    if (trackArtistsRefs) db.trackArtists,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (albumsRefs)
                        await $_getPrefetchedDataByColumns<
                          Artist,
                          $ArtistsTable,
                          Album,
                          $AlbumsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtistsTableReferences
                              ._albumsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtistsTableReferences(
                                db,
                                table,
                                p0,
                              ).albumsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artist_id',
                          typedResults: items,
                        ),
                      if (tracksRefs)
                        await $_getPrefetchedDataByColumns<
                          Artist,
                          $ArtistsTable,
                          Track,
                          $TracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtistsTableReferences
                              ._tracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtistsTableReferences(
                                db,
                                table,
                                p0,
                              ).tracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artist_id',
                          typedResults: items,
                        ),
                      if (artistArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Artist,
                          $ArtistsTable,
                          ArtistArtwork,
                          $ArtistArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtistsTableReferences
                              ._artistArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtistsTableReferences(
                                db,
                                table,
                                p0,
                              ).artistArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artist_id',
                          typedResults: items,
                        ),
                      if (albumArtistsRefs)
                        await $_getPrefetchedDataByColumns<
                          Artist,
                          $ArtistsTable,
                          AlbumArtist,
                          $AlbumArtistsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtistsTableReferences
                              ._albumArtistsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtistsTableReferences(
                                db,
                                table,
                                p0,
                              ).albumArtistsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artist_id',
                          typedResults: items,
                        ),
                      if (trackArtistsRefs)
                        await $_getPrefetchedDataByColumns<
                          Artist,
                          $ArtistsTable,
                          TrackArtist,
                          $TrackArtistsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtistsTableReferences
                              ._trackArtistsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtistsTableReferences(
                                db,
                                table,
                                p0,
                              ).trackArtistsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artist_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ArtistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtistsTable,
      Artist,
      $$ArtistsTableFilterComposer,
      $$ArtistsTableOrderingComposer,
      $$ArtistsTableAnnotationComposer,
      $$ArtistsTableCreateCompanionBuilder,
      $$ArtistsTableUpdateCompanionBuilder,
      (Artist, $$ArtistsTableReferences),
      Artist,
      PrefetchHooks Function({
        bool albumsRefs,
        bool tracksRefs,
        bool artistArtworksRefs,
        bool albumArtistsRefs,
        bool trackArtistsRefs,
      })
    >;
typedef $$AlbumsTableCreateCompanionBuilder =
    AlbumsCompanion Function({
      required String id,
      required String title,
      Value<String?> artistId,
      Value<String?> displayArtist,
      Value<String?> musicBrainzId,
      Value<int?> year,
      Value<bool> isFavorite,
      Value<int> rowid,
    });
typedef $$AlbumsTableUpdateCompanionBuilder =
    AlbumsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> artistId,
      Value<String?> displayArtist,
      Value<String?> musicBrainzId,
      Value<int?> year,
      Value<bool> isFavorite,
      Value<int> rowid,
    });

final class $$AlbumsTableReferences
    extends BaseReferences<_$AppDatabase, $AlbumsTable, Album> {
  $$AlbumsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ArtistsTable _artistIdTable(_$AppDatabase db) =>
      db.artists.createAlias('albums__artist_id__artists__id');

  $$ArtistsTableProcessedTableManager? get artistId {
    final $_column = $_itemColumn<String>('artist_id');
    if ($_column == null) return null;
    final manager = $$ArtistsTableTableManager(
      $_db,
      $_db.artists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TracksTable, List<Track>> _tracksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tracks,
    aliasName: 'albums__id__tracks__album_id',
  );

  $$TracksTableProcessedTableManager get tracksRefs {
    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.albumId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlbumArtworksTable, List<AlbumArtwork>>
  _albumArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.albumArtworks,
    aliasName: 'albums__id__album_artworks__album_id',
  );

  $$AlbumArtworksTableProcessedTableManager get albumArtworksRefs {
    final manager = $$AlbumArtworksTableTableManager(
      $_db,
      $_db.albumArtworks,
    ).filter((f) => f.albumId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_albumArtworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlbumArtistsTable, List<AlbumArtist>>
  _albumArtistsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.albumArtists,
    aliasName: 'albums__id__album_artists__album_id',
  );

  $$AlbumArtistsTableProcessedTableManager get albumArtistsRefs {
    final manager = $$AlbumArtistsTableTableManager(
      $_db,
      $_db.albumArtists,
    ).filter((f) => f.albumId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_albumArtistsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AlbumsTableFilterComposer
    extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableFilterComposer({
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

  ColumnFilters<String> get displayArtist => $composableBuilder(
    column: $table.displayArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  $$ArtistsTableFilterComposer get artistId {
    final $$ArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableFilterComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> tracksRefs(
    Expression<bool> Function($$TracksTableFilterComposer f) f,
  ) {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> albumArtworksRefs(
    Expression<bool> Function($$AlbumArtworksTableFilterComposer f) f,
  ) {
    final $$AlbumArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtworks,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtworksTableFilterComposer(
            $db: $db,
            $table: $db.albumArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> albumArtistsRefs(
    Expression<bool> Function($$AlbumArtistsTableFilterComposer f) f,
  ) {
    final $$AlbumArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtists,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtistsTableFilterComposer(
            $db: $db,
            $table: $db.albumArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AlbumsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableOrderingComposer({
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

  ColumnOrderings<String> get displayArtist => $composableBuilder(
    column: $table.displayArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArtistsTableOrderingComposer get artistId {
    final $$ArtistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableOrderingComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableAnnotationComposer({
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

  GeneratedColumn<String> get displayArtist => $composableBuilder(
    column: $table.displayArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  $$ArtistsTableAnnotationComposer get artistId {
    final $$ArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> tracksRefs<T extends Object>(
    Expression<T> Function($$TracksTableAnnotationComposer a) f,
  ) {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> albumArtworksRefs<T extends Object>(
    Expression<T> Function($$AlbumArtworksTableAnnotationComposer a) f,
  ) {
    final $$AlbumArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtworks,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.albumArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> albumArtistsRefs<T extends Object>(
    Expression<T> Function($$AlbumArtistsTableAnnotationComposer a) f,
  ) {
    final $$AlbumArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtists,
      getReferencedColumn: (t) => t.albumId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.albumArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AlbumsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumsTable,
          Album,
          $$AlbumsTableFilterComposer,
          $$AlbumsTableOrderingComposer,
          $$AlbumsTableAnnotationComposer,
          $$AlbumsTableCreateCompanionBuilder,
          $$AlbumsTableUpdateCompanionBuilder,
          (Album, $$AlbumsTableReferences),
          Album,
          PrefetchHooks Function({
            bool artistId,
            bool tracksRefs,
            bool albumArtworksRefs,
            bool albumArtistsRefs,
          })
        > {
  $$AlbumsTableTableManager(_$AppDatabase db, $AlbumsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlbumsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlbumsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlbumsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> artistId = const Value.absent(),
                Value<String?> displayArtist = const Value.absent(),
                Value<String?> musicBrainzId = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion(
                id: id,
                title: title,
                artistId: artistId,
                displayArtist: displayArtist,
                musicBrainzId: musicBrainzId,
                year: year,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> artistId = const Value.absent(),
                Value<String?> displayArtist = const Value.absent(),
                Value<String?> musicBrainzId = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion.insert(
                id: id,
                title: title,
                artistId: artistId,
                displayArtist: displayArtist,
                musicBrainzId: musicBrainzId,
                year: year,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlbumsTable, Album>(table),
                  $$AlbumsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                artistId = false,
                tracksRefs = false,
                albumArtworksRefs = false,
                albumArtistsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tracksRefs) db.tracks,
                    if (albumArtworksRefs) db.albumArtworks,
                    if (albumArtistsRefs) db.albumArtists,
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
                        if (artistId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.artistId,
                                    referencedTable: $$AlbumsTableReferences
                                        ._artistIdTable(db),
                                    referencedColumn: $$AlbumsTableReferences
                                        ._artistIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tracksRefs)
                        await $_getPrefetchedDataByColumns<
                          Album,
                          $AlbumsTable,
                          Track,
                          $TracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$AlbumsTableReferences
                              ._tracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AlbumsTableReferences(db, table, p0).tracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'album_id',
                          typedResults: items,
                        ),
                      if (albumArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Album,
                          $AlbumsTable,
                          AlbumArtwork,
                          $AlbumArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$AlbumsTableReferences
                              ._albumArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AlbumsTableReferences(
                                db,
                                table,
                                p0,
                              ).albumArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'album_id',
                          typedResults: items,
                        ),
                      if (albumArtistsRefs)
                        await $_getPrefetchedDataByColumns<
                          Album,
                          $AlbumsTable,
                          AlbumArtist,
                          $AlbumArtistsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AlbumsTableReferences
                              ._albumArtistsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AlbumsTableReferences(
                                db,
                                table,
                                p0,
                              ).albumArtistsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'album_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AlbumsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumsTable,
      Album,
      $$AlbumsTableFilterComposer,
      $$AlbumsTableOrderingComposer,
      $$AlbumsTableAnnotationComposer,
      $$AlbumsTableCreateCompanionBuilder,
      $$AlbumsTableUpdateCompanionBuilder,
      (Album, $$AlbumsTableReferences),
      Album,
      PrefetchHooks Function({
        bool artistId,
        bool tracksRefs,
        bool albumArtworksRefs,
        bool albumArtistsRefs,
      })
    >;
typedef $$TracksTableCreateCompanionBuilder =
    TracksCompanion Function({
      required String id,
      required String path,
      required String title,
      Value<String?> artistId,
      Value<String?> displayArtist,
      Value<String?> albumId,
      Value<String?> musicBrainzId,
      Value<int> durationMs,
      required String format,
      required TrackSource source,
      Value<String?> remotePath,
      Value<String?> checksum,
      required int createdAtMs,
      Value<int?> deleteAtMs,
      Value<int?> trackNumber,
      Value<int?> discNumber,
      Value<bool> isExplicit,
      Value<bool> isNew,
      Value<int> playCount,
      Value<int> skipCount,
      Value<int?> bitrate,
      Value<int?> sampleRate,
      Value<bool> isCorrupted,
      Value<int?> lastPlayedAtMs,
      Value<bool> isFavorite,
      Value<int> rowid,
    });
typedef $$TracksTableUpdateCompanionBuilder =
    TracksCompanion Function({
      Value<String> id,
      Value<String> path,
      Value<String> title,
      Value<String?> artistId,
      Value<String?> displayArtist,
      Value<String?> albumId,
      Value<String?> musicBrainzId,
      Value<int> durationMs,
      Value<String> format,
      Value<TrackSource> source,
      Value<String?> remotePath,
      Value<String?> checksum,
      Value<int> createdAtMs,
      Value<int?> deleteAtMs,
      Value<int?> trackNumber,
      Value<int?> discNumber,
      Value<bool> isExplicit,
      Value<bool> isNew,
      Value<int> playCount,
      Value<int> skipCount,
      Value<int?> bitrate,
      Value<int?> sampleRate,
      Value<bool> isCorrupted,
      Value<int?> lastPlayedAtMs,
      Value<bool> isFavorite,
      Value<int> rowid,
    });

final class $$TracksTableReferences
    extends BaseReferences<_$AppDatabase, $TracksTable, Track> {
  $$TracksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ArtistsTable _artistIdTable(_$AppDatabase db) =>
      db.artists.createAlias('tracks__artist_id__artists__id');

  $$ArtistsTableProcessedTableManager? get artistId {
    final $_column = $_itemColumn<String>('artist_id');
    if ($_column == null) return null;
    final manager = $$ArtistsTableTableManager(
      $_db,
      $_db.artists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AlbumsTable _albumIdTable(_$AppDatabase db) =>
      db.albums.createAlias('tracks__album_id__albums__id');

  $$AlbumsTableProcessedTableManager? get albumId {
    final $_column = $_itemColumn<String>('album_id');
    if ($_column == null) return null;
    final manager = $$AlbumsTableTableManager(
      $_db,
      $_db.albums,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_albumIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlaylistItemsTable, List<PlaylistItem>>
  _playlistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistItems,
    aliasName: 'tracks__id__playlist_items__track_id',
  );

  $$PlaylistItemsTableProcessedTableManager get playlistItemsRefs {
    final manager = $$PlaylistItemsTableTableManager(
      $_db,
      $_db.playlistItems,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_playlistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackGenresTable, List<TrackGenre>>
  _trackGenresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackGenres,
    aliasName: 'tracks__id__track_genres__track_id',
  );

  $$TrackGenresTableProcessedTableManager get trackGenresRefs {
    final manager = $$TrackGenresTableTableManager(
      $_db,
      $_db.trackGenres,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackGenresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackArtworksTable, List<TrackArtwork>>
  _trackArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackArtworks,
    aliasName: 'tracks__id__track_artworks__track_id',
  );

  $$TrackArtworksTableProcessedTableManager get trackArtworksRefs {
    final manager = $$TrackArtworksTableTableManager(
      $_db,
      $_db.trackArtworks,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackArtworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackArtistsTable, List<TrackArtist>>
  _trackArtistsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackArtists,
    aliasName: 'tracks__id__track_artists__track_id',
  );

  $$TrackArtistsTableProcessedTableManager get trackArtistsRefs {
    final manager = $$TrackArtistsTableTableManager(
      $_db,
      $_db.trackArtists,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackArtistsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackTagsTable, List<TrackTag>>
  _trackTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackTags,
    aliasName: 'tracks__id__track_tags__track_id',
  );

  $$TrackTagsTableProcessedTableManager get trackTagsRefs {
    final manager = $$TrackTagsTableTableManager(
      $_db,
      $_db.trackTags,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackMoodScoresTable, List<TrackMoodScore>>
  _trackMoodScoresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackMoodScores,
    aliasName: 'tracks__id__track_mood_scores__track_id',
  );

  $$TrackMoodScoresTableProcessedTableManager get trackMoodScoresRefs {
    final manager = $$TrackMoodScoresTableTableManager(
      $_db,
      $_db.trackMoodScores,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _trackMoodScoresRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TracksTableFilterComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableFilterComposer({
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

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayArtist => $composableBuilder(
    column: $table.displayArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TrackSource, TrackSource, int> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deleteAtMs => $composableBuilder(
    column: $table.deleteAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExplicit => $composableBuilder(
    column: $table.isExplicit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skipCount => $composableBuilder(
    column: $table.skipCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrupted => $composableBuilder(
    column: $table.isCorrupted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPlayedAtMs => $composableBuilder(
    column: $table.lastPlayedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  $$ArtistsTableFilterComposer get artistId {
    final $$ArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableFilterComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AlbumsTableFilterComposer get albumId {
    final $$AlbumsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableFilterComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> playlistItemsRefs(
    Expression<bool> Function($$PlaylistItemsTableFilterComposer f) f,
  ) {
    final $$PlaylistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableFilterComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackGenresRefs(
    Expression<bool> Function($$TrackGenresTableFilterComposer f) f,
  ) {
    final $$TrackGenresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackGenres,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackGenresTableFilterComposer(
            $db: $db,
            $table: $db.trackGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackArtworksRefs(
    Expression<bool> Function($$TrackArtworksTableFilterComposer f) f,
  ) {
    final $$TrackArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtworks,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtworksTableFilterComposer(
            $db: $db,
            $table: $db.trackArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackArtistsRefs(
    Expression<bool> Function($$TrackArtistsTableFilterComposer f) f,
  ) {
    final $$TrackArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtists,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtistsTableFilterComposer(
            $db: $db,
            $table: $db.trackArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackTagsRefs(
    Expression<bool> Function($$TrackTagsTableFilterComposer f) f,
  ) {
    final $$TrackTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackTags,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackTagsTableFilterComposer(
            $db: $db,
            $table: $db.trackTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackMoodScoresRefs(
    Expression<bool> Function($$TrackMoodScoresTableFilterComposer f) f,
  ) {
    final $$TrackMoodScoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackMoodScores,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackMoodScoresTableFilterComposer(
            $db: $db,
            $table: $db.trackMoodScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableOrderingComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableOrderingComposer({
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

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayArtist => $composableBuilder(
    column: $table.displayArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deleteAtMs => $composableBuilder(
    column: $table.deleteAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExplicit => $composableBuilder(
    column: $table.isExplicit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skipCount => $composableBuilder(
    column: $table.skipCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrupted => $composableBuilder(
    column: $table.isCorrupted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPlayedAtMs => $composableBuilder(
    column: $table.lastPlayedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArtistsTableOrderingComposer get artistId {
    final $$ArtistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableOrderingComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AlbumsTableOrderingComposer get albumId {
    final $$AlbumsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableOrderingComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get displayArtist => $composableBuilder(
    column: $table.displayArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get musicBrainzId => $composableBuilder(
    column: $table.musicBrainzId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TrackSource, int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deleteAtMs => $composableBuilder(
    column: $table.deleteAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isExplicit => $composableBuilder(
    column: $table.isExplicit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<int> get playCount =>
      $composableBuilder(column: $table.playCount, builder: (column) => column);

  GeneratedColumn<int> get skipCount =>
      $composableBuilder(column: $table.skipCount, builder: (column) => column);

  GeneratedColumn<int> get bitrate =>
      $composableBuilder(column: $table.bitrate, builder: (column) => column);

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrupted => $composableBuilder(
    column: $table.isCorrupted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPlayedAtMs => $composableBuilder(
    column: $table.lastPlayedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  $$ArtistsTableAnnotationComposer get artistId {
    final $$ArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AlbumsTableAnnotationComposer get albumId {
    final $$AlbumsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableAnnotationComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> playlistItemsRefs<T extends Object>(
    Expression<T> Function($$PlaylistItemsTableAnnotationComposer a) f,
  ) {
    final $$PlaylistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackGenresRefs<T extends Object>(
    Expression<T> Function($$TrackGenresTableAnnotationComposer a) f,
  ) {
    final $$TrackGenresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackGenres,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackGenresTableAnnotationComposer(
            $db: $db,
            $table: $db.trackGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackArtworksRefs<T extends Object>(
    Expression<T> Function($$TrackArtworksTableAnnotationComposer a) f,
  ) {
    final $$TrackArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtworks,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.trackArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackArtistsRefs<T extends Object>(
    Expression<T> Function($$TrackArtistsTableAnnotationComposer a) f,
  ) {
    final $$TrackArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtists,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.trackArtists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackTagsRefs<T extends Object>(
    Expression<T> Function($$TrackTagsTableAnnotationComposer a) f,
  ) {
    final $$TrackTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackTags,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.trackTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackMoodScoresRefs<T extends Object>(
    Expression<T> Function($$TrackMoodScoresTableAnnotationComposer a) f,
  ) {
    final $$TrackMoodScoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackMoodScores,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackMoodScoresTableAnnotationComposer(
            $db: $db,
            $table: $db.trackMoodScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TracksTable,
          Track,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (Track, $$TracksTableReferences),
          Track,
          PrefetchHooks Function({
            bool artistId,
            bool albumId,
            bool playlistItemsRefs,
            bool trackGenresRefs,
            bool trackArtworksRefs,
            bool trackArtistsRefs,
            bool trackTagsRefs,
            bool trackMoodScoresRefs,
          })
        > {
  $$TracksTableTableManager(_$AppDatabase db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> artistId = const Value.absent(),
                Value<String?> displayArtist = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String?> musicBrainzId = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<TrackSource> source = const Value.absent(),
                Value<String?> remotePath = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int?> deleteAtMs = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<bool> isExplicit = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<int> playCount = const Value.absent(),
                Value<int> skipCount = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<bool> isCorrupted = const Value.absent(),
                Value<int?> lastPlayedAtMs = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                path: path,
                title: title,
                artistId: artistId,
                displayArtist: displayArtist,
                albumId: albumId,
                musicBrainzId: musicBrainzId,
                durationMs: durationMs,
                format: format,
                source: source,
                remotePath: remotePath,
                checksum: checksum,
                createdAtMs: createdAtMs,
                deleteAtMs: deleteAtMs,
                trackNumber: trackNumber,
                discNumber: discNumber,
                isExplicit: isExplicit,
                isNew: isNew,
                playCount: playCount,
                skipCount: skipCount,
                bitrate: bitrate,
                sampleRate: sampleRate,
                isCorrupted: isCorrupted,
                lastPlayedAtMs: lastPlayedAtMs,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String path,
                required String title,
                Value<String?> artistId = const Value.absent(),
                Value<String?> displayArtist = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String?> musicBrainzId = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                required String format,
                required TrackSource source,
                Value<String?> remotePath = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                required int createdAtMs,
                Value<int?> deleteAtMs = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<bool> isExplicit = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<int> playCount = const Value.absent(),
                Value<int> skipCount = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<bool> isCorrupted = const Value.absent(),
                Value<int?> lastPlayedAtMs = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                path: path,
                title: title,
                artistId: artistId,
                displayArtist: displayArtist,
                albumId: albumId,
                musicBrainzId: musicBrainzId,
                durationMs: durationMs,
                format: format,
                source: source,
                remotePath: remotePath,
                checksum: checksum,
                createdAtMs: createdAtMs,
                deleteAtMs: deleteAtMs,
                trackNumber: trackNumber,
                discNumber: discNumber,
                isExplicit: isExplicit,
                isNew: isNew,
                playCount: playCount,
                skipCount: skipCount,
                bitrate: bitrate,
                sampleRate: sampleRate,
                isCorrupted: isCorrupted,
                lastPlayedAtMs: lastPlayedAtMs,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TracksTable, Track>(table),
                  $$TracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                artistId = false,
                albumId = false,
                playlistItemsRefs = false,
                trackGenresRefs = false,
                trackArtworksRefs = false,
                trackArtistsRefs = false,
                trackTagsRefs = false,
                trackMoodScoresRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (playlistItemsRefs) db.playlistItems,
                    if (trackGenresRefs) db.trackGenres,
                    if (trackArtworksRefs) db.trackArtworks,
                    if (trackArtistsRefs) db.trackArtists,
                    if (trackTagsRefs) db.trackTags,
                    if (trackMoodScoresRefs) db.trackMoodScores,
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
                        if (artistId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.artistId,
                                    referencedTable: $$TracksTableReferences
                                        ._artistIdTable(db),
                                    referencedColumn: $$TracksTableReferences
                                        ._artistIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (albumId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.albumId,
                                    referencedTable: $$TracksTableReferences
                                        ._albumIdTable(db),
                                    referencedColumn: $$TracksTableReferences
                                        ._albumIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (playlistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          PlaylistItem,
                          $PlaylistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._playlistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (trackGenresRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TrackGenre,
                          $TrackGenresTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackGenresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackGenresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (trackArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TrackArtwork,
                          $TrackArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (trackArtistsRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TrackArtist,
                          $TrackArtistsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackArtistsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackArtistsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (trackTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TrackTag,
                          $TrackTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (trackMoodScoresRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TrackMoodScore,
                          $TrackMoodScoresTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackMoodScoresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackMoodScoresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TracksTable,
      Track,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (Track, $$TracksTableReferences),
      Track,
      PrefetchHooks Function({
        bool artistId,
        bool albumId,
        bool playlistItemsRefs,
        bool trackGenresRefs,
        bool trackArtworksRefs,
        bool trackArtistsRefs,
        bool trackTagsRefs,
        bool trackMoodScoresRefs,
      })
    >;
typedef $$PlaylistsTableCreateCompanionBuilder =
    PlaylistsCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      Value<String?> mood,
      required int createdAtMs,
      required int updatedAtMs,
      Value<PlaylistSortOption> sortBy,
      Value<bool> isSystem,
      Value<String?> remoteServerId,
      Value<String?> remotePlaylistId,
      Value<int> rowid,
    });
typedef $$PlaylistsTableUpdateCompanionBuilder =
    PlaylistsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String?> mood,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<PlaylistSortOption> sortBy,
      Value<bool> isSystem,
      Value<String?> remoteServerId,
      Value<String?> remotePlaylistId,
      Value<int> rowid,
    });

final class $$PlaylistsTableReferences
    extends BaseReferences<_$AppDatabase, $PlaylistsTable, Playlist> {
  $$PlaylistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaylistItemsTable, List<PlaylistItem>>
  _playlistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistItems,
    aliasName: 'playlists__id__playlist_items__playlist_id',
  );

  $$PlaylistItemsTableProcessedTableManager get playlistItemsRefs {
    final manager = $$PlaylistItemsTableTableManager(
      $_db,
      $_db.playlistItems,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_playlistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaylistArtworksTable, List<PlaylistArtwork>>
  _playlistArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistArtworks,
    aliasName: 'playlists__id__playlist_artworks__playlist_id',
  );

  $$PlaylistArtworksTableProcessedTableManager get playlistArtworksRefs {
    final manager = $$PlaylistArtworksTableTableManager(
      $_db,
      $_db.playlistArtworks,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playlistArtworksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlaylistsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlaylistSortOption, PlaylistSortOption, int>
  get sortBy => $composableBuilder(
    column: $table.sortBy,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteServerId => $composableBuilder(
    column: $table.remoteServerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remotePlaylistId => $composableBuilder(
    column: $table.remotePlaylistId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playlistItemsRefs(
    Expression<bool> Function($$PlaylistItemsTableFilterComposer f) f,
  ) {
    final $$PlaylistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableFilterComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playlistArtworksRefs(
    Expression<bool> Function($$PlaylistArtworksTableFilterComposer f) f,
  ) {
    final $$PlaylistArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistArtworks,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistArtworksTableFilterComposer(
            $db: $db,
            $table: $db.playlistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlaylistsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortBy => $composableBuilder(
    column: $table.sortBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteServerId => $composableBuilder(
    column: $table.remoteServerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remotePlaylistId => $composableBuilder(
    column: $table.remotePlaylistId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PlaylistSortOption, int> get sortBy =>
      $composableBuilder(column: $table.sortBy, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<String> get remoteServerId => $composableBuilder(
    column: $table.remoteServerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remotePlaylistId => $composableBuilder(
    column: $table.remotePlaylistId,
    builder: (column) => column,
  );

  Expression<T> playlistItemsRefs<T extends Object>(
    Expression<T> Function($$PlaylistItemsTableAnnotationComposer a) f,
  ) {
    final $$PlaylistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playlistArtworksRefs<T extends Object>(
    Expression<T> Function($$PlaylistArtworksTableAnnotationComposer a) f,
  ) {
    final $$PlaylistArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistArtworks,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlaylistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistsTable,
          Playlist,
          $$PlaylistsTableFilterComposer,
          $$PlaylistsTableOrderingComposer,
          $$PlaylistsTableAnnotationComposer,
          $$PlaylistsTableCreateCompanionBuilder,
          $$PlaylistsTableUpdateCompanionBuilder,
          (Playlist, $$PlaylistsTableReferences),
          Playlist,
          PrefetchHooks Function({
            bool playlistItemsRefs,
            bool playlistArtworksRefs,
          })
        > {
  $$PlaylistsTableTableManager(_$AppDatabase db, $PlaylistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<PlaylistSortOption> sortBy = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<String?> remoteServerId = const Value.absent(),
                Value<String?> remotePlaylistId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsCompanion(
                id: id,
                name: name,
                description: description,
                mood: mood,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                sortBy: sortBy,
                isSystem: isSystem,
                remoteServerId: remoteServerId,
                remotePlaylistId: remotePlaylistId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                required int createdAtMs,
                required int updatedAtMs,
                Value<PlaylistSortOption> sortBy = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<String?> remoteServerId = const Value.absent(),
                Value<String?> remotePlaylistId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsCompanion.insert(
                id: id,
                name: name,
                description: description,
                mood: mood,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                sortBy: sortBy,
                isSystem: isSystem,
                remoteServerId: remoteServerId,
                remotePlaylistId: remotePlaylistId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistsTable, Playlist>(table),
                  $$PlaylistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({playlistItemsRefs = false, playlistArtworksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (playlistItemsRefs) db.playlistItems,
                    if (playlistArtworksRefs) db.playlistArtworks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (playlistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Playlist,
                          $PlaylistsTable,
                          PlaylistItem,
                          $PlaylistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaylistsTableReferences
                              ._playlistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaylistsTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playlist_id',
                          typedResults: items,
                        ),
                      if (playlistArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Playlist,
                          $PlaylistsTable,
                          PlaylistArtwork,
                          $PlaylistArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaylistsTableReferences
                              ._playlistArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaylistsTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playlist_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlaylistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistsTable,
      Playlist,
      $$PlaylistsTableFilterComposer,
      $$PlaylistsTableOrderingComposer,
      $$PlaylistsTableAnnotationComposer,
      $$PlaylistsTableCreateCompanionBuilder,
      $$PlaylistsTableUpdateCompanionBuilder,
      (Playlist, $$PlaylistsTableReferences),
      Playlist,
      PrefetchHooks Function({
        bool playlistItemsRefs,
        bool playlistArtworksRefs,
      })
    >;
typedef $$PlaylistItemsTableCreateCompanionBuilder =
    PlaylistItemsCompanion Function({
      required String id,
      required String playlistId,
      required String trackId,
      required int position,
      Value<int> rowid,
    });
typedef $$PlaylistItemsTableUpdateCompanionBuilder =
    PlaylistItemsCompanion Function({
      Value<String> id,
      Value<String> playlistId,
      Value<String> trackId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$PlaylistItemsTableReferences
    extends BaseReferences<_$AppDatabase, $PlaylistItemsTable, PlaylistItem> {
  $$PlaylistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaylistsTable _playlistIdTable(_$AppDatabase db) =>
      db.playlists.createAlias('playlist_items__playlist_id__playlists__id');

  $$PlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<String>('playlist_id')!;

    final manager = $$PlaylistsTableTableManager(
      $_db,
      $_db.playlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('playlist_items__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaylistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaylistsTableFilterComposer get playlistId {
    final $$PlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaylistsTableOrderingComposer get playlistId {
    final $$PlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$PlaylistsTableAnnotationComposer get playlistId {
    final $$PlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistItemsTable,
          PlaylistItem,
          $$PlaylistItemsTableFilterComposer,
          $$PlaylistItemsTableOrderingComposer,
          $$PlaylistItemsTableAnnotationComposer,
          $$PlaylistItemsTableCreateCompanionBuilder,
          $$PlaylistItemsTableUpdateCompanionBuilder,
          (PlaylistItem, $$PlaylistItemsTableReferences),
          PlaylistItem,
          PrefetchHooks Function({bool playlistId, bool trackId})
        > {
  $$PlaylistItemsTableTableManager(_$AppDatabase db, $PlaylistItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> playlistId = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistItemsCompanion(
                id: id,
                playlistId: playlistId,
                trackId: trackId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String playlistId,
                required String trackId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => PlaylistItemsCompanion.insert(
                id: id,
                playlistId: playlistId,
                trackId: trackId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistItemsTable, PlaylistItem>(table),
                  $$PlaylistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false, trackId = false}) {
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
                    if (playlistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playlistId,
                                referencedTable: $$PlaylistItemsTableReferences
                                    ._playlistIdTable(db),
                                referencedColumn: $$PlaylistItemsTableReferences
                                    ._playlistIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable: $$PlaylistItemsTableReferences
                                    ._trackIdTable(db),
                                referencedColumn: $$PlaylistItemsTableReferences
                                    ._trackIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$PlaylistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistItemsTable,
      PlaylistItem,
      $$PlaylistItemsTableFilterComposer,
      $$PlaylistItemsTableOrderingComposer,
      $$PlaylistItemsTableAnnotationComposer,
      $$PlaylistItemsTableCreateCompanionBuilder,
      $$PlaylistItemsTableUpdateCompanionBuilder,
      (PlaylistItem, $$PlaylistItemsTableReferences),
      PlaylistItem,
      PrefetchHooks Function({bool playlistId, bool trackId})
    >;
typedef $$RemoteServersTableCreateCompanionBuilder =
    RemoteServersCompanion Function({
      required String id,
      required String name,
      required String host,
      Value<int> port,
      required String username,
      Value<String> remoteRoot,
      required int createdAtMs,
      Value<ServerType> serverType,
      Value<int> rowid,
    });
typedef $$RemoteServersTableUpdateCompanionBuilder =
    RemoteServersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> host,
      Value<int> port,
      Value<String> username,
      Value<String> remoteRoot,
      Value<int> createdAtMs,
      Value<ServerType> serverType,
      Value<int> rowid,
    });

final class $$RemoteServersTableReferences
    extends BaseReferences<_$AppDatabase, $RemoteServersTable, RemoteServer> {
  $$RemoteServersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DownloadJobsTable, List<DownloadJob>>
  _downloadJobsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.downloadJobs,
    aliasName: 'remote_servers__id__download_jobs__server_id',
  );

  $$DownloadJobsTableProcessedTableManager get downloadJobsRefs {
    final manager = $$DownloadJobsTableTableManager(
      $_db,
      $_db.downloadJobs,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_downloadJobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RemoteServersTableFilterComposer
    extends Composer<_$AppDatabase, $RemoteServersTable> {
  $$RemoteServersTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteRoot => $composableBuilder(
    column: $table.remoteRoot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ServerType, ServerType, int> get serverType =>
      $composableBuilder(
        column: $table.serverType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> downloadJobsRefs(
    Expression<bool> Function($$DownloadJobsTableFilterComposer f) f,
  ) {
    final $$DownloadJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.downloadJobs,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadJobsTableFilterComposer(
            $db: $db,
            $table: $db.downloadJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RemoteServersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemoteServersTable> {
  $$RemoteServersTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteRoot => $composableBuilder(
    column: $table.remoteRoot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverType => $composableBuilder(
    column: $table.serverType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemoteServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemoteServersTable> {
  $$RemoteServersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get remoteRoot => $composableBuilder(
    column: $table.remoteRoot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ServerType, int> get serverType =>
      $composableBuilder(
        column: $table.serverType,
        builder: (column) => column,
      );

  Expression<T> downloadJobsRefs<T extends Object>(
    Expression<T> Function($$DownloadJobsTableAnnotationComposer a) f,
  ) {
    final $$DownloadJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.downloadJobs,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.downloadJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RemoteServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemoteServersTable,
          RemoteServer,
          $$RemoteServersTableFilterComposer,
          $$RemoteServersTableOrderingComposer,
          $$RemoteServersTableAnnotationComposer,
          $$RemoteServersTableCreateCompanionBuilder,
          $$RemoteServersTableUpdateCompanionBuilder,
          (RemoteServer, $$RemoteServersTableReferences),
          RemoteServer,
          PrefetchHooks Function({bool downloadJobsRefs})
        > {
  $$RemoteServersTableTableManager(_$AppDatabase db, $RemoteServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemoteServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemoteServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemoteServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> remoteRoot = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<ServerType> serverType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemoteServersCompanion(
                id: id,
                name: name,
                host: host,
                port: port,
                username: username,
                remoteRoot: remoteRoot,
                createdAtMs: createdAtMs,
                serverType: serverType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String host,
                Value<int> port = const Value.absent(),
                required String username,
                Value<String> remoteRoot = const Value.absent(),
                required int createdAtMs,
                Value<ServerType> serverType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemoteServersCompanion.insert(
                id: id,
                name: name,
                host: host,
                port: port,
                username: username,
                remoteRoot: remoteRoot,
                createdAtMs: createdAtMs,
                serverType: serverType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemoteServersTable, RemoteServer>(table),
                  $$RemoteServersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({downloadJobsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (downloadJobsRefs) db.downloadJobs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (downloadJobsRefs)
                    await $_getPrefetchedDataByColumns<
                      RemoteServer,
                      $RemoteServersTable,
                      DownloadJob,
                      $DownloadJobsTable
                    >(
                      currentTable: table,
                      referencedTable: $$RemoteServersTableReferences
                          ._downloadJobsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RemoteServersTableReferences(
                            db,
                            table,
                            p0,
                          ).downloadJobsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'server_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RemoteServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemoteServersTable,
      RemoteServer,
      $$RemoteServersTableFilterComposer,
      $$RemoteServersTableOrderingComposer,
      $$RemoteServersTableAnnotationComposer,
      $$RemoteServersTableCreateCompanionBuilder,
      $$RemoteServersTableUpdateCompanionBuilder,
      (RemoteServer, $$RemoteServersTableReferences),
      RemoteServer,
      PrefetchHooks Function({bool downloadJobsRefs})
    >;
typedef $$DownloadJobsTableCreateCompanionBuilder =
    DownloadJobsCompanion Function({
      required String id,
      required String serverId,
      required String remotePath,
      Value<String?> displayName,
      required String localPath,
      required DownloadStatus status,
      Value<double> progress,
      Value<String?> errorMessage,
      Value<int> retryCount,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$DownloadJobsTableUpdateCompanionBuilder =
    DownloadJobsCompanion Function({
      Value<String> id,
      Value<String> serverId,
      Value<String> remotePath,
      Value<String?> displayName,
      Value<String> localPath,
      Value<DownloadStatus> status,
      Value<double> progress,
      Value<String?> errorMessage,
      Value<int> retryCount,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

final class $$DownloadJobsTableReferences
    extends BaseReferences<_$AppDatabase, $DownloadJobsTable, DownloadJob> {
  $$DownloadJobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RemoteServersTable _serverIdTable(_$AppDatabase db) => db
      .remoteServers
      .createAlias('download_jobs__server_id__remote_servers__id');

  $$RemoteServersTableProcessedTableManager get serverId {
    final $_column = $_itemColumn<String>('server_id')!;

    final manager = $$RemoteServersTableTableManager(
      $_db,
      $_db.remoteServers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DownloadJobsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadJobsTable> {
  $$DownloadJobsTableFilterComposer({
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

  ColumnFilters<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DownloadStatus, DownloadStatus, int>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$RemoteServersTableFilterComposer get serverId {
    final $$RemoteServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.remoteServers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemoteServersTableFilterComposer(
            $db: $db,
            $table: $db.remoteServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DownloadJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadJobsTable> {
  $$DownloadJobsTableOrderingComposer({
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

  ColumnOrderings<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemoteServersTableOrderingComposer get serverId {
    final $$RemoteServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.remoteServers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemoteServersTableOrderingComposer(
            $db: $db,
            $table: $db.remoteServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DownloadJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadJobsTable> {
  $$DownloadJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DownloadStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  $$RemoteServersTableAnnotationComposer get serverId {
    final $$RemoteServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.remoteServers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemoteServersTableAnnotationComposer(
            $db: $db,
            $table: $db.remoteServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DownloadJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadJobsTable,
          DownloadJob,
          $$DownloadJobsTableFilterComposer,
          $$DownloadJobsTableOrderingComposer,
          $$DownloadJobsTableAnnotationComposer,
          $$DownloadJobsTableCreateCompanionBuilder,
          $$DownloadJobsTableUpdateCompanionBuilder,
          (DownloadJob, $$DownloadJobsTableReferences),
          DownloadJob,
          PrefetchHooks Function({bool serverId})
        > {
  $$DownloadJobsTableTableManager(_$AppDatabase db, $DownloadJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> serverId = const Value.absent(),
                Value<String> remotePath = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<DownloadStatus> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadJobsCompanion(
                id: id,
                serverId: serverId,
                remotePath: remotePath,
                displayName: displayName,
                localPath: localPath,
                status: status,
                progress: progress,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String serverId,
                required String remotePath,
                Value<String?> displayName = const Value.absent(),
                required String localPath,
                required DownloadStatus status,
                Value<double> progress = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                required int createdAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => DownloadJobsCompanion.insert(
                id: id,
                serverId: serverId,
                remotePath: remotePath,
                displayName: displayName,
                localPath: localPath,
                status: status,
                progress: progress,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadJobsTable, DownloadJob>(table),
                  $$DownloadJobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({serverId = false}) {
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
                    if (serverId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.serverId,
                                referencedTable: $$DownloadJobsTableReferences
                                    ._serverIdTable(db),
                                referencedColumn: $$DownloadJobsTableReferences
                                    ._serverIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$DownloadJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadJobsTable,
      DownloadJob,
      $$DownloadJobsTableFilterComposer,
      $$DownloadJobsTableOrderingComposer,
      $$DownloadJobsTableAnnotationComposer,
      $$DownloadJobsTableCreateCompanionBuilder,
      $$DownloadJobsTableUpdateCompanionBuilder,
      (DownloadJob, $$DownloadJobsTableReferences),
      DownloadJob,
      PrefetchHooks Function({bool serverId})
    >;
typedef $$PlayerSettingsTableCreateCompanionBuilder =
    PlayerSettingsCompanion Function({
      required String id,
      Value<VisualizerStyle> visualizerStyle,
      Value<bool> shuffleEnabled,
      Value<RepeatMode> repeatMode,
      Value<ThemePreference> themePreference,
      Value<AppThemeScheme> themeScheme,
      Value<String?> localeOverride,
      Value<int> maxConcurrentDownloads,
      Value<bool> resumePlayback,
      Value<bool> crossfade,
      Value<bool> normalizeVolume,
      Value<NormalizationLevel> normalizationLevel,
      Value<AppDensity> density,
      Value<LayoutMode> layoutMode,
      Value<OrientationLock> orientationLock,
      Value<LibraryGroupingMode> libraryGrouping,
      Value<bool> hideIncompatibleRemoteFiles,
      Value<bool> crashlyticsEnabled,
      Value<bool> crashlyticsPrompted,
      Value<bool> autoRegenerateMoodPlaylists,
      Value<AudioQuality> streamingQuality,
      Value<AudioQuality> downloadQuality,
      Value<bool> downloadOverWifiOnly,
      Value<bool> downloadNotificationsEnabled,
      Value<DownloadNotificationStyle> downloadNotificationStyle,
      Value<bool> rssAutoCheckEnabled,
      Value<RssCheckInterval> rssCheckInterval,
      Value<bool> rssNotifyNewEpisodesEnabled,
      Value<bool> rssAutoDownloadNewEpisodesEnabled,
      Value<bool> rssPreferSkipRewindControls,
      Value<bool> deleteCompletedPodcastDownloads,
      Value<AutoOffloadDuration> autoOffloadDuration,
      Value<DownloadStorageLimit> downloadStorageLimit,
      Value<bool> equalizerEnabled,
      Value<String> equalizerPreset,
      Value<String> equalizerBands,
      Value<double> bassBoost,
      Value<double> trebleBoost,
      Value<String> customEqualizerPresets,
      Value<bool> offlineOnlyWhenNoWifi,
      Value<OfflineOnlyDuration> offlineOnlyDuration,
      Value<int?> offlineOnlyExpiresAtMs,
      Value<bool> lastFmEnabled,
      Value<bool> listenBrainzEnabled,
      Value<bool> scrobblePodcasts,
      Value<bool> scrobbleWifiOnly,
      Value<int> rowid,
    });
typedef $$PlayerSettingsTableUpdateCompanionBuilder =
    PlayerSettingsCompanion Function({
      Value<String> id,
      Value<VisualizerStyle> visualizerStyle,
      Value<bool> shuffleEnabled,
      Value<RepeatMode> repeatMode,
      Value<ThemePreference> themePreference,
      Value<AppThemeScheme> themeScheme,
      Value<String?> localeOverride,
      Value<int> maxConcurrentDownloads,
      Value<bool> resumePlayback,
      Value<bool> crossfade,
      Value<bool> normalizeVolume,
      Value<NormalizationLevel> normalizationLevel,
      Value<AppDensity> density,
      Value<LayoutMode> layoutMode,
      Value<OrientationLock> orientationLock,
      Value<LibraryGroupingMode> libraryGrouping,
      Value<bool> hideIncompatibleRemoteFiles,
      Value<bool> crashlyticsEnabled,
      Value<bool> crashlyticsPrompted,
      Value<bool> autoRegenerateMoodPlaylists,
      Value<AudioQuality> streamingQuality,
      Value<AudioQuality> downloadQuality,
      Value<bool> downloadOverWifiOnly,
      Value<bool> downloadNotificationsEnabled,
      Value<DownloadNotificationStyle> downloadNotificationStyle,
      Value<bool> rssAutoCheckEnabled,
      Value<RssCheckInterval> rssCheckInterval,
      Value<bool> rssNotifyNewEpisodesEnabled,
      Value<bool> rssAutoDownloadNewEpisodesEnabled,
      Value<bool> rssPreferSkipRewindControls,
      Value<bool> deleteCompletedPodcastDownloads,
      Value<AutoOffloadDuration> autoOffloadDuration,
      Value<DownloadStorageLimit> downloadStorageLimit,
      Value<bool> equalizerEnabled,
      Value<String> equalizerPreset,
      Value<String> equalizerBands,
      Value<double> bassBoost,
      Value<double> trebleBoost,
      Value<String> customEqualizerPresets,
      Value<bool> offlineOnlyWhenNoWifi,
      Value<OfflineOnlyDuration> offlineOnlyDuration,
      Value<int?> offlineOnlyExpiresAtMs,
      Value<bool> lastFmEnabled,
      Value<bool> listenBrainzEnabled,
      Value<bool> scrobblePodcasts,
      Value<bool> scrobbleWifiOnly,
      Value<int> rowid,
    });

class $$PlayerSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerSettingsTable> {
  $$PlayerSettingsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<VisualizerStyle, VisualizerStyle, int>
  get visualizerStyle => $composableBuilder(
    column: $table.visualizerStyle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get shuffleEnabled => $composableBuilder(
    column: $table.shuffleEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RepeatMode, RepeatMode, int> get repeatMode =>
      $composableBuilder(
        column: $table.repeatMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ThemePreference, ThemePreference, int>
  get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AppThemeScheme, AppThemeScheme, int>
  get themeScheme => $composableBuilder(
    column: $table.themeScheme,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get localeOverride => $composableBuilder(
    column: $table.localeOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxConcurrentDownloads => $composableBuilder(
    column: $table.maxConcurrentDownloads,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resumePlayback => $composableBuilder(
    column: $table.resumePlayback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get crossfade => $composableBuilder(
    column: $table.crossfade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get normalizeVolume => $composableBuilder(
    column: $table.normalizeVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NormalizationLevel, NormalizationLevel, int>
  get normalizationLevel => $composableBuilder(
    column: $table.normalizationLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AppDensity, AppDensity, int> get density =>
      $composableBuilder(
        column: $table.density,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LayoutMode, LayoutMode, int> get layoutMode =>
      $composableBuilder(
        column: $table.layoutMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<OrientationLock, OrientationLock, int>
  get orientationLock => $composableBuilder(
    column: $table.orientationLock,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LibraryGroupingMode, LibraryGroupingMode, int>
  get libraryGrouping => $composableBuilder(
    column: $table.libraryGrouping,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get hideIncompatibleRemoteFiles => $composableBuilder(
    column: $table.hideIncompatibleRemoteFiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get crashlyticsEnabled => $composableBuilder(
    column: $table.crashlyticsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get crashlyticsPrompted => $composableBuilder(
    column: $table.crashlyticsPrompted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoRegenerateMoodPlaylists => $composableBuilder(
    column: $table.autoRegenerateMoodPlaylists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AudioQuality, AudioQuality, int>
  get streamingQuality => $composableBuilder(
    column: $table.streamingQuality,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AudioQuality, AudioQuality, int>
  get downloadQuality => $composableBuilder(
    column: $table.downloadQuality,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get downloadOverWifiOnly => $composableBuilder(
    column: $table.downloadOverWifiOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get downloadNotificationsEnabled => $composableBuilder(
    column: $table.downloadNotificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    DownloadNotificationStyle,
    DownloadNotificationStyle,
    int
  >
  get downloadNotificationStyle => $composableBuilder(
    column: $table.downloadNotificationStyle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get rssAutoCheckEnabled => $composableBuilder(
    column: $table.rssAutoCheckEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RssCheckInterval, RssCheckInterval, int>
  get rssCheckInterval => $composableBuilder(
    column: $table.rssCheckInterval,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get rssNotifyNewEpisodesEnabled => $composableBuilder(
    column: $table.rssNotifyNewEpisodesEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rssAutoDownloadNewEpisodesEnabled =>
      $composableBuilder(
        column: $table.rssAutoDownloadNewEpisodesEnabled,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<bool> get rssPreferSkipRewindControls => $composableBuilder(
    column: $table.rssPreferSkipRewindControls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleteCompletedPodcastDownloads => $composableBuilder(
    column: $table.deleteCompletedPodcastDownloads,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AutoOffloadDuration, AutoOffloadDuration, int>
  get autoOffloadDuration => $composableBuilder(
    column: $table.autoOffloadDuration,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    DownloadStorageLimit,
    DownloadStorageLimit,
    int
  >
  get downloadStorageLimit => $composableBuilder(
    column: $table.downloadStorageLimit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get equalizerEnabled => $composableBuilder(
    column: $table.equalizerEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equalizerPreset => $composableBuilder(
    column: $table.equalizerPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equalizerBands => $composableBuilder(
    column: $table.equalizerBands,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bassBoost => $composableBuilder(
    column: $table.bassBoost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trebleBoost => $composableBuilder(
    column: $table.trebleBoost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customEqualizerPresets => $composableBuilder(
    column: $table.customEqualizerPresets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get offlineOnlyWhenNoWifi => $composableBuilder(
    column: $table.offlineOnlyWhenNoWifi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OfflineOnlyDuration, OfflineOnlyDuration, int>
  get offlineOnlyDuration => $composableBuilder(
    column: $table.offlineOnlyDuration,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get offlineOnlyExpiresAtMs => $composableBuilder(
    column: $table.offlineOnlyExpiresAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lastFmEnabled => $composableBuilder(
    column: $table.lastFmEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get listenBrainzEnabled => $composableBuilder(
    column: $table.listenBrainzEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scrobblePodcasts => $composableBuilder(
    column: $table.scrobblePodcasts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scrobbleWifiOnly => $composableBuilder(
    column: $table.scrobbleWifiOnly,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerSettingsTable> {
  $$PlayerSettingsTableOrderingComposer({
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

  ColumnOrderings<int> get visualizerStyle => $composableBuilder(
    column: $table.visualizerStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shuffleEnabled => $composableBuilder(
    column: $table.shuffleEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatMode => $composableBuilder(
    column: $table.repeatMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get themeScheme => $composableBuilder(
    column: $table.themeScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeOverride => $composableBuilder(
    column: $table.localeOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxConcurrentDownloads => $composableBuilder(
    column: $table.maxConcurrentDownloads,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resumePlayback => $composableBuilder(
    column: $table.resumePlayback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get crossfade => $composableBuilder(
    column: $table.crossfade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get normalizeVolume => $composableBuilder(
    column: $table.normalizeVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get normalizationLevel => $composableBuilder(
    column: $table.normalizationLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get layoutMode => $composableBuilder(
    column: $table.layoutMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orientationLock => $composableBuilder(
    column: $table.orientationLock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get libraryGrouping => $composableBuilder(
    column: $table.libraryGrouping,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideIncompatibleRemoteFiles => $composableBuilder(
    column: $table.hideIncompatibleRemoteFiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get crashlyticsEnabled => $composableBuilder(
    column: $table.crashlyticsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get crashlyticsPrompted => $composableBuilder(
    column: $table.crashlyticsPrompted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoRegenerateMoodPlaylists => $composableBuilder(
    column: $table.autoRegenerateMoodPlaylists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streamingQuality => $composableBuilder(
    column: $table.streamingQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadQuality => $composableBuilder(
    column: $table.downloadQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get downloadOverWifiOnly => $composableBuilder(
    column: $table.downloadOverWifiOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get downloadNotificationsEnabled => $composableBuilder(
    column: $table.downloadNotificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadNotificationStyle => $composableBuilder(
    column: $table.downloadNotificationStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rssAutoCheckEnabled => $composableBuilder(
    column: $table.rssAutoCheckEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rssCheckInterval => $composableBuilder(
    column: $table.rssCheckInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rssNotifyNewEpisodesEnabled => $composableBuilder(
    column: $table.rssNotifyNewEpisodesEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rssAutoDownloadNewEpisodesEnabled =>
      $composableBuilder(
        column: $table.rssAutoDownloadNewEpisodesEnabled,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get rssPreferSkipRewindControls => $composableBuilder(
    column: $table.rssPreferSkipRewindControls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleteCompletedPodcastDownloads =>
      $composableBuilder(
        column: $table.deleteCompletedPodcastDownloads,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<int> get autoOffloadDuration => $composableBuilder(
    column: $table.autoOffloadDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadStorageLimit => $composableBuilder(
    column: $table.downloadStorageLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get equalizerEnabled => $composableBuilder(
    column: $table.equalizerEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equalizerPreset => $composableBuilder(
    column: $table.equalizerPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equalizerBands => $composableBuilder(
    column: $table.equalizerBands,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bassBoost => $composableBuilder(
    column: $table.bassBoost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trebleBoost => $composableBuilder(
    column: $table.trebleBoost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customEqualizerPresets => $composableBuilder(
    column: $table.customEqualizerPresets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get offlineOnlyWhenNoWifi => $composableBuilder(
    column: $table.offlineOnlyWhenNoWifi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offlineOnlyDuration => $composableBuilder(
    column: $table.offlineOnlyDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offlineOnlyExpiresAtMs => $composableBuilder(
    column: $table.offlineOnlyExpiresAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lastFmEnabled => $composableBuilder(
    column: $table.lastFmEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get listenBrainzEnabled => $composableBuilder(
    column: $table.listenBrainzEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scrobblePodcasts => $composableBuilder(
    column: $table.scrobblePodcasts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scrobbleWifiOnly => $composableBuilder(
    column: $table.scrobbleWifiOnly,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerSettingsTable> {
  $$PlayerSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VisualizerStyle, int> get visualizerStyle =>
      $composableBuilder(
        column: $table.visualizerStyle,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get shuffleEnabled => $composableBuilder(
    column: $table.shuffleEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RepeatMode, int> get repeatMode =>
      $composableBuilder(
        column: $table.repeatMode,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ThemePreference, int> get themePreference =>
      $composableBuilder(
        column: $table.themePreference,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AppThemeScheme, int> get themeScheme =>
      $composableBuilder(
        column: $table.themeScheme,
        builder: (column) => column,
      );

  GeneratedColumn<String> get localeOverride => $composableBuilder(
    column: $table.localeOverride,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxConcurrentDownloads => $composableBuilder(
    column: $table.maxConcurrentDownloads,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get resumePlayback => $composableBuilder(
    column: $table.resumePlayback,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get crossfade =>
      $composableBuilder(column: $table.crossfade, builder: (column) => column);

  GeneratedColumn<bool> get normalizeVolume => $composableBuilder(
    column: $table.normalizeVolume,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NormalizationLevel, int>
  get normalizationLevel => $composableBuilder(
    column: $table.normalizationLevel,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AppDensity, int> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LayoutMode, int> get layoutMode =>
      $composableBuilder(
        column: $table.layoutMode,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<OrientationLock, int> get orientationLock =>
      $composableBuilder(
        column: $table.orientationLock,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LibraryGroupingMode, int>
  get libraryGrouping => $composableBuilder(
    column: $table.libraryGrouping,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hideIncompatibleRemoteFiles => $composableBuilder(
    column: $table.hideIncompatibleRemoteFiles,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get crashlyticsEnabled => $composableBuilder(
    column: $table.crashlyticsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get crashlyticsPrompted => $composableBuilder(
    column: $table.crashlyticsPrompted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoRegenerateMoodPlaylists => $composableBuilder(
    column: $table.autoRegenerateMoodPlaylists,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AudioQuality, int> get streamingQuality =>
      $composableBuilder(
        column: $table.streamingQuality,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AudioQuality, int> get downloadQuality =>
      $composableBuilder(
        column: $table.downloadQuality,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get downloadOverWifiOnly => $composableBuilder(
    column: $table.downloadOverWifiOnly,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get downloadNotificationsEnabled => $composableBuilder(
    column: $table.downloadNotificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DownloadNotificationStyle, int>
  get downloadNotificationStyle => $composableBuilder(
    column: $table.downloadNotificationStyle,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get rssAutoCheckEnabled => $composableBuilder(
    column: $table.rssAutoCheckEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RssCheckInterval, int>
  get rssCheckInterval => $composableBuilder(
    column: $table.rssCheckInterval,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get rssNotifyNewEpisodesEnabled => $composableBuilder(
    column: $table.rssNotifyNewEpisodesEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get rssAutoDownloadNewEpisodesEnabled =>
      $composableBuilder(
        column: $table.rssAutoDownloadNewEpisodesEnabled,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get rssPreferSkipRewindControls => $composableBuilder(
    column: $table.rssPreferSkipRewindControls,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleteCompletedPodcastDownloads =>
      $composableBuilder(
        column: $table.deleteCompletedPodcastDownloads,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AutoOffloadDuration, int>
  get autoOffloadDuration => $composableBuilder(
    column: $table.autoOffloadDuration,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DownloadStorageLimit, int>
  get downloadStorageLimit => $composableBuilder(
    column: $table.downloadStorageLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get equalizerEnabled => $composableBuilder(
    column: $table.equalizerEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equalizerPreset => $composableBuilder(
    column: $table.equalizerPreset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equalizerBands => $composableBuilder(
    column: $table.equalizerBands,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bassBoost =>
      $composableBuilder(column: $table.bassBoost, builder: (column) => column);

  GeneratedColumn<double> get trebleBoost => $composableBuilder(
    column: $table.trebleBoost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customEqualizerPresets => $composableBuilder(
    column: $table.customEqualizerPresets,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get offlineOnlyWhenNoWifi => $composableBuilder(
    column: $table.offlineOnlyWhenNoWifi,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OfflineOnlyDuration, int>
  get offlineOnlyDuration => $composableBuilder(
    column: $table.offlineOnlyDuration,
    builder: (column) => column,
  );

  GeneratedColumn<int> get offlineOnlyExpiresAtMs => $composableBuilder(
    column: $table.offlineOnlyExpiresAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lastFmEnabled => $composableBuilder(
    column: $table.lastFmEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get listenBrainzEnabled => $composableBuilder(
    column: $table.listenBrainzEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scrobblePodcasts => $composableBuilder(
    column: $table.scrobblePodcasts,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scrobbleWifiOnly => $composableBuilder(
    column: $table.scrobbleWifiOnly,
    builder: (column) => column,
  );
}

class $$PlayerSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerSettingsTable,
          PlayerSetting,
          $$PlayerSettingsTableFilterComposer,
          $$PlayerSettingsTableOrderingComposer,
          $$PlayerSettingsTableAnnotationComposer,
          $$PlayerSettingsTableCreateCompanionBuilder,
          $$PlayerSettingsTableUpdateCompanionBuilder,
          (
            PlayerSetting,
            BaseReferences<_$AppDatabase, $PlayerSettingsTable, PlayerSetting>,
          ),
          PlayerSetting,
          PrefetchHooks Function()
        > {
  $$PlayerSettingsTableTableManager(
    _$AppDatabase db,
    $PlayerSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<VisualizerStyle> visualizerStyle = const Value.absent(),
                Value<bool> shuffleEnabled = const Value.absent(),
                Value<RepeatMode> repeatMode = const Value.absent(),
                Value<ThemePreference> themePreference = const Value.absent(),
                Value<AppThemeScheme> themeScheme = const Value.absent(),
                Value<String?> localeOverride = const Value.absent(),
                Value<int> maxConcurrentDownloads = const Value.absent(),
                Value<bool> resumePlayback = const Value.absent(),
                Value<bool> crossfade = const Value.absent(),
                Value<bool> normalizeVolume = const Value.absent(),
                Value<NormalizationLevel> normalizationLevel =
                    const Value.absent(),
                Value<AppDensity> density = const Value.absent(),
                Value<LayoutMode> layoutMode = const Value.absent(),
                Value<OrientationLock> orientationLock = const Value.absent(),
                Value<LibraryGroupingMode> libraryGrouping =
                    const Value.absent(),
                Value<bool> hideIncompatibleRemoteFiles = const Value.absent(),
                Value<bool> crashlyticsEnabled = const Value.absent(),
                Value<bool> crashlyticsPrompted = const Value.absent(),
                Value<bool> autoRegenerateMoodPlaylists = const Value.absent(),
                Value<AudioQuality> streamingQuality = const Value.absent(),
                Value<AudioQuality> downloadQuality = const Value.absent(),
                Value<bool> downloadOverWifiOnly = const Value.absent(),
                Value<bool> downloadNotificationsEnabled = const Value.absent(),
                Value<DownloadNotificationStyle> downloadNotificationStyle =
                    const Value.absent(),
                Value<bool> rssAutoCheckEnabled = const Value.absent(),
                Value<RssCheckInterval> rssCheckInterval = const Value.absent(),
                Value<bool> rssNotifyNewEpisodesEnabled = const Value.absent(),
                Value<bool> rssAutoDownloadNewEpisodesEnabled =
                    const Value.absent(),
                Value<bool> rssPreferSkipRewindControls = const Value.absent(),
                Value<bool> deleteCompletedPodcastDownloads =
                    const Value.absent(),
                Value<AutoOffloadDuration> autoOffloadDuration =
                    const Value.absent(),
                Value<DownloadStorageLimit> downloadStorageLimit =
                    const Value.absent(),
                Value<bool> equalizerEnabled = const Value.absent(),
                Value<String> equalizerPreset = const Value.absent(),
                Value<String> equalizerBands = const Value.absent(),
                Value<double> bassBoost = const Value.absent(),
                Value<double> trebleBoost = const Value.absent(),
                Value<String> customEqualizerPresets = const Value.absent(),
                Value<bool> offlineOnlyWhenNoWifi = const Value.absent(),
                Value<OfflineOnlyDuration> offlineOnlyDuration =
                    const Value.absent(),
                Value<int?> offlineOnlyExpiresAtMs = const Value.absent(),
                Value<bool> lastFmEnabled = const Value.absent(),
                Value<bool> listenBrainzEnabled = const Value.absent(),
                Value<bool> scrobblePodcasts = const Value.absent(),
                Value<bool> scrobbleWifiOnly = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerSettingsCompanion(
                id: id,
                visualizerStyle: visualizerStyle,
                shuffleEnabled: shuffleEnabled,
                repeatMode: repeatMode,
                themePreference: themePreference,
                themeScheme: themeScheme,
                localeOverride: localeOverride,
                maxConcurrentDownloads: maxConcurrentDownloads,
                resumePlayback: resumePlayback,
                crossfade: crossfade,
                normalizeVolume: normalizeVolume,
                normalizationLevel: normalizationLevel,
                density: density,
                layoutMode: layoutMode,
                orientationLock: orientationLock,
                libraryGrouping: libraryGrouping,
                hideIncompatibleRemoteFiles: hideIncompatibleRemoteFiles,
                crashlyticsEnabled: crashlyticsEnabled,
                crashlyticsPrompted: crashlyticsPrompted,
                autoRegenerateMoodPlaylists: autoRegenerateMoodPlaylists,
                streamingQuality: streamingQuality,
                downloadQuality: downloadQuality,
                downloadOverWifiOnly: downloadOverWifiOnly,
                downloadNotificationsEnabled: downloadNotificationsEnabled,
                downloadNotificationStyle: downloadNotificationStyle,
                rssAutoCheckEnabled: rssAutoCheckEnabled,
                rssCheckInterval: rssCheckInterval,
                rssNotifyNewEpisodesEnabled: rssNotifyNewEpisodesEnabled,
                rssAutoDownloadNewEpisodesEnabled:
                    rssAutoDownloadNewEpisodesEnabled,
                rssPreferSkipRewindControls: rssPreferSkipRewindControls,
                deleteCompletedPodcastDownloads:
                    deleteCompletedPodcastDownloads,
                autoOffloadDuration: autoOffloadDuration,
                downloadStorageLimit: downloadStorageLimit,
                equalizerEnabled: equalizerEnabled,
                equalizerPreset: equalizerPreset,
                equalizerBands: equalizerBands,
                bassBoost: bassBoost,
                trebleBoost: trebleBoost,
                customEqualizerPresets: customEqualizerPresets,
                offlineOnlyWhenNoWifi: offlineOnlyWhenNoWifi,
                offlineOnlyDuration: offlineOnlyDuration,
                offlineOnlyExpiresAtMs: offlineOnlyExpiresAtMs,
                lastFmEnabled: lastFmEnabled,
                listenBrainzEnabled: listenBrainzEnabled,
                scrobblePodcasts: scrobblePodcasts,
                scrobbleWifiOnly: scrobbleWifiOnly,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<VisualizerStyle> visualizerStyle = const Value.absent(),
                Value<bool> shuffleEnabled = const Value.absent(),
                Value<RepeatMode> repeatMode = const Value.absent(),
                Value<ThemePreference> themePreference = const Value.absent(),
                Value<AppThemeScheme> themeScheme = const Value.absent(),
                Value<String?> localeOverride = const Value.absent(),
                Value<int> maxConcurrentDownloads = const Value.absent(),
                Value<bool> resumePlayback = const Value.absent(),
                Value<bool> crossfade = const Value.absent(),
                Value<bool> normalizeVolume = const Value.absent(),
                Value<NormalizationLevel> normalizationLevel =
                    const Value.absent(),
                Value<AppDensity> density = const Value.absent(),
                Value<LayoutMode> layoutMode = const Value.absent(),
                Value<OrientationLock> orientationLock = const Value.absent(),
                Value<LibraryGroupingMode> libraryGrouping =
                    const Value.absent(),
                Value<bool> hideIncompatibleRemoteFiles = const Value.absent(),
                Value<bool> crashlyticsEnabled = const Value.absent(),
                Value<bool> crashlyticsPrompted = const Value.absent(),
                Value<bool> autoRegenerateMoodPlaylists = const Value.absent(),
                Value<AudioQuality> streamingQuality = const Value.absent(),
                Value<AudioQuality> downloadQuality = const Value.absent(),
                Value<bool> downloadOverWifiOnly = const Value.absent(),
                Value<bool> downloadNotificationsEnabled = const Value.absent(),
                Value<DownloadNotificationStyle> downloadNotificationStyle =
                    const Value.absent(),
                Value<bool> rssAutoCheckEnabled = const Value.absent(),
                Value<RssCheckInterval> rssCheckInterval = const Value.absent(),
                Value<bool> rssNotifyNewEpisodesEnabled = const Value.absent(),
                Value<bool> rssAutoDownloadNewEpisodesEnabled =
                    const Value.absent(),
                Value<bool> rssPreferSkipRewindControls = const Value.absent(),
                Value<bool> deleteCompletedPodcastDownloads =
                    const Value.absent(),
                Value<AutoOffloadDuration> autoOffloadDuration =
                    const Value.absent(),
                Value<DownloadStorageLimit> downloadStorageLimit =
                    const Value.absent(),
                Value<bool> equalizerEnabled = const Value.absent(),
                Value<String> equalizerPreset = const Value.absent(),
                Value<String> equalizerBands = const Value.absent(),
                Value<double> bassBoost = const Value.absent(),
                Value<double> trebleBoost = const Value.absent(),
                Value<String> customEqualizerPresets = const Value.absent(),
                Value<bool> offlineOnlyWhenNoWifi = const Value.absent(),
                Value<OfflineOnlyDuration> offlineOnlyDuration =
                    const Value.absent(),
                Value<int?> offlineOnlyExpiresAtMs = const Value.absent(),
                Value<bool> lastFmEnabled = const Value.absent(),
                Value<bool> listenBrainzEnabled = const Value.absent(),
                Value<bool> scrobblePodcasts = const Value.absent(),
                Value<bool> scrobbleWifiOnly = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerSettingsCompanion.insert(
                id: id,
                visualizerStyle: visualizerStyle,
                shuffleEnabled: shuffleEnabled,
                repeatMode: repeatMode,
                themePreference: themePreference,
                themeScheme: themeScheme,
                localeOverride: localeOverride,
                maxConcurrentDownloads: maxConcurrentDownloads,
                resumePlayback: resumePlayback,
                crossfade: crossfade,
                normalizeVolume: normalizeVolume,
                normalizationLevel: normalizationLevel,
                density: density,
                layoutMode: layoutMode,
                orientationLock: orientationLock,
                libraryGrouping: libraryGrouping,
                hideIncompatibleRemoteFiles: hideIncompatibleRemoteFiles,
                crashlyticsEnabled: crashlyticsEnabled,
                crashlyticsPrompted: crashlyticsPrompted,
                autoRegenerateMoodPlaylists: autoRegenerateMoodPlaylists,
                streamingQuality: streamingQuality,
                downloadQuality: downloadQuality,
                downloadOverWifiOnly: downloadOverWifiOnly,
                downloadNotificationsEnabled: downloadNotificationsEnabled,
                downloadNotificationStyle: downloadNotificationStyle,
                rssAutoCheckEnabled: rssAutoCheckEnabled,
                rssCheckInterval: rssCheckInterval,
                rssNotifyNewEpisodesEnabled: rssNotifyNewEpisodesEnabled,
                rssAutoDownloadNewEpisodesEnabled:
                    rssAutoDownloadNewEpisodesEnabled,
                rssPreferSkipRewindControls: rssPreferSkipRewindControls,
                deleteCompletedPodcastDownloads:
                    deleteCompletedPodcastDownloads,
                autoOffloadDuration: autoOffloadDuration,
                downloadStorageLimit: downloadStorageLimit,
                equalizerEnabled: equalizerEnabled,
                equalizerPreset: equalizerPreset,
                equalizerBands: equalizerBands,
                bassBoost: bassBoost,
                trebleBoost: trebleBoost,
                customEqualizerPresets: customEqualizerPresets,
                offlineOnlyWhenNoWifi: offlineOnlyWhenNoWifi,
                offlineOnlyDuration: offlineOnlyDuration,
                offlineOnlyExpiresAtMs: offlineOnlyExpiresAtMs,
                lastFmEnabled: lastFmEnabled,
                listenBrainzEnabled: listenBrainzEnabled,
                scrobblePodcasts: scrobblePodcasts,
                scrobbleWifiOnly: scrobbleWifiOnly,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerSettingsTable, PlayerSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlayerSettingsTable,
                    PlayerSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerSettingsTable,
      PlayerSetting,
      $$PlayerSettingsTableFilterComposer,
      $$PlayerSettingsTableOrderingComposer,
      $$PlayerSettingsTableAnnotationComposer,
      $$PlayerSettingsTableCreateCompanionBuilder,
      $$PlayerSettingsTableUpdateCompanionBuilder,
      (
        PlayerSetting,
        BaseReferences<_$AppDatabase, $PlayerSettingsTable, PlayerSetting>,
      ),
      PlayerSetting,
      PrefetchHooks Function()
    >;
typedef $$ArtistMetadataTableCreateCompanionBuilder =
    ArtistMetadataCompanion Function({
      required String artistName,
      Value<String?> linkUrl,
      Value<String?> bio,
      Value<int> rowid,
    });
typedef $$ArtistMetadataTableUpdateCompanionBuilder =
    ArtistMetadataCompanion Function({
      Value<String> artistName,
      Value<String?> linkUrl,
      Value<String?> bio,
      Value<int> rowid,
    });

class $$ArtistMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $ArtistMetadataTable> {
  $$ArtistMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkUrl => $composableBuilder(
    column: $table.linkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArtistMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtistMetadataTable> {
  $$ArtistMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkUrl => $composableBuilder(
    column: $table.linkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtistMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtistMetadataTable> {
  $$ArtistMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkUrl =>
      $composableBuilder(column: $table.linkUrl, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);
}

class $$ArtistMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtistMetadataTable,
          ArtistMetadataData,
          $$ArtistMetadataTableFilterComposer,
          $$ArtistMetadataTableOrderingComposer,
          $$ArtistMetadataTableAnnotationComposer,
          $$ArtistMetadataTableCreateCompanionBuilder,
          $$ArtistMetadataTableUpdateCompanionBuilder,
          (
            ArtistMetadataData,
            BaseReferences<
              _$AppDatabase,
              $ArtistMetadataTable,
              ArtistMetadataData
            >,
          ),
          ArtistMetadataData,
          PrefetchHooks Function()
        > {
  $$ArtistMetadataTableTableManager(
    _$AppDatabase db,
    $ArtistMetadataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtistMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtistMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtistMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> artistName = const Value.absent(),
                Value<String?> linkUrl = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistMetadataCompanion(
                artistName: artistName,
                linkUrl: linkUrl,
                bio: bio,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String artistName,
                Value<String?> linkUrl = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistMetadataCompanion.insert(
                artistName: artistName,
                linkUrl: linkUrl,
                bio: bio,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArtistMetadataTable, ArtistMetadataData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ArtistMetadataTable,
                    ArtistMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtistMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtistMetadataTable,
      ArtistMetadataData,
      $$ArtistMetadataTableFilterComposer,
      $$ArtistMetadataTableOrderingComposer,
      $$ArtistMetadataTableAnnotationComposer,
      $$ArtistMetadataTableCreateCompanionBuilder,
      $$ArtistMetadataTableUpdateCompanionBuilder,
      (
        ArtistMetadataData,
        BaseReferences<_$AppDatabase, $ArtistMetadataTable, ArtistMetadataData>,
      ),
      ArtistMetadataData,
      PrefetchHooks Function()
    >;
typedef $$GenresTableCreateCompanionBuilder =
    GenresCompanion Function({
      required String id,
      required String name,
      Value<int> rowid,
    });
typedef $$GenresTableUpdateCompanionBuilder =
    GenresCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> rowid,
    });

final class $$GenresTableReferences
    extends BaseReferences<_$AppDatabase, $GenresTable, Genre> {
  $$GenresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrackGenresTable, List<TrackGenre>>
  _trackGenresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackGenres,
    aliasName: 'genres__id__track_genres__genre_id',
  );

  $$TrackGenresTableProcessedTableManager get trackGenresRefs {
    final manager = $$TrackGenresTableTableManager(
      $_db,
      $_db.trackGenres,
    ).filter((f) => f.genreId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackGenresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GenresTableFilterComposer
    extends Composer<_$AppDatabase, $GenresTable> {
  $$GenresTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trackGenresRefs(
    Expression<bool> Function($$TrackGenresTableFilterComposer f) f,
  ) {
    final $$TrackGenresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackGenres,
      getReferencedColumn: (t) => t.genreId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackGenresTableFilterComposer(
            $db: $db,
            $table: $db.trackGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GenresTableOrderingComposer
    extends Composer<_$AppDatabase, $GenresTable> {
  $$GenresTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GenresTableAnnotationComposer
    extends Composer<_$AppDatabase, $GenresTable> {
  $$GenresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> trackGenresRefs<T extends Object>(
    Expression<T> Function($$TrackGenresTableAnnotationComposer a) f,
  ) {
    final $$TrackGenresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackGenres,
      getReferencedColumn: (t) => t.genreId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackGenresTableAnnotationComposer(
            $db: $db,
            $table: $db.trackGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GenresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GenresTable,
          Genre,
          $$GenresTableFilterComposer,
          $$GenresTableOrderingComposer,
          $$GenresTableAnnotationComposer,
          $$GenresTableCreateCompanionBuilder,
          $$GenresTableUpdateCompanionBuilder,
          (Genre, $$GenresTableReferences),
          Genre,
          PrefetchHooks Function({bool trackGenresRefs})
        > {
  $$GenresTableTableManager(_$AppDatabase db, $GenresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GenresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GenresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GenresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GenresCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => GenresCompanion.insert(id: id, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GenresTable, Genre>(table),
                  $$GenresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackGenresRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (trackGenresRefs) db.trackGenres],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (trackGenresRefs)
                    await $_getPrefetchedDataByColumns<
                      Genre,
                      $GenresTable,
                      TrackGenre,
                      $TrackGenresTable
                    >(
                      currentTable: table,
                      referencedTable: $$GenresTableReferences
                          ._trackGenresRefsTable(db),
                      managerFromTypedResult: (p0) => $$GenresTableReferences(
                        db,
                        table,
                        p0,
                      ).trackGenresRefs,
                      currentColumn: 'id',
                      referencedColumn: 'genre_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GenresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GenresTable,
      Genre,
      $$GenresTableFilterComposer,
      $$GenresTableOrderingComposer,
      $$GenresTableAnnotationComposer,
      $$GenresTableCreateCompanionBuilder,
      $$GenresTableUpdateCompanionBuilder,
      (Genre, $$GenresTableReferences),
      Genre,
      PrefetchHooks Function({bool trackGenresRefs})
    >;
typedef $$TrackGenresTableCreateCompanionBuilder =
    TrackGenresCompanion Function({
      required String trackId,
      required String genreId,
      Value<int> count,
      Value<int> rowid,
    });
typedef $$TrackGenresTableUpdateCompanionBuilder =
    TrackGenresCompanion Function({
      Value<String> trackId,
      Value<String> genreId,
      Value<int> count,
      Value<int> rowid,
    });

final class $$TrackGenresTableReferences
    extends BaseReferences<_$AppDatabase, $TrackGenresTable, TrackGenre> {
  $$TrackGenresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('track_genres__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GenresTable _genreIdTable(_$AppDatabase db) =>
      db.genres.createAlias('track_genres__genre_id__genres__id');

  $$GenresTableProcessedTableManager get genreId {
    final $_column = $_itemColumn<String>('genre_id')!;

    final manager = $$GenresTableTableManager(
      $_db,
      $_db.genres,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_genreIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackGenresTableFilterComposer
    extends Composer<_$AppDatabase, $TrackGenresTable> {
  $$TrackGenresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GenresTableFilterComposer get genreId {
    final $$GenresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.genreId,
      referencedTable: $db.genres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GenresTableFilterComposer(
            $db: $db,
            $table: $db.genres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackGenresTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackGenresTable> {
  $$TrackGenresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GenresTableOrderingComposer get genreId {
    final $$GenresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.genreId,
      referencedTable: $db.genres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GenresTableOrderingComposer(
            $db: $db,
            $table: $db.genres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackGenresTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackGenresTable> {
  $$TrackGenresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GenresTableAnnotationComposer get genreId {
    final $$GenresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.genreId,
      referencedTable: $db.genres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GenresTableAnnotationComposer(
            $db: $db,
            $table: $db.genres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackGenresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackGenresTable,
          TrackGenre,
          $$TrackGenresTableFilterComposer,
          $$TrackGenresTableOrderingComposer,
          $$TrackGenresTableAnnotationComposer,
          $$TrackGenresTableCreateCompanionBuilder,
          $$TrackGenresTableUpdateCompanionBuilder,
          (TrackGenre, $$TrackGenresTableReferences),
          TrackGenre,
          PrefetchHooks Function({bool trackId, bool genreId})
        > {
  $$TrackGenresTableTableManager(_$AppDatabase db, $TrackGenresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackGenresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackGenresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackGenresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> genreId = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackGenresCompanion(
                trackId: trackId,
                genreId: genreId,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String genreId,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackGenresCompanion.insert(
                trackId: trackId,
                genreId: genreId,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackGenresTable, TrackGenre>(table),
                  $$TrackGenresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false, genreId = false}) {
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
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable: $$TrackGenresTableReferences
                                    ._trackIdTable(db),
                                referencedColumn: $$TrackGenresTableReferences
                                    ._trackIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (genreId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.genreId,
                                referencedTable: $$TrackGenresTableReferences
                                    ._genreIdTable(db),
                                referencedColumn: $$TrackGenresTableReferences
                                    ._genreIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$TrackGenresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackGenresTable,
      TrackGenre,
      $$TrackGenresTableFilterComposer,
      $$TrackGenresTableOrderingComposer,
      $$TrackGenresTableAnnotationComposer,
      $$TrackGenresTableCreateCompanionBuilder,
      $$TrackGenresTableUpdateCompanionBuilder,
      (TrackGenre, $$TrackGenresTableReferences),
      TrackGenre,
      PrefetchHooks Function({bool trackId, bool genreId})
    >;
typedef $$ArtworksTableCreateCompanionBuilder =
    ArtworksCompanion Function({
      required String id,
      required String sourcePath,
      Value<String?> smallPath,
      Value<String?> mediumPath,
      Value<String?> largePath,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$ArtworksTableUpdateCompanionBuilder =
    ArtworksCompanion Function({
      Value<String> id,
      Value<String> sourcePath,
      Value<String?> smallPath,
      Value<String?> mediumPath,
      Value<String?> largePath,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

final class $$ArtworksTableReferences
    extends BaseReferences<_$AppDatabase, $ArtworksTable, Artwork> {
  $$ArtworksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ArtistArtworksTable, List<ArtistArtwork>>
  _artistArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.artistArtworks,
    aliasName: 'artworks__id__artist_artworks__artwork_id',
  );

  $$ArtistArtworksTableProcessedTableManager get artistArtworksRefs {
    final manager = $$ArtistArtworksTableTableManager(
      $_db,
      $_db.artistArtworks,
    ).filter((f) => f.artworkId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_artistArtworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlbumArtworksTable, List<AlbumArtwork>>
  _albumArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.albumArtworks,
    aliasName: 'artworks__id__album_artworks__artwork_id',
  );

  $$AlbumArtworksTableProcessedTableManager get albumArtworksRefs {
    final manager = $$AlbumArtworksTableTableManager(
      $_db,
      $_db.albumArtworks,
    ).filter((f) => f.artworkId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_albumArtworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackArtworksTable, List<TrackArtwork>>
  _trackArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackArtworks,
    aliasName: 'artworks__id__track_artworks__artwork_id',
  );

  $$TrackArtworksTableProcessedTableManager get trackArtworksRefs {
    final manager = $$TrackArtworksTableTableManager(
      $_db,
      $_db.trackArtworks,
    ).filter((f) => f.artworkId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackArtworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaylistArtworksTable, List<PlaylistArtwork>>
  _playlistArtworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistArtworks,
    aliasName: 'artworks__id__playlist_artworks__artwork_id',
  );

  $$PlaylistArtworksTableProcessedTableManager get playlistArtworksRefs {
    final manager = $$PlaylistArtworksTableTableManager(
      $_db,
      $_db.playlistArtworks,
    ).filter((f) => f.artworkId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playlistArtworksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ArtworksTableFilterComposer
    extends Composer<_$AppDatabase, $ArtworksTable> {
  $$ArtworksTableFilterComposer({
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

  ColumnFilters<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smallPath => $composableBuilder(
    column: $table.smallPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediumPath => $composableBuilder(
    column: $table.mediumPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get largePath => $composableBuilder(
    column: $table.largePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> artistArtworksRefs(
    Expression<bool> Function($$ArtistArtworksTableFilterComposer f) f,
  ) {
    final $$ArtistArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.artistArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistArtworksTableFilterComposer(
            $db: $db,
            $table: $db.artistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> albumArtworksRefs(
    Expression<bool> Function($$AlbumArtworksTableFilterComposer f) f,
  ) {
    final $$AlbumArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtworksTableFilterComposer(
            $db: $db,
            $table: $db.albumArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackArtworksRefs(
    Expression<bool> Function($$TrackArtworksTableFilterComposer f) f,
  ) {
    final $$TrackArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtworksTableFilterComposer(
            $db: $db,
            $table: $db.trackArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playlistArtworksRefs(
    Expression<bool> Function($$PlaylistArtworksTableFilterComposer f) f,
  ) {
    final $$PlaylistArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistArtworksTableFilterComposer(
            $db: $db,
            $table: $db.playlistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArtworksTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtworksTable> {
  $$ArtworksTableOrderingComposer({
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

  ColumnOrderings<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smallPath => $composableBuilder(
    column: $table.smallPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediumPath => $composableBuilder(
    column: $table.mediumPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get largePath => $composableBuilder(
    column: $table.largePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtworksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtworksTable> {
  $$ArtworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smallPath =>
      $composableBuilder(column: $table.smallPath, builder: (column) => column);

  GeneratedColumn<String> get mediumPath => $composableBuilder(
    column: $table.mediumPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get largePath =>
      $composableBuilder(column: $table.largePath, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  Expression<T> artistArtworksRefs<T extends Object>(
    Expression<T> Function($$ArtistArtworksTableAnnotationComposer a) f,
  ) {
    final $$ArtistArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.artistArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.artistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> albumArtworksRefs<T extends Object>(
    Expression<T> Function($$AlbumArtworksTableAnnotationComposer a) f,
  ) {
    final $$AlbumArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.albumArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.albumArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackArtworksRefs<T extends Object>(
    Expression<T> Function($$TrackArtworksTableAnnotationComposer a) f,
  ) {
    final $$TrackArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.trackArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playlistArtworksRefs<T extends Object>(
    Expression<T> Function($$PlaylistArtworksTableAnnotationComposer a) f,
  ) {
    final $$PlaylistArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistArtworks,
      getReferencedColumn: (t) => t.artworkId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistArtworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ArtworksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtworksTable,
          Artwork,
          $$ArtworksTableFilterComposer,
          $$ArtworksTableOrderingComposer,
          $$ArtworksTableAnnotationComposer,
          $$ArtworksTableCreateCompanionBuilder,
          $$ArtworksTableUpdateCompanionBuilder,
          (Artwork, $$ArtworksTableReferences),
          Artwork,
          PrefetchHooks Function({
            bool artistArtworksRefs,
            bool albumArtworksRefs,
            bool trackArtworksRefs,
            bool playlistArtworksRefs,
          })
        > {
  $$ArtworksTableTableManager(_$AppDatabase db, $ArtworksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourcePath = const Value.absent(),
                Value<String?> smallPath = const Value.absent(),
                Value<String?> mediumPath = const Value.absent(),
                Value<String?> largePath = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtworksCompanion(
                id: id,
                sourcePath: sourcePath,
                smallPath: smallPath,
                mediumPath: mediumPath,
                largePath: largePath,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourcePath,
                Value<String?> smallPath = const Value.absent(),
                Value<String?> mediumPath = const Value.absent(),
                Value<String?> largePath = const Value.absent(),
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => ArtworksCompanion.insert(
                id: id,
                sourcePath: sourcePath,
                smallPath: smallPath,
                mediumPath: mediumPath,
                largePath: largePath,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArtworksTable, Artwork>(table),
                  $$ArtworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                artistArtworksRefs = false,
                albumArtworksRefs = false,
                trackArtworksRefs = false,
                playlistArtworksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (artistArtworksRefs) db.artistArtworks,
                    if (albumArtworksRefs) db.albumArtworks,
                    if (trackArtworksRefs) db.trackArtworks,
                    if (playlistArtworksRefs) db.playlistArtworks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (artistArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Artwork,
                          $ArtworksTable,
                          ArtistArtwork,
                          $ArtistArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtworksTableReferences
                              ._artistArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtworksTableReferences(
                                db,
                                table,
                                p0,
                              ).artistArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artwork_id',
                          typedResults: items,
                        ),
                      if (albumArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Artwork,
                          $ArtworksTable,
                          AlbumArtwork,
                          $AlbumArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtworksTableReferences
                              ._albumArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtworksTableReferences(
                                db,
                                table,
                                p0,
                              ).albumArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artwork_id',
                          typedResults: items,
                        ),
                      if (trackArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Artwork,
                          $ArtworksTable,
                          TrackArtwork,
                          $TrackArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtworksTableReferences
                              ._trackArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtworksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artwork_id',
                          typedResults: items,
                        ),
                      if (playlistArtworksRefs)
                        await $_getPrefetchedDataByColumns<
                          Artwork,
                          $ArtworksTable,
                          PlaylistArtwork,
                          $PlaylistArtworksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ArtworksTableReferences
                              ._playlistArtworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ArtworksTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistArtworksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'artwork_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ArtworksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtworksTable,
      Artwork,
      $$ArtworksTableFilterComposer,
      $$ArtworksTableOrderingComposer,
      $$ArtworksTableAnnotationComposer,
      $$ArtworksTableCreateCompanionBuilder,
      $$ArtworksTableUpdateCompanionBuilder,
      (Artwork, $$ArtworksTableReferences),
      Artwork,
      PrefetchHooks Function({
        bool artistArtworksRefs,
        bool albumArtworksRefs,
        bool trackArtworksRefs,
        bool playlistArtworksRefs,
      })
    >;
typedef $$ArtistArtworksTableCreateCompanionBuilder =
    ArtistArtworksCompanion Function({
      required String artistId,
      required String artworkId,
      Value<bool> primary,
      Value<int> rowid,
    });
typedef $$ArtistArtworksTableUpdateCompanionBuilder =
    ArtistArtworksCompanion Function({
      Value<String> artistId,
      Value<String> artworkId,
      Value<bool> primary,
      Value<int> rowid,
    });

final class $$ArtistArtworksTableReferences
    extends BaseReferences<_$AppDatabase, $ArtistArtworksTable, ArtistArtwork> {
  $$ArtistArtworksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ArtistsTable _artistIdTable(_$AppDatabase db) =>
      db.artists.createAlias('artist_artworks__artist_id__artists__id');

  $$ArtistsTableProcessedTableManager get artistId {
    final $_column = $_itemColumn<String>('artist_id')!;

    final manager = $$ArtistsTableTableManager(
      $_db,
      $_db.artists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ArtworksTable _artworkIdTable(_$AppDatabase db) =>
      db.artworks.createAlias('artist_artworks__artwork_id__artworks__id');

  $$ArtworksTableProcessedTableManager get artworkId {
    final $_column = $_itemColumn<String>('artwork_id')!;

    final manager = $$ArtworksTableTableManager(
      $_db,
      $_db.artworks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artworkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArtistArtworksTableFilterComposer
    extends Composer<_$AppDatabase, $ArtistArtworksTable> {
  $$ArtistArtworksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get primary => $composableBuilder(
    column: $table.primary,
    builder: (column) => ColumnFilters(column),
  );

  $$ArtistsTableFilterComposer get artistId {
    final $$ArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableFilterComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableFilterComposer get artworkId {
    final $$ArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableFilterComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArtistArtworksTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtistArtworksTable> {
  $$ArtistArtworksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get primary => $composableBuilder(
    column: $table.primary,
    builder: (column) => ColumnOrderings(column),
  );

  $$ArtistsTableOrderingComposer get artistId {
    final $$ArtistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableOrderingComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableOrderingComposer get artworkId {
    final $$ArtworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableOrderingComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArtistArtworksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtistArtworksTable> {
  $$ArtistArtworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get primary =>
      $composableBuilder(column: $table.primary, builder: (column) => column);

  $$ArtistsTableAnnotationComposer get artistId {
    final $$ArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableAnnotationComposer get artworkId {
    final $$ArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArtistArtworksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtistArtworksTable,
          ArtistArtwork,
          $$ArtistArtworksTableFilterComposer,
          $$ArtistArtworksTableOrderingComposer,
          $$ArtistArtworksTableAnnotationComposer,
          $$ArtistArtworksTableCreateCompanionBuilder,
          $$ArtistArtworksTableUpdateCompanionBuilder,
          (ArtistArtwork, $$ArtistArtworksTableReferences),
          ArtistArtwork,
          PrefetchHooks Function({bool artistId, bool artworkId})
        > {
  $$ArtistArtworksTableTableManager(
    _$AppDatabase db,
    $ArtistArtworksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtistArtworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtistArtworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtistArtworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> artistId = const Value.absent(),
                Value<String> artworkId = const Value.absent(),
                Value<bool> primary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistArtworksCompanion(
                artistId: artistId,
                artworkId: artworkId,
                primary: primary,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String artistId,
                required String artworkId,
                Value<bool> primary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistArtworksCompanion.insert(
                artistId: artistId,
                artworkId: artworkId,
                primary: primary,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArtistArtworksTable, ArtistArtwork>(table),
                  $$ArtistArtworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({artistId = false, artworkId = false}) {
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
                    if (artistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artistId,
                                referencedTable: $$ArtistArtworksTableReferences
                                    ._artistIdTable(db),
                                referencedColumn:
                                    $$ArtistArtworksTableReferences
                                        ._artistIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (artworkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artworkId,
                                referencedTable: $$ArtistArtworksTableReferences
                                    ._artworkIdTable(db),
                                referencedColumn:
                                    $$ArtistArtworksTableReferences
                                        ._artworkIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ArtistArtworksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtistArtworksTable,
      ArtistArtwork,
      $$ArtistArtworksTableFilterComposer,
      $$ArtistArtworksTableOrderingComposer,
      $$ArtistArtworksTableAnnotationComposer,
      $$ArtistArtworksTableCreateCompanionBuilder,
      $$ArtistArtworksTableUpdateCompanionBuilder,
      (ArtistArtwork, $$ArtistArtworksTableReferences),
      ArtistArtwork,
      PrefetchHooks Function({bool artistId, bool artworkId})
    >;
typedef $$AlbumArtworksTableCreateCompanionBuilder =
    AlbumArtworksCompanion Function({
      required String albumId,
      required String artworkId,
      Value<int> rowid,
    });
typedef $$AlbumArtworksTableUpdateCompanionBuilder =
    AlbumArtworksCompanion Function({
      Value<String> albumId,
      Value<String> artworkId,
      Value<int> rowid,
    });

final class $$AlbumArtworksTableReferences
    extends BaseReferences<_$AppDatabase, $AlbumArtworksTable, AlbumArtwork> {
  $$AlbumArtworksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AlbumsTable _albumIdTable(_$AppDatabase db) =>
      db.albums.createAlias('album_artworks__album_id__albums__id');

  $$AlbumsTableProcessedTableManager get albumId {
    final $_column = $_itemColumn<String>('album_id')!;

    final manager = $$AlbumsTableTableManager(
      $_db,
      $_db.albums,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_albumIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ArtworksTable _artworkIdTable(_$AppDatabase db) =>
      db.artworks.createAlias('album_artworks__artwork_id__artworks__id');

  $$ArtworksTableProcessedTableManager get artworkId {
    final $_column = $_itemColumn<String>('artwork_id')!;

    final manager = $$ArtworksTableTableManager(
      $_db,
      $_db.artworks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artworkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlbumArtworksTableFilterComposer
    extends Composer<_$AppDatabase, $AlbumArtworksTable> {
  $$AlbumArtworksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AlbumsTableFilterComposer get albumId {
    final $$AlbumsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableFilterComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableFilterComposer get artworkId {
    final $$ArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableFilterComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumArtworksTableOrderingComposer
    extends Composer<_$AppDatabase, $AlbumArtworksTable> {
  $$AlbumArtworksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AlbumsTableOrderingComposer get albumId {
    final $$AlbumsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableOrderingComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableOrderingComposer get artworkId {
    final $$ArtworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableOrderingComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumArtworksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlbumArtworksTable> {
  $$AlbumArtworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AlbumsTableAnnotationComposer get albumId {
    final $$AlbumsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableAnnotationComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableAnnotationComposer get artworkId {
    final $$ArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumArtworksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumArtworksTable,
          AlbumArtwork,
          $$AlbumArtworksTableFilterComposer,
          $$AlbumArtworksTableOrderingComposer,
          $$AlbumArtworksTableAnnotationComposer,
          $$AlbumArtworksTableCreateCompanionBuilder,
          $$AlbumArtworksTableUpdateCompanionBuilder,
          (AlbumArtwork, $$AlbumArtworksTableReferences),
          AlbumArtwork,
          PrefetchHooks Function({bool albumId, bool artworkId})
        > {
  $$AlbumArtworksTableTableManager(_$AppDatabase db, $AlbumArtworksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlbumArtworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlbumArtworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlbumArtworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<String> artworkId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtworksCompanion(
                albumId: albumId,
                artworkId: artworkId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required String artworkId,
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtworksCompanion.insert(
                albumId: albumId,
                artworkId: artworkId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlbumArtworksTable, AlbumArtwork>(table),
                  $$AlbumArtworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({albumId = false, artworkId = false}) {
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
                    if (albumId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.albumId,
                                referencedTable: $$AlbumArtworksTableReferences
                                    ._albumIdTable(db),
                                referencedColumn: $$AlbumArtworksTableReferences
                                    ._albumIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (artworkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artworkId,
                                referencedTable: $$AlbumArtworksTableReferences
                                    ._artworkIdTable(db),
                                referencedColumn: $$AlbumArtworksTableReferences
                                    ._artworkIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$AlbumArtworksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumArtworksTable,
      AlbumArtwork,
      $$AlbumArtworksTableFilterComposer,
      $$AlbumArtworksTableOrderingComposer,
      $$AlbumArtworksTableAnnotationComposer,
      $$AlbumArtworksTableCreateCompanionBuilder,
      $$AlbumArtworksTableUpdateCompanionBuilder,
      (AlbumArtwork, $$AlbumArtworksTableReferences),
      AlbumArtwork,
      PrefetchHooks Function({bool albumId, bool artworkId})
    >;
typedef $$TrackArtworksTableCreateCompanionBuilder =
    TrackArtworksCompanion Function({
      required String trackId,
      required String artworkId,
      Value<PictureType> type,
      Value<int> rowid,
    });
typedef $$TrackArtworksTableUpdateCompanionBuilder =
    TrackArtworksCompanion Function({
      Value<String> trackId,
      Value<String> artworkId,
      Value<PictureType> type,
      Value<int> rowid,
    });

final class $$TrackArtworksTableReferences
    extends BaseReferences<_$AppDatabase, $TrackArtworksTable, TrackArtwork> {
  $$TrackArtworksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('track_artworks__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ArtworksTable _artworkIdTable(_$AppDatabase db) =>
      db.artworks.createAlias('track_artworks__artwork_id__artworks__id');

  $$ArtworksTableProcessedTableManager get artworkId {
    final $_column = $_itemColumn<String>('artwork_id')!;

    final manager = $$ArtworksTableTableManager(
      $_db,
      $_db.artworks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artworkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackArtworksTableFilterComposer
    extends Composer<_$AppDatabase, $TrackArtworksTable> {
  $$TrackArtworksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<PictureType, PictureType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableFilterComposer get artworkId {
    final $$ArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableFilterComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackArtworksTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackArtworksTable> {
  $$TrackArtworksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableOrderingComposer get artworkId {
    final $$ArtworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableOrderingComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackArtworksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackArtworksTable> {
  $$TrackArtworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<PictureType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableAnnotationComposer get artworkId {
    final $$ArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackArtworksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackArtworksTable,
          TrackArtwork,
          $$TrackArtworksTableFilterComposer,
          $$TrackArtworksTableOrderingComposer,
          $$TrackArtworksTableAnnotationComposer,
          $$TrackArtworksTableCreateCompanionBuilder,
          $$TrackArtworksTableUpdateCompanionBuilder,
          (TrackArtwork, $$TrackArtworksTableReferences),
          TrackArtwork,
          PrefetchHooks Function({bool trackId, bool artworkId})
        > {
  $$TrackArtworksTableTableManager(_$AppDatabase db, $TrackArtworksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackArtworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackArtworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackArtworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> artworkId = const Value.absent(),
                Value<PictureType> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtworksCompanion(
                trackId: trackId,
                artworkId: artworkId,
                type: type,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String artworkId,
                Value<PictureType> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtworksCompanion.insert(
                trackId: trackId,
                artworkId: artworkId,
                type: type,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackArtworksTable, TrackArtwork>(table),
                  $$TrackArtworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false, artworkId = false}) {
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
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable: $$TrackArtworksTableReferences
                                    ._trackIdTable(db),
                                referencedColumn: $$TrackArtworksTableReferences
                                    ._trackIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (artworkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artworkId,
                                referencedTable: $$TrackArtworksTableReferences
                                    ._artworkIdTable(db),
                                referencedColumn: $$TrackArtworksTableReferences
                                    ._artworkIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$TrackArtworksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackArtworksTable,
      TrackArtwork,
      $$TrackArtworksTableFilterComposer,
      $$TrackArtworksTableOrderingComposer,
      $$TrackArtworksTableAnnotationComposer,
      $$TrackArtworksTableCreateCompanionBuilder,
      $$TrackArtworksTableUpdateCompanionBuilder,
      (TrackArtwork, $$TrackArtworksTableReferences),
      TrackArtwork,
      PrefetchHooks Function({bool trackId, bool artworkId})
    >;
typedef $$AlbumArtistsTableCreateCompanionBuilder =
    AlbumArtistsCompanion Function({
      required String albumId,
      required String artistId,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$AlbumArtistsTableUpdateCompanionBuilder =
    AlbumArtistsCompanion Function({
      Value<String> albumId,
      Value<String> artistId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$AlbumArtistsTableReferences
    extends BaseReferences<_$AppDatabase, $AlbumArtistsTable, AlbumArtist> {
  $$AlbumArtistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AlbumsTable _albumIdTable(_$AppDatabase db) =>
      db.albums.createAlias('album_artists__album_id__albums__id');

  $$AlbumsTableProcessedTableManager get albumId {
    final $_column = $_itemColumn<String>('album_id')!;

    final manager = $$AlbumsTableTableManager(
      $_db,
      $_db.albums,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_albumIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ArtistsTable _artistIdTable(_$AppDatabase db) =>
      db.artists.createAlias('album_artists__artist_id__artists__id');

  $$ArtistsTableProcessedTableManager get artistId {
    final $_column = $_itemColumn<String>('artist_id')!;

    final manager = $$ArtistsTableTableManager(
      $_db,
      $_db.artists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlbumArtistsTableFilterComposer
    extends Composer<_$AppDatabase, $AlbumArtistsTable> {
  $$AlbumArtistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$AlbumsTableFilterComposer get albumId {
    final $$AlbumsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableFilterComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtistsTableFilterComposer get artistId {
    final $$ArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableFilterComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumArtistsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlbumArtistsTable> {
  $$AlbumArtistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$AlbumsTableOrderingComposer get albumId {
    final $$AlbumsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableOrderingComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtistsTableOrderingComposer get artistId {
    final $$ArtistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableOrderingComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumArtistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlbumArtistsTable> {
  $$AlbumArtistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$AlbumsTableAnnotationComposer get albumId {
    final $$AlbumsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.albumId,
      referencedTable: $db.albums,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlbumsTableAnnotationComposer(
            $db: $db,
            $table: $db.albums,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtistsTableAnnotationComposer get artistId {
    final $$ArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlbumArtistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumArtistsTable,
          AlbumArtist,
          $$AlbumArtistsTableFilterComposer,
          $$AlbumArtistsTableOrderingComposer,
          $$AlbumArtistsTableAnnotationComposer,
          $$AlbumArtistsTableCreateCompanionBuilder,
          $$AlbumArtistsTableUpdateCompanionBuilder,
          (AlbumArtist, $$AlbumArtistsTableReferences),
          AlbumArtist,
          PrefetchHooks Function({bool albumId, bool artistId})
        > {
  $$AlbumArtistsTableTableManager(_$AppDatabase db, $AlbumArtistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlbumArtistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlbumArtistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlbumArtistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<String> artistId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtistsCompanion(
                albumId: albumId,
                artistId: artistId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required String artistId,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtistsCompanion.insert(
                albumId: albumId,
                artistId: artistId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlbumArtistsTable, AlbumArtist>(table),
                  $$AlbumArtistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({albumId = false, artistId = false}) {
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
                    if (albumId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.albumId,
                                referencedTable: $$AlbumArtistsTableReferences
                                    ._albumIdTable(db),
                                referencedColumn: $$AlbumArtistsTableReferences
                                    ._albumIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (artistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artistId,
                                referencedTable: $$AlbumArtistsTableReferences
                                    ._artistIdTable(db),
                                referencedColumn: $$AlbumArtistsTableReferences
                                    ._artistIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$AlbumArtistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumArtistsTable,
      AlbumArtist,
      $$AlbumArtistsTableFilterComposer,
      $$AlbumArtistsTableOrderingComposer,
      $$AlbumArtistsTableAnnotationComposer,
      $$AlbumArtistsTableCreateCompanionBuilder,
      $$AlbumArtistsTableUpdateCompanionBuilder,
      (AlbumArtist, $$AlbumArtistsTableReferences),
      AlbumArtist,
      PrefetchHooks Function({bool albumId, bool artistId})
    >;
typedef $$TrackArtistsTableCreateCompanionBuilder =
    TrackArtistsCompanion Function({
      required String trackId,
      required String artistId,
      Value<bool> isAlbumArtist,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$TrackArtistsTableUpdateCompanionBuilder =
    TrackArtistsCompanion Function({
      Value<String> trackId,
      Value<String> artistId,
      Value<bool> isAlbumArtist,
      Value<int> position,
      Value<int> rowid,
    });

final class $$TrackArtistsTableReferences
    extends BaseReferences<_$AppDatabase, $TrackArtistsTable, TrackArtist> {
  $$TrackArtistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('track_artists__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ArtistsTable _artistIdTable(_$AppDatabase db) =>
      db.artists.createAlias('track_artists__artist_id__artists__id');

  $$ArtistsTableProcessedTableManager get artistId {
    final $_column = $_itemColumn<String>('artist_id')!;

    final manager = $$ArtistsTableTableManager(
      $_db,
      $_db.artists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackArtistsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackArtistsTable> {
  $$TrackArtistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isAlbumArtist => $composableBuilder(
    column: $table.isAlbumArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtistsTableFilterComposer get artistId {
    final $$ArtistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableFilterComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackArtistsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackArtistsTable> {
  $$TrackArtistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isAlbumArtist => $composableBuilder(
    column: $table.isAlbumArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtistsTableOrderingComposer get artistId {
    final $$ArtistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableOrderingComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackArtistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackArtistsTable> {
  $$TrackArtistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isAlbumArtist => $composableBuilder(
    column: $table.isAlbumArtist,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtistsTableAnnotationComposer get artistId {
    final $$ArtistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artistId,
      referencedTable: $db.artists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtistsTableAnnotationComposer(
            $db: $db,
            $table: $db.artists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackArtistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackArtistsTable,
          TrackArtist,
          $$TrackArtistsTableFilterComposer,
          $$TrackArtistsTableOrderingComposer,
          $$TrackArtistsTableAnnotationComposer,
          $$TrackArtistsTableCreateCompanionBuilder,
          $$TrackArtistsTableUpdateCompanionBuilder,
          (TrackArtist, $$TrackArtistsTableReferences),
          TrackArtist,
          PrefetchHooks Function({bool trackId, bool artistId})
        > {
  $$TrackArtistsTableTableManager(_$AppDatabase db, $TrackArtistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackArtistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackArtistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackArtistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> artistId = const Value.absent(),
                Value<bool> isAlbumArtist = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtistsCompanion(
                trackId: trackId,
                artistId: artistId,
                isAlbumArtist: isAlbumArtist,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String artistId,
                Value<bool> isAlbumArtist = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtistsCompanion.insert(
                trackId: trackId,
                artistId: artistId,
                isAlbumArtist: isAlbumArtist,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackArtistsTable, TrackArtist>(table),
                  $$TrackArtistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false, artistId = false}) {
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
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable: $$TrackArtistsTableReferences
                                    ._trackIdTable(db),
                                referencedColumn: $$TrackArtistsTableReferences
                                    ._trackIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (artistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artistId,
                                referencedTable: $$TrackArtistsTableReferences
                                    ._artistIdTable(db),
                                referencedColumn: $$TrackArtistsTableReferences
                                    ._artistIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$TrackArtistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackArtistsTable,
      TrackArtist,
      $$TrackArtistsTableFilterComposer,
      $$TrackArtistsTableOrderingComposer,
      $$TrackArtistsTableAnnotationComposer,
      $$TrackArtistsTableCreateCompanionBuilder,
      $$TrackArtistsTableUpdateCompanionBuilder,
      (TrackArtist, $$TrackArtistsTableReferences),
      TrackArtist,
      PrefetchHooks Function({bool trackId, bool artistId})
    >;
typedef $$PlaylistArtworksTableCreateCompanionBuilder =
    PlaylistArtworksCompanion Function({
      required String playlistId,
      required String artworkId,
      Value<int> rowid,
    });
typedef $$PlaylistArtworksTableUpdateCompanionBuilder =
    PlaylistArtworksCompanion Function({
      Value<String> playlistId,
      Value<String> artworkId,
      Value<int> rowid,
    });

final class $$PlaylistArtworksTableReferences
    extends
        BaseReferences<_$AppDatabase, $PlaylistArtworksTable, PlaylistArtwork> {
  $$PlaylistArtworksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaylistsTable _playlistIdTable(_$AppDatabase db) =>
      db.playlists.createAlias('playlist_artworks__playlist_id__playlists__id');

  $$PlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<String>('playlist_id')!;

    final manager = $$PlaylistsTableTableManager(
      $_db,
      $_db.playlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ArtworksTable _artworkIdTable(_$AppDatabase db) =>
      db.artworks.createAlias('playlist_artworks__artwork_id__artworks__id');

  $$ArtworksTableProcessedTableManager get artworkId {
    final $_column = $_itemColumn<String>('artwork_id')!;

    final manager = $$ArtworksTableTableManager(
      $_db,
      $_db.artworks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_artworkIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaylistArtworksTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistArtworksTable> {
  $$PlaylistArtworksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PlaylistsTableFilterComposer get playlistId {
    final $$PlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableFilterComposer get artworkId {
    final $$ArtworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableFilterComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistArtworksTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistArtworksTable> {
  $$PlaylistArtworksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PlaylistsTableOrderingComposer get playlistId {
    final $$PlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableOrderingComposer get artworkId {
    final $$ArtworksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableOrderingComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistArtworksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistArtworksTable> {
  $$PlaylistArtworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PlaylistsTableAnnotationComposer get playlistId {
    final $$PlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ArtworksTableAnnotationComposer get artworkId {
    final $$ArtworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.artworkId,
      referencedTable: $db.artworks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArtworksTableAnnotationComposer(
            $db: $db,
            $table: $db.artworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistArtworksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistArtworksTable,
          PlaylistArtwork,
          $$PlaylistArtworksTableFilterComposer,
          $$PlaylistArtworksTableOrderingComposer,
          $$PlaylistArtworksTableAnnotationComposer,
          $$PlaylistArtworksTableCreateCompanionBuilder,
          $$PlaylistArtworksTableUpdateCompanionBuilder,
          (PlaylistArtwork, $$PlaylistArtworksTableReferences),
          PlaylistArtwork,
          PrefetchHooks Function({bool playlistId, bool artworkId})
        > {
  $$PlaylistArtworksTableTableManager(
    _$AppDatabase db,
    $PlaylistArtworksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistArtworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistArtworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistArtworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> playlistId = const Value.absent(),
                Value<String> artworkId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistArtworksCompanion(
                playlistId: playlistId,
                artworkId: artworkId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistId,
                required String artworkId,
                Value<int> rowid = const Value.absent(),
              }) => PlaylistArtworksCompanion.insert(
                playlistId: playlistId,
                artworkId: artworkId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistArtworksTable, PlaylistArtwork>(table),
                  $$PlaylistArtworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false, artworkId = false}) {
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
                    if (playlistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playlistId,
                                referencedTable:
                                    $$PlaylistArtworksTableReferences
                                        ._playlistIdTable(db),
                                referencedColumn:
                                    $$PlaylistArtworksTableReferences
                                        ._playlistIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (artworkId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.artworkId,
                                referencedTable:
                                    $$PlaylistArtworksTableReferences
                                        ._artworkIdTable(db),
                                referencedColumn:
                                    $$PlaylistArtworksTableReferences
                                        ._artworkIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$PlaylistArtworksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistArtworksTable,
      PlaylistArtwork,
      $$PlaylistArtworksTableFilterComposer,
      $$PlaylistArtworksTableOrderingComposer,
      $$PlaylistArtworksTableAnnotationComposer,
      $$PlaylistArtworksTableCreateCompanionBuilder,
      $$PlaylistArtworksTableUpdateCompanionBuilder,
      (PlaylistArtwork, $$PlaylistArtworksTableReferences),
      PlaylistArtwork,
      PrefetchHooks Function({bool playlistId, bool artworkId})
    >;
typedef $$TagTypesTableCreateCompanionBuilder =
    TagTypesCompanion Function({
      required String id,
      required String displayName,
      Value<bool> isStandard,
      Value<int> rowid,
    });
typedef $$TagTypesTableUpdateCompanionBuilder =
    TagTypesCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<bool> isStandard,
      Value<int> rowid,
    });

final class $$TagTypesTableReferences
    extends BaseReferences<_$AppDatabase, $TagTypesTable, TagType> {
  $$TagTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrackTagsTable, List<TrackTag>>
  _trackTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackTags,
    aliasName: 'tag_types__id__track_tags__tag_type_id',
  );

  $$TrackTagsTableProcessedTableManager get trackTagsRefs {
    final manager = $$TrackTagsTableTableManager(
      $_db,
      $_db.trackTags,
    ).filter((f) => f.tagTypeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagTypesTableFilterComposer
    extends Composer<_$AppDatabase, $TagTypesTable> {
  $$TagTypesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStandard => $composableBuilder(
    column: $table.isStandard,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trackTagsRefs(
    Expression<bool> Function($$TrackTagsTableFilterComposer f) f,
  ) {
    final $$TrackTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackTags,
      getReferencedColumn: (t) => t.tagTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackTagsTableFilterComposer(
            $db: $db,
            $table: $db.trackTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $TagTypesTable> {
  $$TagTypesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStandard => $composableBuilder(
    column: $table.isStandard,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagTypesTable> {
  $$TagTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isStandard => $composableBuilder(
    column: $table.isStandard,
    builder: (column) => column,
  );

  Expression<T> trackTagsRefs<T extends Object>(
    Expression<T> Function($$TrackTagsTableAnnotationComposer a) f,
  ) {
    final $$TrackTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackTags,
      getReferencedColumn: (t) => t.tagTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.trackTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagTypesTable,
          TagType,
          $$TagTypesTableFilterComposer,
          $$TagTypesTableOrderingComposer,
          $$TagTypesTableAnnotationComposer,
          $$TagTypesTableCreateCompanionBuilder,
          $$TagTypesTableUpdateCompanionBuilder,
          (TagType, $$TagTypesTableReferences),
          TagType,
          PrefetchHooks Function({bool trackTagsRefs})
        > {
  $$TagTypesTableTableManager(_$AppDatabase db, $TagTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<bool> isStandard = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagTypesCompanion(
                id: id,
                displayName: displayName,
                isStandard: isStandard,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<bool> isStandard = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagTypesCompanion.insert(
                id: id,
                displayName: displayName,
                isStandard: isStandard,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagTypesTable, TagType>(table),
                  $$TagTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (trackTagsRefs) db.trackTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (trackTagsRefs)
                    await $_getPrefetchedDataByColumns<
                      TagType,
                      $TagTypesTable,
                      TrackTag,
                      $TrackTagsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TagTypesTableReferences
                          ._trackTagsRefsTable(db),
                      managerFromTypedResult: (p0) => $$TagTypesTableReferences(
                        db,
                        table,
                        p0,
                      ).trackTagsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'tag_type_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagTypesTable,
      TagType,
      $$TagTypesTableFilterComposer,
      $$TagTypesTableOrderingComposer,
      $$TagTypesTableAnnotationComposer,
      $$TagTypesTableCreateCompanionBuilder,
      $$TagTypesTableUpdateCompanionBuilder,
      (TagType, $$TagTypesTableReferences),
      TagType,
      PrefetchHooks Function({bool trackTagsRefs})
    >;
typedef $$TrackTagsTableCreateCompanionBuilder =
    TrackTagsCompanion Function({
      required String trackId,
      required String tagTypeId,
      required String value,
      Value<int> rowid,
    });
typedef $$TrackTagsTableUpdateCompanionBuilder =
    TrackTagsCompanion Function({
      Value<String> trackId,
      Value<String> tagTypeId,
      Value<String> value,
      Value<int> rowid,
    });

final class $$TrackTagsTableReferences
    extends BaseReferences<_$AppDatabase, $TrackTagsTable, TrackTag> {
  $$TrackTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('track_tags__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagTypesTable _tagTypeIdTable(_$AppDatabase db) =>
      db.tagTypes.createAlias('track_tags__tag_type_id__tag_types__id');

  $$TagTypesTableProcessedTableManager get tagTypeId {
    final $_column = $_itemColumn<String>('tag_type_id')!;

    final manager = $$TagTypesTableTableManager(
      $_db,
      $_db.tagTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackTagsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackTagsTable> {
  $$TrackTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagTypesTableFilterComposer get tagTypeId {
    final $$TagTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagTypeId,
      referencedTable: $db.tagTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagTypesTableFilterComposer(
            $db: $db,
            $table: $db.tagTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackTagsTable> {
  $$TrackTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagTypesTableOrderingComposer get tagTypeId {
    final $$TagTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagTypeId,
      referencedTable: $db.tagTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagTypesTableOrderingComposer(
            $db: $db,
            $table: $db.tagTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackTagsTable> {
  $$TrackTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagTypesTableAnnotationComposer get tagTypeId {
    final $$TagTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagTypeId,
      referencedTable: $db.tagTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.tagTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackTagsTable,
          TrackTag,
          $$TrackTagsTableFilterComposer,
          $$TrackTagsTableOrderingComposer,
          $$TrackTagsTableAnnotationComposer,
          $$TrackTagsTableCreateCompanionBuilder,
          $$TrackTagsTableUpdateCompanionBuilder,
          (TrackTag, $$TrackTagsTableReferences),
          TrackTag,
          PrefetchHooks Function({bool trackId, bool tagTypeId})
        > {
  $$TrackTagsTableTableManager(_$AppDatabase db, $TrackTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> tagTypeId = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackTagsCompanion(
                trackId: trackId,
                tagTypeId: tagTypeId,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String tagTypeId,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => TrackTagsCompanion.insert(
                trackId: trackId,
                tagTypeId: tagTypeId,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackTagsTable, TrackTag>(table),
                  $$TrackTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false, tagTypeId = false}) {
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
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable: $$TrackTagsTableReferences
                                    ._trackIdTable(db),
                                referencedColumn: $$TrackTagsTableReferences
                                    ._trackIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagTypeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagTypeId,
                                referencedTable: $$TrackTagsTableReferences
                                    ._tagTypeIdTable(db),
                                referencedColumn: $$TrackTagsTableReferences
                                    ._tagTypeIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$TrackTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackTagsTable,
      TrackTag,
      $$TrackTagsTableFilterComposer,
      $$TrackTagsTableOrderingComposer,
      $$TrackTagsTableAnnotationComposer,
      $$TrackTagsTableCreateCompanionBuilder,
      $$TrackTagsTableUpdateCompanionBuilder,
      (TrackTag, $$TrackTagsTableReferences),
      TrackTag,
      PrefetchHooks Function({bool trackId, bool tagTypeId})
    >;
typedef $$GenreMoodWeightsTableCreateCompanionBuilder =
    GenreMoodWeightsCompanion Function({
      required String genreName,
      required String mood,
      required double weight,
      Value<int> rowid,
    });
typedef $$GenreMoodWeightsTableUpdateCompanionBuilder =
    GenreMoodWeightsCompanion Function({
      Value<String> genreName,
      Value<String> mood,
      Value<double> weight,
      Value<int> rowid,
    });

class $$GenreMoodWeightsTableFilterComposer
    extends Composer<_$AppDatabase, $GenreMoodWeightsTable> {
  $$GenreMoodWeightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get genreName => $composableBuilder(
    column: $table.genreName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GenreMoodWeightsTableOrderingComposer
    extends Composer<_$AppDatabase, $GenreMoodWeightsTable> {
  $$GenreMoodWeightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get genreName => $composableBuilder(
    column: $table.genreName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GenreMoodWeightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GenreMoodWeightsTable> {
  $$GenreMoodWeightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get genreName =>
      $composableBuilder(column: $table.genreName, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);
}

class $$GenreMoodWeightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GenreMoodWeightsTable,
          GenreMoodWeight,
          $$GenreMoodWeightsTableFilterComposer,
          $$GenreMoodWeightsTableOrderingComposer,
          $$GenreMoodWeightsTableAnnotationComposer,
          $$GenreMoodWeightsTableCreateCompanionBuilder,
          $$GenreMoodWeightsTableUpdateCompanionBuilder,
          (
            GenreMoodWeight,
            BaseReferences<
              _$AppDatabase,
              $GenreMoodWeightsTable,
              GenreMoodWeight
            >,
          ),
          GenreMoodWeight,
          PrefetchHooks Function()
        > {
  $$GenreMoodWeightsTableTableManager(
    _$AppDatabase db,
    $GenreMoodWeightsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GenreMoodWeightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GenreMoodWeightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GenreMoodWeightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> genreName = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GenreMoodWeightsCompanion(
                genreName: genreName,
                mood: mood,
                weight: weight,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String genreName,
                required String mood,
                required double weight,
                Value<int> rowid = const Value.absent(),
              }) => GenreMoodWeightsCompanion.insert(
                genreName: genreName,
                mood: mood,
                weight: weight,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GenreMoodWeightsTable, GenreMoodWeight>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GenreMoodWeightsTable,
                    GenreMoodWeight
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GenreMoodWeightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GenreMoodWeightsTable,
      GenreMoodWeight,
      $$GenreMoodWeightsTableFilterComposer,
      $$GenreMoodWeightsTableOrderingComposer,
      $$GenreMoodWeightsTableAnnotationComposer,
      $$GenreMoodWeightsTableCreateCompanionBuilder,
      $$GenreMoodWeightsTableUpdateCompanionBuilder,
      (
        GenreMoodWeight,
        BaseReferences<_$AppDatabase, $GenreMoodWeightsTable, GenreMoodWeight>,
      ),
      GenreMoodWeight,
      PrefetchHooks Function()
    >;
typedef $$TrackMoodScoresTableCreateCompanionBuilder =
    TrackMoodScoresCompanion Function({
      required String trackId,
      required String mood,
      required double score,
      required int analyzedAtMs,
      Value<int> rowid,
    });
typedef $$TrackMoodScoresTableUpdateCompanionBuilder =
    TrackMoodScoresCompanion Function({
      Value<String> trackId,
      Value<String> mood,
      Value<double> score,
      Value<int> analyzedAtMs,
      Value<int> rowid,
    });

final class $$TrackMoodScoresTableReferences
    extends
        BaseReferences<_$AppDatabase, $TrackMoodScoresTable, TrackMoodScore> {
  $$TrackMoodScoresTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('track_mood_scores__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackMoodScoresTableFilterComposer
    extends Composer<_$AppDatabase, $TrackMoodScoresTable> {
  $$TrackMoodScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get analyzedAtMs => $composableBuilder(
    column: $table.analyzedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackMoodScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackMoodScoresTable> {
  $$TrackMoodScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get analyzedAtMs => $composableBuilder(
    column: $table.analyzedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackMoodScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackMoodScoresTable> {
  $$TrackMoodScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get analyzedAtMs => $composableBuilder(
    column: $table.analyzedAtMs,
    builder: (column) => column,
  );

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackMoodScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackMoodScoresTable,
          TrackMoodScore,
          $$TrackMoodScoresTableFilterComposer,
          $$TrackMoodScoresTableOrderingComposer,
          $$TrackMoodScoresTableAnnotationComposer,
          $$TrackMoodScoresTableCreateCompanionBuilder,
          $$TrackMoodScoresTableUpdateCompanionBuilder,
          (TrackMoodScore, $$TrackMoodScoresTableReferences),
          TrackMoodScore,
          PrefetchHooks Function({bool trackId})
        > {
  $$TrackMoodScoresTableTableManager(
    _$AppDatabase db,
    $TrackMoodScoresTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackMoodScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackMoodScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackMoodScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<int> analyzedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackMoodScoresCompanion(
                trackId: trackId,
                mood: mood,
                score: score,
                analyzedAtMs: analyzedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String mood,
                required double score,
                required int analyzedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => TrackMoodScoresCompanion.insert(
                trackId: trackId,
                mood: mood,
                score: score,
                analyzedAtMs: analyzedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackMoodScoresTable, TrackMoodScore>(table),
                  $$TrackMoodScoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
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
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable:
                                    $$TrackMoodScoresTableReferences
                                        ._trackIdTable(db),
                                referencedColumn:
                                    $$TrackMoodScoresTableReferences
                                        ._trackIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$TrackMoodScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackMoodScoresTable,
      TrackMoodScore,
      $$TrackMoodScoresTableFilterComposer,
      $$TrackMoodScoresTableOrderingComposer,
      $$TrackMoodScoresTableAnnotationComposer,
      $$TrackMoodScoresTableCreateCompanionBuilder,
      $$TrackMoodScoresTableUpdateCompanionBuilder,
      (TrackMoodScore, $$TrackMoodScoresTableReferences),
      TrackMoodScore,
      PrefetchHooks Function({bool trackId})
    >;
typedef $$RssFeedsTableCreateCompanionBuilder =
    RssFeedsCompanion Function({
      required String id,
      required String title,
      required String url,
      Value<String?> description,
      Value<String?> imageUrl,
      Value<String?> author,
      Value<String?> link,
      Value<int?> lastFetchedAtMs,
      required int createdAtMs,
      Value<RssEpisodeSortOption> sortBy,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<bool> notificationsEnabled,
      Value<bool> autoDownloadEnabled,
      Value<int> rowid,
    });
typedef $$RssFeedsTableUpdateCompanionBuilder =
    RssFeedsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> url,
      Value<String?> description,
      Value<String?> imageUrl,
      Value<String?> author,
      Value<String?> link,
      Value<int?> lastFetchedAtMs,
      Value<int> createdAtMs,
      Value<RssEpisodeSortOption> sortBy,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<bool> notificationsEnabled,
      Value<bool> autoDownloadEnabled,
      Value<int> rowid,
    });

final class $$RssFeedsTableReferences
    extends BaseReferences<_$AppDatabase, $RssFeedsTable, RssFeed> {
  $$RssFeedsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RssEpisodesTable, List<RssEpisode>>
  _rssEpisodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.rssEpisodes,
    aliasName: 'rss_feeds__id__rss_episodes__feed_id',
  );

  $$RssEpisodesTableProcessedTableManager get rssEpisodesRefs {
    final manager = $$RssEpisodesTableTableManager(
      $_db,
      $_db.rssEpisodes,
    ).filter((f) => f.feedId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rssEpisodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RssFeedsTableFilterComposer
    extends Composer<_$AppDatabase, $RssFeedsTable> {
  $$RssFeedsTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastFetchedAtMs => $composableBuilder(
    column: $table.lastFetchedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    RssEpisodeSortOption,
    RssEpisodeSortOption,
    int
  >
  get sortBy => $composableBuilder(
    column: $table.sortBy,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoDownloadEnabled => $composableBuilder(
    column: $table.autoDownloadEnabled,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> rssEpisodesRefs(
    Expression<bool> Function($$RssEpisodesTableFilterComposer f) f,
  ) {
    final $$RssEpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rssEpisodes,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RssEpisodesTableFilterComposer(
            $db: $db,
            $table: $db.rssEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RssFeedsTableOrderingComposer
    extends Composer<_$AppDatabase, $RssFeedsTable> {
  $$RssFeedsTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastFetchedAtMs => $composableBuilder(
    column: $table.lastFetchedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortBy => $composableBuilder(
    column: $table.sortBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoDownloadEnabled => $composableBuilder(
    column: $table.autoDownloadEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RssFeedsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RssFeedsTable> {
  $$RssFeedsTableAnnotationComposer({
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

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<int> get lastFetchedAtMs => $composableBuilder(
    column: $table.lastFetchedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RssEpisodeSortOption, int> get sortBy =>
      $composableBuilder(column: $table.sortBy, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoDownloadEnabled => $composableBuilder(
    column: $table.autoDownloadEnabled,
    builder: (column) => column,
  );

  Expression<T> rssEpisodesRefs<T extends Object>(
    Expression<T> Function($$RssEpisodesTableAnnotationComposer a) f,
  ) {
    final $$RssEpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rssEpisodes,
      getReferencedColumn: (t) => t.feedId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RssEpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.rssEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RssFeedsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RssFeedsTable,
          RssFeed,
          $$RssFeedsTableFilterComposer,
          $$RssFeedsTableOrderingComposer,
          $$RssFeedsTableAnnotationComposer,
          $$RssFeedsTableCreateCompanionBuilder,
          $$RssFeedsTableUpdateCompanionBuilder,
          (RssFeed, $$RssFeedsTableReferences),
          RssFeed,
          PrefetchHooks Function({bool rssEpisodesRefs})
        > {
  $$RssFeedsTableTableManager(_$AppDatabase db, $RssFeedsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RssFeedsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RssFeedsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RssFeedsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<int?> lastFetchedAtMs = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<RssEpisodeSortOption> sortBy = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> autoDownloadEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssFeedsCompanion(
                id: id,
                title: title,
                url: url,
                description: description,
                imageUrl: imageUrl,
                author: author,
                link: link,
                lastFetchedAtMs: lastFetchedAtMs,
                createdAtMs: createdAtMs,
                sortBy: sortBy,
                etag: etag,
                lastModified: lastModified,
                notificationsEnabled: notificationsEnabled,
                autoDownloadEnabled: autoDownloadEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String url,
                Value<String?> description = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<int?> lastFetchedAtMs = const Value.absent(),
                required int createdAtMs,
                Value<RssEpisodeSortOption> sortBy = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> autoDownloadEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssFeedsCompanion.insert(
                id: id,
                title: title,
                url: url,
                description: description,
                imageUrl: imageUrl,
                author: author,
                link: link,
                lastFetchedAtMs: lastFetchedAtMs,
                createdAtMs: createdAtMs,
                sortBy: sortBy,
                etag: etag,
                lastModified: lastModified,
                notificationsEnabled: notificationsEnabled,
                autoDownloadEnabled: autoDownloadEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RssFeedsTable, RssFeed>(table),
                  $$RssFeedsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({rssEpisodesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (rssEpisodesRefs) db.rssEpisodes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (rssEpisodesRefs)
                    await $_getPrefetchedDataByColumns<
                      RssFeed,
                      $RssFeedsTable,
                      RssEpisode,
                      $RssEpisodesTable
                    >(
                      currentTable: table,
                      referencedTable: $$RssFeedsTableReferences
                          ._rssEpisodesRefsTable(db),
                      managerFromTypedResult: (p0) => $$RssFeedsTableReferences(
                        db,
                        table,
                        p0,
                      ).rssEpisodesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'feed_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RssFeedsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RssFeedsTable,
      RssFeed,
      $$RssFeedsTableFilterComposer,
      $$RssFeedsTableOrderingComposer,
      $$RssFeedsTableAnnotationComposer,
      $$RssFeedsTableCreateCompanionBuilder,
      $$RssFeedsTableUpdateCompanionBuilder,
      (RssFeed, $$RssFeedsTableReferences),
      RssFeed,
      PrefetchHooks Function({bool rssEpisodesRefs})
    >;
typedef $$RssEpisodesTableCreateCompanionBuilder =
    RssEpisodesCompanion Function({
      required String id,
      required String feedId,
      required String title,
      Value<String?> description,
      required String audioUrl,
      Value<int?> pubDateMs,
      Value<int> durationMs,
      Value<String?> imageUrl,
      Value<bool> isListened,
      Value<int> playPositionMs,
      required int createdAtMs,
      Value<bool> isExplicit,
      Value<bool> isNew,
      Value<bool> isDownloaded,
      Value<bool> isHidden,
      Value<int?> lastListenedAtMs,
      Value<int> rowid,
    });
typedef $$RssEpisodesTableUpdateCompanionBuilder =
    RssEpisodesCompanion Function({
      Value<String> id,
      Value<String> feedId,
      Value<String> title,
      Value<String?> description,
      Value<String> audioUrl,
      Value<int?> pubDateMs,
      Value<int> durationMs,
      Value<String?> imageUrl,
      Value<bool> isListened,
      Value<int> playPositionMs,
      Value<int> createdAtMs,
      Value<bool> isExplicit,
      Value<bool> isNew,
      Value<bool> isDownloaded,
      Value<bool> isHidden,
      Value<int?> lastListenedAtMs,
      Value<int> rowid,
    });

final class $$RssEpisodesTableReferences
    extends BaseReferences<_$AppDatabase, $RssEpisodesTable, RssEpisode> {
  $$RssEpisodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RssFeedsTable _feedIdTable(_$AppDatabase db) =>
      db.rssFeeds.createAlias('rss_episodes__feed_id__rss_feeds__id');

  $$RssFeedsTableProcessedTableManager get feedId {
    final $_column = $_itemColumn<String>('feed_id')!;

    final manager = $$RssFeedsTableTableManager(
      $_db,
      $_db.rssFeeds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_feedIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RssEpisodesTableFilterComposer
    extends Composer<_$AppDatabase, $RssEpisodesTable> {
  $$RssEpisodesTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pubDateMs => $composableBuilder(
    column: $table.pubDateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isListened => $composableBuilder(
    column: $table.isListened,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playPositionMs => $composableBuilder(
    column: $table.playPositionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExplicit => $composableBuilder(
    column: $table.isExplicit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDownloaded => $composableBuilder(
    column: $table.isDownloaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastListenedAtMs => $composableBuilder(
    column: $table.lastListenedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$RssFeedsTableFilterComposer get feedId {
    final $$RssFeedsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.rssFeeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RssFeedsTableFilterComposer(
            $db: $db,
            $table: $db.rssFeeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RssEpisodesTableOrderingComposer
    extends Composer<_$AppDatabase, $RssEpisodesTable> {
  $$RssEpisodesTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pubDateMs => $composableBuilder(
    column: $table.pubDateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isListened => $composableBuilder(
    column: $table.isListened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playPositionMs => $composableBuilder(
    column: $table.playPositionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExplicit => $composableBuilder(
    column: $table.isExplicit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDownloaded => $composableBuilder(
    column: $table.isDownloaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastListenedAtMs => $composableBuilder(
    column: $table.lastListenedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$RssFeedsTableOrderingComposer get feedId {
    final $$RssFeedsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.rssFeeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RssFeedsTableOrderingComposer(
            $db: $db,
            $table: $db.rssFeeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RssEpisodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RssEpisodesTable> {
  $$RssEpisodesTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  GeneratedColumn<int> get pubDateMs =>
      $composableBuilder(column: $table.pubDateMs, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get isListened => $composableBuilder(
    column: $table.isListened,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playPositionMs => $composableBuilder(
    column: $table.playPositionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isExplicit => $composableBuilder(
    column: $table.isExplicit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<bool> get isDownloaded => $composableBuilder(
    column: $table.isDownloaded,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<int> get lastListenedAtMs => $composableBuilder(
    column: $table.lastListenedAtMs,
    builder: (column) => column,
  );

  $$RssFeedsTableAnnotationComposer get feedId {
    final $$RssFeedsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.feedId,
      referencedTable: $db.rssFeeds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RssFeedsTableAnnotationComposer(
            $db: $db,
            $table: $db.rssFeeds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RssEpisodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RssEpisodesTable,
          RssEpisode,
          $$RssEpisodesTableFilterComposer,
          $$RssEpisodesTableOrderingComposer,
          $$RssEpisodesTableAnnotationComposer,
          $$RssEpisodesTableCreateCompanionBuilder,
          $$RssEpisodesTableUpdateCompanionBuilder,
          (RssEpisode, $$RssEpisodesTableReferences),
          RssEpisode,
          PrefetchHooks Function({bool feedId})
        > {
  $$RssEpisodesTableTableManager(_$AppDatabase db, $RssEpisodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RssEpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RssEpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RssEpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> feedId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> audioUrl = const Value.absent(),
                Value<int?> pubDateMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isListened = const Value.absent(),
                Value<int> playPositionMs = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<bool> isExplicit = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<bool> isDownloaded = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int?> lastListenedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssEpisodesCompanion(
                id: id,
                feedId: feedId,
                title: title,
                description: description,
                audioUrl: audioUrl,
                pubDateMs: pubDateMs,
                durationMs: durationMs,
                imageUrl: imageUrl,
                isListened: isListened,
                playPositionMs: playPositionMs,
                createdAtMs: createdAtMs,
                isExplicit: isExplicit,
                isNew: isNew,
                isDownloaded: isDownloaded,
                isHidden: isHidden,
                lastListenedAtMs: lastListenedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String feedId,
                required String title,
                Value<String?> description = const Value.absent(),
                required String audioUrl,
                Value<int?> pubDateMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isListened = const Value.absent(),
                Value<int> playPositionMs = const Value.absent(),
                required int createdAtMs,
                Value<bool> isExplicit = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<bool> isDownloaded = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int?> lastListenedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssEpisodesCompanion.insert(
                id: id,
                feedId: feedId,
                title: title,
                description: description,
                audioUrl: audioUrl,
                pubDateMs: pubDateMs,
                durationMs: durationMs,
                imageUrl: imageUrl,
                isListened: isListened,
                playPositionMs: playPositionMs,
                createdAtMs: createdAtMs,
                isExplicit: isExplicit,
                isNew: isNew,
                isDownloaded: isDownloaded,
                isHidden: isHidden,
                lastListenedAtMs: lastListenedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RssEpisodesTable, RssEpisode>(table),
                  $$RssEpisodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({feedId = false}) {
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
                    if (feedId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.feedId,
                                referencedTable: $$RssEpisodesTableReferences
                                    ._feedIdTable(db),
                                referencedColumn: $$RssEpisodesTableReferences
                                    ._feedIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$RssEpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RssEpisodesTable,
      RssEpisode,
      $$RssEpisodesTableFilterComposer,
      $$RssEpisodesTableOrderingComposer,
      $$RssEpisodesTableAnnotationComposer,
      $$RssEpisodesTableCreateCompanionBuilder,
      $$RssEpisodesTableUpdateCompanionBuilder,
      (RssEpisode, $$RssEpisodesTableReferences),
      RssEpisode,
      PrefetchHooks Function({bool feedId})
    >;
typedef $$PendingScrobblesTableCreateCompanionBuilder =
    PendingScrobblesCompanion Function({
      required String id,
      required String service,
      required String trackTitle,
      required String artistName,
      Value<String?> albumName,
      required int durationMs,
      required int timestampMs,
      required int createdAtMs,
      Value<int> retryCount,
      Value<int> rowid,
    });
typedef $$PendingScrobblesTableUpdateCompanionBuilder =
    PendingScrobblesCompanion Function({
      Value<String> id,
      Value<String> service,
      Value<String> trackTitle,
      Value<String> artistName,
      Value<String?> albumName,
      Value<int> durationMs,
      Value<int> timestampMs,
      Value<int> createdAtMs,
      Value<int> retryCount,
      Value<int> rowid,
    });

class $$PendingScrobblesTableFilterComposer
    extends Composer<_$AppDatabase, $PendingScrobblesTable> {
  $$PendingScrobblesTableFilterComposer({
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

  ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackTitle => $composableBuilder(
    column: $table.trackTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumName => $composableBuilder(
    column: $table.albumName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingScrobblesTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingScrobblesTable> {
  $$PendingScrobblesTableOrderingComposer({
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

  ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackTitle => $composableBuilder(
    column: $table.trackTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumName => $composableBuilder(
    column: $table.albumName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingScrobblesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingScrobblesTable> {
  $$PendingScrobblesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<String> get trackTitle => $composableBuilder(
    column: $table.trackTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get albumName =>
      $composableBuilder(column: $table.albumName, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );
}

class $$PendingScrobblesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingScrobblesTable,
          PendingScrobble,
          $$PendingScrobblesTableFilterComposer,
          $$PendingScrobblesTableOrderingComposer,
          $$PendingScrobblesTableAnnotationComposer,
          $$PendingScrobblesTableCreateCompanionBuilder,
          $$PendingScrobblesTableUpdateCompanionBuilder,
          (
            PendingScrobble,
            BaseReferences<
              _$AppDatabase,
              $PendingScrobblesTable,
              PendingScrobble
            >,
          ),
          PendingScrobble,
          PrefetchHooks Function()
        > {
  $$PendingScrobblesTableTableManager(
    _$AppDatabase db,
    $PendingScrobblesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingScrobblesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingScrobblesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingScrobblesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<String> trackTitle = const Value.absent(),
                Value<String> artistName = const Value.absent(),
                Value<String?> albumName = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> timestampMs = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingScrobblesCompanion(
                id: id,
                service: service,
                trackTitle: trackTitle,
                artistName: artistName,
                albumName: albumName,
                durationMs: durationMs,
                timestampMs: timestampMs,
                createdAtMs: createdAtMs,
                retryCount: retryCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String service,
                required String trackTitle,
                required String artistName,
                Value<String?> albumName = const Value.absent(),
                required int durationMs,
                required int timestampMs,
                required int createdAtMs,
                Value<int> retryCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingScrobblesCompanion.insert(
                id: id,
                service: service,
                trackTitle: trackTitle,
                artistName: artistName,
                albumName: albumName,
                durationMs: durationMs,
                timestampMs: timestampMs,
                createdAtMs: createdAtMs,
                retryCount: retryCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingScrobblesTable, PendingScrobble>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingScrobblesTable,
                    PendingScrobble
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingScrobblesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingScrobblesTable,
      PendingScrobble,
      $$PendingScrobblesTableFilterComposer,
      $$PendingScrobblesTableOrderingComposer,
      $$PendingScrobblesTableAnnotationComposer,
      $$PendingScrobblesTableCreateCompanionBuilder,
      $$PendingScrobblesTableUpdateCompanionBuilder,
      (
        PendingScrobble,
        BaseReferences<_$AppDatabase, $PendingScrobblesTable, PendingScrobble>,
      ),
      PendingScrobble,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ArtistsTableTableManager get artists =>
      $$ArtistsTableTableManager(_db, _db.artists);
  $$AlbumsTableTableManager get albums =>
      $$AlbumsTableTableManager(_db, _db.albums);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db, _db.tracks);
  $$PlaylistsTableTableManager get playlists =>
      $$PlaylistsTableTableManager(_db, _db.playlists);
  $$PlaylistItemsTableTableManager get playlistItems =>
      $$PlaylistItemsTableTableManager(_db, _db.playlistItems);
  $$RemoteServersTableTableManager get remoteServers =>
      $$RemoteServersTableTableManager(_db, _db.remoteServers);
  $$DownloadJobsTableTableManager get downloadJobs =>
      $$DownloadJobsTableTableManager(_db, _db.downloadJobs);
  $$PlayerSettingsTableTableManager get playerSettings =>
      $$PlayerSettingsTableTableManager(_db, _db.playerSettings);
  $$ArtistMetadataTableTableManager get artistMetadata =>
      $$ArtistMetadataTableTableManager(_db, _db.artistMetadata);
  $$GenresTableTableManager get genres =>
      $$GenresTableTableManager(_db, _db.genres);
  $$TrackGenresTableTableManager get trackGenres =>
      $$TrackGenresTableTableManager(_db, _db.trackGenres);
  $$ArtworksTableTableManager get artworks =>
      $$ArtworksTableTableManager(_db, _db.artworks);
  $$ArtistArtworksTableTableManager get artistArtworks =>
      $$ArtistArtworksTableTableManager(_db, _db.artistArtworks);
  $$AlbumArtworksTableTableManager get albumArtworks =>
      $$AlbumArtworksTableTableManager(_db, _db.albumArtworks);
  $$TrackArtworksTableTableManager get trackArtworks =>
      $$TrackArtworksTableTableManager(_db, _db.trackArtworks);
  $$AlbumArtistsTableTableManager get albumArtists =>
      $$AlbumArtistsTableTableManager(_db, _db.albumArtists);
  $$TrackArtistsTableTableManager get trackArtists =>
      $$TrackArtistsTableTableManager(_db, _db.trackArtists);
  $$PlaylistArtworksTableTableManager get playlistArtworks =>
      $$PlaylistArtworksTableTableManager(_db, _db.playlistArtworks);
  $$TagTypesTableTableManager get tagTypes =>
      $$TagTypesTableTableManager(_db, _db.tagTypes);
  $$TrackTagsTableTableManager get trackTags =>
      $$TrackTagsTableTableManager(_db, _db.trackTags);
  $$GenreMoodWeightsTableTableManager get genreMoodWeights =>
      $$GenreMoodWeightsTableTableManager(_db, _db.genreMoodWeights);
  $$TrackMoodScoresTableTableManager get trackMoodScores =>
      $$TrackMoodScoresTableTableManager(_db, _db.trackMoodScores);
  $$RssFeedsTableTableManager get rssFeeds =>
      $$RssFeedsTableTableManager(_db, _db.rssFeeds);
  $$RssEpisodesTableTableManager get rssEpisodes =>
      $$RssEpisodesTableTableManager(_db, _db.rssEpisodes);
  $$PendingScrobblesTableTableManager get pendingScrobbles =>
      $$PendingScrobblesTableTableManager(_db, _db.pendingScrobbles);
}

class TracksWithDetailsResult {
  final String id;
  final String path;
  final String title;
  final String? artistId;
  final String? albumId;
  final String? musicBrainzId;
  final int durationMs;
  final String format;
  final TrackSource source;
  final String? remotePath;
  final String? checksum;
  final int createdAtMs;
  final int? deleteAtMs;
  final int? trackNumber;
  final int? discNumber;
  final bool isExplicit;
  final bool isNew;
  final int playCount;
  final int skipCount;
  final int? bitrate;
  final int? sampleRate;
  final bool isCorrupted;
  final bool isFavorite;
  final int? lastPlayedAtMs;
  final String? artistName;
  final String? artistMusicBrainzId;
  final String? albumTitle;
  final String? albumMusicBrainzId;
  final int? albumYear;
  final String? albumArtistName;
  final String? albumArtistMusicBrainzId;
  final String? artworkSourcePath;
  final String? artworkSmallPath;
  final String? artworkMediumPath;
  final String? artworkLargePath;
  TracksWithDetailsResult({
    required this.id,
    required this.path,
    required this.title,
    this.artistId,
    this.albumId,
    this.musicBrainzId,
    required this.durationMs,
    required this.format,
    required this.source,
    this.remotePath,
    this.checksum,
    required this.createdAtMs,
    this.deleteAtMs,
    this.trackNumber,
    this.discNumber,
    required this.isExplicit,
    required this.isNew,
    required this.playCount,
    required this.skipCount,
    this.bitrate,
    this.sampleRate,
    required this.isCorrupted,
    required this.isFavorite,
    this.lastPlayedAtMs,
    this.artistName,
    this.artistMusicBrainzId,
    this.albumTitle,
    this.albumMusicBrainzId,
    this.albumYear,
    this.albumArtistName,
    this.albumArtistMusicBrainzId,
    this.artworkSourcePath,
    this.artworkSmallPath,
    this.artworkMediumPath,
    this.artworkLargePath,
  });
}
