
import 'package:dio/dio.dart';
import 'package:imdumb/core/utils/constants.dart';
import 'package:imdumb/features/movies/data/models/category_model.dart';
import 'package:imdumb/features/movies/data/models/movie_detail_model.dart';
import 'package:imdumb/features/movies/data/models/movie_model.dart';

abstract class MovieRemoteDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<List<MovieModel>> getMoviesByCategory(int categoryId);
  Future<MovieDetailModel> getMovieDetail(int movieId);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final Dio dio;

  MovieRemoteDataSourceImpl(this.dio);

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await dio.get(
        '/genre/movie/list',
        queryParameters: {'api_key': AppConstants.apiKey, 'language': 'es-ES'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> genres = response.data['genres'];
        return genres
            .map((json) => CategoryModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Error al obtener categorías');
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }

  @override
  Future<List<MovieModel>> getMoviesByCategory(int categoryId) async {
    try {
      final response = await dio.get(
        '/discover/movie',
        queryParameters: {
          'api_key': AppConstants.apiKey,
          'language': 'es-ES',
          'with_genres': categoryId,
          'sort_by': 'popularity.desc',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> movies = response.data['results'];
        return movies.map((json) => MovieModel.fromJson(json)).toList();
      } else {
        throw Exception('Error al obtener películas');
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }

  @override
  Future<MovieDetailModel> getMovieDetail(int movieId) async {
    try {
      final response = await dio.get(
        '/movie/$movieId',
        queryParameters: {
          'api_key': AppConstants.apiKey,
          'language': 'es-ES',
          'append_to_response': 'credits,images',
        },
      );

      if (response.statusCode == 200) {
        return MovieDetailModel.fromJson(response.data);
      } else {
        throw Exception('Error al obtener detalle de película');
      }
    } on DioException catch (e) {
      throw Exception('Error de red: ${e.message}');
    }
  }
}
