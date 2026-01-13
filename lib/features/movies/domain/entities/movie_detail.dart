import 'package:equatable/equatable.dart';

class MovieDetail extends Equatable {
  final int id;
  final String title;
  final String? overview;
  final String? posterPath;
  final List<String> backdropImages;
  final double? voteAverage;
  final String? releaseDate;
  final List<String>? genres;
  final List<String> cast;
  final String? htmlDescription;

  const MovieDetail({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropImages = const [],
    this.voteAverage,
    this.releaseDate,
    this.genres,
    this.cast = const [],
    this.htmlDescription,
  });

  String get fullPosterPath => posterPath != null
      ? 'https://image.tmdb.org/t/p/w500$posterPath'
      : 'https://via.placeholder.com/500x750?text=No+Image';

  List<String> get fullBackdropImages => backdropImages
      .map((path) => 'https://image.tmdb.org/t/p/w1280$path')
      .toList();

  @override
  List<Object?> get props => [
        id,
        title,
        overview,
        posterPath,
        backdropImages,
        voteAverage,
        releaseDate,
        genres,
        cast,
        htmlDescription,
      ];
}
