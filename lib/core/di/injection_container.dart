import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:imdumb/core/config/app_config.dart';
import 'package:imdumb/features/movies/data/datasources/movie_remote_datasource.dart';
import 'package:imdumb/features/movies/data/repositories/movie_repository_impl.dart';
import 'package:imdumb/features/movies/domain/repositories/movie_repository.dart';
import 'package:imdumb/features/movies/domain/usecases/get_categories.dart';
import 'package:imdumb/features/movies/domain/usecases/get_movie_detail.dart';
import 'package:imdumb/features/movies/domain/usecases/get_movies_by_category.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_bloc.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies(AppConfig config) async {
  // External dependencies
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    ),
  );

  // Data sources
  sl.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetCategories(sl()));
  sl.registerLazySingleton(() => GetMoviesByCategory(sl()));
  sl.registerLazySingleton(() => GetMovieDetail(sl()));

  // BLoC
  sl.registerFactory(
    () => MoviesBloc(
      getCategories: sl(),
      getMoviesByCategory: sl(),
      getMovieDetail: sl(),
    ),
  );
}
