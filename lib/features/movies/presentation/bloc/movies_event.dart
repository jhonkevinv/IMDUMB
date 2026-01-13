import 'package:equatable/equatable.dart';

abstract class MoviesEvent extends Equatable {
  const MoviesEvent();

  @override
  List<Object> get props => [];
}

class LoadCategories extends MoviesEvent {
  const LoadCategories();
}

class LoadMoviesByCategory extends MoviesEvent {
  final int categoryId;

  const LoadMoviesByCategory(this.categoryId);

  @override
  List<Object> get props => [categoryId];
}

class LoadMovieDetail extends MoviesEvent {
  final int movieId;

  const LoadMovieDetail(this.movieId);

  @override
  List<Object> get props => [movieId];
}
