
import 'package:dartz/dartz.dart';
import 'package:imdumb/core/error/failures.dart';
import 'package:imdumb/features/movies/domain/entities/movie_detail.dart';
import 'package:imdumb/features/movies/domain/repositories/movie_repository.dart';

class GetMovieDetail {
  final MovieRepository repository;

  GetMovieDetail(this.repository);

  Future<Either<Failure, MovieDetail>> call(int movieId) async {
    return await repository.getMovieDetail(movieId);
  }
}
