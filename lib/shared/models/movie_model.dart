import 'package:equatable/equatable.dart';
import '../enums/movie_source.dart';

class MovieModel extends Equatable {
  final String id;
  final int? tmdbId;
  final String title;
  final String slug;
  final String? description;
  final String? releaseDate;
  final int? runtime;
  final String? posterUrl;
  final String? backdropUrl;
  final String? imdbId;
  final String? language;
  final List<String> genres;
  final MovieSource source;
  final double tmdbRating;
  final int tmdbVoteCount;
  final String? status;
  final List<CastMember> cast;
  final NepaliMovieDetail? nepaliDetail;

  const MovieModel({
    required this.id,
    this.tmdbId,
    required this.title,
    required this.slug,
    this.description,
    this.releaseDate,
    this.runtime,
    this.posterUrl,
    this.backdropUrl,
    this.imdbId,
    this.language,
    this.genres = const [],
    this.source = MovieSource.tmdb,
    this.tmdbRating = 0.0,
    this.tmdbVoteCount = 0,
    this.status,
    this.cast = const [],
    this.nepaliDetail,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as String,
      tmdbId: json['tmdbId'] as int?,
      title: json['title'] as String? ?? json['original_title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? json['overview'] as String?,
      releaseDate: json['releaseDate'] as String? ?? json['release_date'] as String?,
      runtime: json['runtime'] as int?,
      posterUrl: json['posterUrl'] as String? ?? json['poster_path'] as String?,
      backdropUrl: json['backdropUrl'] as String? ?? json['backdrop_path'] as String?,
      imdbId: json['imdbId'] as String?,
      language: json['language'] as String? ?? json['original_language'] as String?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => g is String ? g : (g as Map)['name'] as String)
              .toList() ??
          [],
      source: MovieSource.fromString(json['source'] as String? ?? 'TMDB'),
      tmdbRating: (json['tmdbRating'] as num? ?? json['vote_average'] as num? ?? 0.0)
          .toDouble(),
      tmdbVoteCount: json['tmdbVoteCount'] as int? ?? json['vote_count'] as int? ?? 0,
      status: json['status'] as String?,
      cast: (json['cast'] as List<dynamic>?)
              ?.map((c) => CastMember.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      nepaliDetail: json['nepaliDetail'] != null
          ? NepaliMovieDetail.fromJson(json['nepaliDetail'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tmdbId': tmdbId,
      'title': title,
      'slug': slug,
      'description': description,
      'releaseDate': releaseDate,
      'runtime': runtime,
      'posterUrl': posterUrl,
      'backdropUrl': backdropUrl,
      'imdbId': imdbId,
      'language': language,
      'genres': genres,
      'source': source.name,
      'tmdbRating': tmdbRating,
      'tmdbVoteCount': tmdbVoteCount,
      'status': status,
      'cast': cast.map((c) => c.toJson()).toList(),
      'nepaliDetail': nepaliDetail?.toJson(),
    };
  }

  MovieModel copyWith({
    String? id,
    int? tmdbId,
    String? title,
    String? slug,
    String? description,
    String? releaseDate,
    int? runtime,
    String? posterUrl,
    String? backdropUrl,
    String? imdbId,
    String? language,
    List<String>? genres,
    MovieSource? source,
    double? tmdbRating,
    int? tmdbVoteCount,
    String? status,
    List<CastMember>? cast,
    NepaliMovieDetail? nepaliDetail,
  }) {
    return MovieModel(
      id: id ?? this.id,
      tmdbId: tmdbId ?? this.tmdbId,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      releaseDate: releaseDate ?? this.releaseDate,
      runtime: runtime ?? this.runtime,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      imdbId: imdbId ?? this.imdbId,
      language: language ?? this.language,
      genres: genres ?? this.genres,
      source: source ?? this.source,
      tmdbRating: tmdbRating ?? this.tmdbRating,
      tmdbVoteCount: tmdbVoteCount ?? this.tmdbVoteCount,
      status: status ?? this.status,
      cast: cast ?? this.cast,
      nepaliDetail: nepaliDetail ?? this.nepaliDetail,
    );
  }

  @override
  List<Object?> get props => [
        id,
        tmdbId,
        title,
        slug,
        description,
        releaseDate,
        runtime,
        posterUrl,
        backdropUrl,
        genres,
        source,
        tmdbRating,
        status,
      ];
}

class CastMember extends Equatable {
  final String? id;
  final String personId;
  final String name;
  final String? profileImage;
  final String role;
  final String? characterName;
  final int orderIndex;

  const CastMember({
    this.id,
    required this.personId,
    required this.name,
    this.profileImage,
    required this.role,
    this.characterName,
    this.orderIndex = 0,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      id: json['id'] as String?,
      personId: json['personId'] as String? ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      profileImage: json['profileImage'] as String? ?? json['profile_path'] as String?,
      role: json['role'] as String? ?? 'ACTOR',
      characterName: json['characterName'] as String? ?? json['character'] as String?,
      orderIndex: json['orderIndex'] as int? ?? json['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'personId': personId,
      'name': name,
      'profileImage': profileImage,
      'role': role,
      'characterName': characterName,
      'orderIndex': orderIndex,
    };
  }

  @override
  List<Object?> get props => [id, personId, name, profileImage, role, characterName];
}

class NepaliMovieDetail extends Equatable {
  final String? productionHouse;
  final String? distributor;
  final int? boxOfficeNpr;
  final List<String> awards;
  final String? extraNotes;

  const NepaliMovieDetail({
    this.productionHouse,
    this.distributor,
    this.boxOfficeNpr,
    this.awards = const [],
    this.extraNotes,
  });

  factory NepaliMovieDetail.fromJson(Map<String, dynamic> json) {
    return NepaliMovieDetail(
      productionHouse: json['productionHouse'] as String?,
      distributor: json['distributor'] as String?,
      boxOfficeNpr: json['boxOfficeNpr'] as int?,
      awards: (json['awards'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      extraNotes: json['extraNotes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productionHouse': productionHouse,
      'distributor': distributor,
      'boxOfficeNpr': boxOfficeNpr,
      'awards': awards,
      'extraNotes': extraNotes,
    };
  }

  @override
  List<Object?> get props => [productionHouse, distributor, boxOfficeNpr, awards];
}
