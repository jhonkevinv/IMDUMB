import 'package:equatable/equatable.dart';
import 'package:imdumb/features/movies/domain/entities/category.dart';
import 'package:imdumb/features/movies/domain/entities/movie.dart';
import 'package:imdumb/features/movies/domain/entities/movie_detail.dart';

abstract class MoviesState extends Equatable {
  const MoviesState();

  @override
  List<Object> get props => [];
}

class MoviesInitial extends MoviesState {}

class MoviesLoading extends MoviesState {}

class CategoriesLoaded extends MoviesState {
  final List<Category> categories;
  final Map<int, List<Movie>> moviesByCategory;

  const CategoriesLoaded({
    required this.categories,
    this.moviesByCategory = const {},
  });

  @override
  List<Object> get props => [categories, moviesByCategory];
}

class MoviesLoaded extends MoviesState {
  final List<Category> categories;
  final Map<int, List<Movie>> moviesByCategory;

  const MoviesLoaded({
    required this.categories,
    required this.moviesByCategory,
  });

  @override
  List<Object> get props => [categories, moviesByCategory];
}

class MovieDetailLoaded extends MoviesState {
  final MovieDetail movieDetail;
  final List<Category> categories;
  final Map<int, List<Movie>> moviesByCategory;

  const MovieDetailLoaded({
    required this.movieDetail,
    this.categories = const [],
    this.moviesByCategory = const {},
  });

  @override
  List<Object> get props => [movieDetail, categories, moviesByCategory];
}

class MoviesError extends MoviesState {
  final String message;

  const MoviesError(this.message);

  @override
  List<Object> get props => [message];
}
