import 'package:imdumb/features/movies/domain/entities/movie_detail.dart';

class MovieDetailModel extends MovieDetail {
  const MovieDetailModel({
    required super.id,
    required super.title,
    super.overview,
    super.posterPath,
    super.backdropImages,
    super.voteAverage,
    super.releaseDate,
    super.genres,
    super.cast,
    super.htmlDescription,
  });

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final List<String> backdropImages = [];
    if (json['backdrop_path'] != null) {
      backdropImages.add(json['backdrop_path'] as String);
    }
    if (json['images'] != null && json['images']['backdrops'] != null) {
      final backdrops = json['images']['backdrops'] as List;
      for (var backdrop in backdrops.take(5)) {
        if (backdrop['file_path'] != null) {
          backdropImages.add(backdrop['file_path'] as String);
        }
      }
    }

    final List<String> cast = [];
    if (json['credits'] != null && json['credits']['cast'] != null) {
      final castList = json['credits']['cast'] as List;
      for (var actor in castList.take(10)) {
        if (actor['name'] != null) {
          cast.add(actor['name'] as String);
        }
      }
    }

    final overview = json['overview'] as String? ?? '';
    final htmlDescription = overview.isNotEmpty
        ? '<p>$overview</p>'
        : '<p>No hay descripción disponible.</p>';

    return MovieDetailModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'Sin título',
      overview: overview,
      posterPath: json['poster_path'] as String?,
      backdropImages: backdropImages,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      releaseDate: json['release_date'] as String?,
      genres: json['genres'] != null
          ? (json['genres'] as List)
              .map((e) => e['name'] as String)
              .toList()
          : null,
      cast: cast,
      htmlDescription: htmlDescription,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_images': backdropImages,
      'vote_average': voteAverage,
      'release_date': releaseDate,
      'genres': genres,
      'cast': cast,
      'html_description': htmlDescription,
    };
  }
}