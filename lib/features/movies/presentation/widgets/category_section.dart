import 'package:flutter/material.dart';
import 'package:imdumb/features/movies/domain/entities/category.dart';
import 'package:imdumb/features/movies/domain/entities/movie.dart';
import 'movie_card.dart';

class CategorySection extends StatelessWidget {
  final Category category;
  final List<Movie> movies;
  final Function(Movie) onMovieTap;
  final VoidCallback onLoadMovies;

  const CategorySection({
    super.key,
    required this.category,
    required this.movies,
    required this.onMovieTap,
    required this.onLoadMovies,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onLoadMovies();
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
          child: Text(
            category.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 300,
          child: movies.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  key: PageStorageKey<int>(category.id),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    return MovieCard(
                      movie: movies[index],
                      onTap: () => onMovieTap(movies[index]),
                    );
                  },
                ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
