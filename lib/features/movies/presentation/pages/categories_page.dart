import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imdumb/features/movies/domain/entities/category.dart';
import 'package:imdumb/features/movies/domain/entities/movie.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_bloc.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_event.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_state.dart';
import 'package:imdumb/features/movies/presentation/widgets/category_section.dart';
import 'movie_detail_page.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final ScrollController _scrollController = ScrollController();
  List<Category>? _previousCategories;
  Map<int, List<Movie>>? _previousMoviesByCategory;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('IMDUMB'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          SizedBox(height: 20,),
          Text('Categorías de Películas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
          SizedBox(height: 5,),
          Flexible(child: BlocBuilder<MoviesBloc, MoviesState>(
            builder: (context, state) {
              if (state is MoviesInitial) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<MoviesBloc>().add(const LoadCategories());
                });
              }

              if (state is MoviesLoading && _previousCategories == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is MoviesError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${state.message}',
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<MoviesBloc>().add(const LoadCategories());
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                );
              }

              List<Category> categories;
              Map<int, List<Movie>> moviesByCategory;

              if (state is CategoriesLoaded || state is MoviesLoaded || state is MovieDetailLoaded) {
                categories = state is CategoriesLoaded
                    ? state.categories
                    : state is MoviesLoaded
                    ? state.categories
                    : (state as MovieDetailLoaded).categories;
                moviesByCategory = state is MoviesLoaded
                    ? state.moviesByCategory
                    : state is MovieDetailLoaded
                    ? state.moviesByCategory
                    : <int, List<Movie>>{};

                _previousCategories = categories;
                _previousMoviesByCategory = moviesByCategory;
              } else if (state is MoviesLoading && _previousCategories != null) {
                categories = _previousCategories!;
                moviesByCategory = _previousMoviesByCategory ?? <int, List<Movie>>{};
              } else {
                return const Center(child: Text('No hay datos disponibles'));
              }

              return ListView.builder(
                controller: _scrollController,
                key: const PageStorageKey('categories_list'),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return CategorySection(
                    category: category,
                    movies: moviesByCategory[category.id] ?? [],
                    onMovieTap: (movie) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MovieDetailPage(movieId: movie.id),
                        ),
                      );
                    },
                    onLoadMovies: () {
                      context.read<MoviesBloc>().add(
                        LoadMoviesByCategory(category.id),
                      );
                    },
                  );
                },
              );
            },
          ),)
        ],
      ),
    );
  }
}
