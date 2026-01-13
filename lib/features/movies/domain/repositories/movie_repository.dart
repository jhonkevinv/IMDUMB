import 'package:dartz/dartz.dart';
import 'package:imdumb/core/error/failures.dart';
import 'package:imdumb/features/movies/domain/entities/category.dart';
import 'package:imdumb/features/movies/domain/entities/movie.dart';
import 'package:imdumb/features/movies/domain/entities/movie_detail.dart';

abstract class MovieRepository {
  Future<Either<Failure, List<Category>>> getCategories();
  Future<Either<Failure, List<Movie>>> getMoviesByCategory(int categoryId);
  Future<Either<Failure, MovieDetail>> getMovieDetail(int movieId);
}
