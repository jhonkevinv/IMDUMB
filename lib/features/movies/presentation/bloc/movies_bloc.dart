import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imdumb/features/movies/domain/entities/category.dart';
import 'package:imdumb/features/movies/domain/entities/movie.dart';
import 'package:imdumb/features/movies/domain/usecases/get_categories.dart';
import 'package:imdumb/features/movies/domain/usecases/get_movie_detail.dart';
import 'package:imdumb/features/movies/domain/usecases/get_movies_by_category.dart';
import 'movies_event.dart';
import 'movies_state.dart';

class MoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetCategories getCategories;
  final GetMoviesByCategory getMoviesByCategory;
  final GetMovieDetail getMovieDetail;

  MoviesBloc({
    required this.getCategories,
    required this.getMoviesByCategory,
    required this.getMovieDetail,
  }) : super(MoviesInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<LoadMoviesByCategory>(_onLoadMoviesByCategory);
    on<LoadMovieDetail>(_onLoadMovieDetail);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<MoviesState> emit,
  ) async {
    emit(MoviesLoading());
    final result = await getCategories();
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (categories) => emit(CategoriesLoaded(categories: categories)),
    );
  }

  Future<void> _onLoadMoviesByCategory(
    LoadMoviesByCategory event,
    Emitter<MoviesState> emit,
  ) async {
    final currentState = state;
    if (currentState is CategoriesLoaded || 
        currentState is MoviesLoaded || 
        currentState is MovieDetailLoaded) {
      final existingCategories = currentState is CategoriesLoaded
          ? currentState.categories
          : currentState is MoviesLoaded
              ? currentState.categories
              : (currentState as MovieDetailLoaded).categories;
      final existingMovies = currentState is MoviesLoaded
          ? Map<int, List<Movie>>.from(currentState.moviesByCategory)
          : currentState is MovieDetailLoaded
              ? Map<int, List<Movie>>.from(currentState.moviesByCategory)
              : <int, List<Movie>>{};

      if (existingMovies.containsKey(event.categoryId)) {
        return;
      }

      emit(MoviesLoading());
      final result = await getMoviesByCategory(event.categoryId);
      result.fold(
        (failure) => emit(MoviesError(failure.message)),
        (movies) {
          existingMovies[event.categoryId] = movies;
          emit(MoviesLoaded(
            categories: existingCategories,
            moviesByCategory: existingMovies,
          ));
        },
      );
    }
  }

  Future<void> _onLoadMovieDetail(
    LoadMovieDetail event,
    Emitter<MoviesState> emit,
  ) async {
    if (state is MoviesLoading) {
      return;
    }

    final currentState = state;
    List<Category> existingCategories = [];
    Map<int, List<Movie>> existingMovies = {};
    
    if (currentState is MovieDetailLoaded) {
      existingCategories = currentState.categories;
      existingMovies = Map<int, List<Movie>>.from(currentState.moviesByCategory);
    } else if (currentState is CategoriesLoaded) {
      existingCategories = currentState.categories;
      existingMovies = Map<int, List<Movie>>.from(currentState.moviesByCategory);
    } else if (currentState is MoviesLoaded) {
      existingCategories = currentState.categories;
      existingMovies = Map<int, List<Movie>>.from(currentState.moviesByCategory);
    }

    emit(MoviesLoading());
    final result = await getMovieDetail(event.movieId);
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (movieDetail) => emit(MovieDetailLoaded(
        movieDetail: movieDetail,
        categories: existingCategories,
        moviesByCategory: existingMovies,
      )),
    );
  }
}
