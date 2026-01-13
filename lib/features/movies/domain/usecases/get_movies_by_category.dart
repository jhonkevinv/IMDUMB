
import 'package:dartz/dartz.dart';
import 'package:imdumb/core/error/failures.dart';
import 'package:imdumb/features/movies/domain/entities/movie.dart';
import 'package:imdumb/features/movies/domain/repositories/movie_repository.dart';

class GetMoviesByCategory {
  final MovieRepository repository;

  GetMoviesByCategory(this.repository);

  Future<Either<Failure, List<Movie>>> call(int categoryId) async {
    return await repository.getMoviesByCategory(categoryId);
  }
}
