import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:imdumb/core/utils/constants.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_bloc.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_event.dart';
import 'package:imdumb/features/movies/presentation/bloc/movies_state.dart';
import 'package:imdumb/features/movies/presentation/widgets/recommendation_modal.dart';

class MovieDetailPage extends StatefulWidget {
  final int movieId;

  const MovieDetailPage({super.key, required this.movieId});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  PageController? _pageController;
  Timer? _autoPlayTimer;
  bool _hasRequestedDetail = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  void _startAutoPlay(int imageCount) {
    if (imageCount <= 1) return;
    
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_pageController != null && _pageController!.hasClients) {
        final currentPage = _pageController!.page!.toInt();
        final nextPage = (currentPage + 1) % imageCount;
        _pageController!.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MoviesBloc, MoviesState>(
        builder: (context, state) {
          // Cargar detalle al iniciar si no está cargado y no se ha solicitado ya
          if (!_hasRequestedDetail && 
              (state is! MovieDetailLoaded ||
               (state is MovieDetailLoaded && state.movieDetail.id != widget.movieId))) {
            _hasRequestedDetail = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                context.read<MoviesBloc>().add(LoadMovieDetail(widget.movieId));
              }
            });
          }
          if (state is MoviesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MoviesError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MoviesBloc>().add(LoadMovieDetail(widget.movieId));
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (state is MovieDetailLoaded) {
            final movie = state.movieDetail;
            print('movie: $movie');
            return CustomScrollView(
              slivers: [
                // AppBar con imagen de fondo
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  leading: Container(
                    margin: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: movie.backdropImages.isNotEmpty
                        ? Builder(
                            builder: (context) {
                              // Iniciar auto-play si hay más de una imagen
                              if (movie.backdropImages.length > 1) {
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  _startAutoPlay(movie.backdropImages.length);
                                });
                              }
                              return PageView.builder(
                                controller: _pageController,
                                itemCount: movie.backdropImages.length,
                                itemBuilder: (context, index) {
                                  return Image.network(
                                    '${AppConstants.urlBaseImage}${movie.backdropImages[index]}',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.movie,
                                          size: 50,
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.movie, size: 100),
                          ),
                  ),
                ),
                // Contenido
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Título y calificación
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                movie.title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (movie.voteAverage != null)
                              Container(
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple,
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      movie.voteAverage!.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Descripción HTML
                        if (movie.htmlDescription != null)
                          Html(
                            data: movie.htmlDescription,
                            style: {
                              'p': Style(
                                fontSize: FontSize(16),
                                lineHeight: const LineHeight(1.5),
                              ),
                            },
                          ),
                        const SizedBox(height: 24),
                        // Actores
                        if (movie.cast.isNotEmpty) ...[
                          const Text(
                            'Actores',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: movie.cast.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.deepPurple[100],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Center(
                                    child: Text(
                                      movie.cast[index],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        // Espacio para el botón fijo
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const Center(child: Text('No hay datos disponibles'));
        },
      ),
      // Botón fijo inferior
      bottomNavigationBar: BlocBuilder<MoviesBloc, MoviesState>(
        builder: (context, state) {
          if (state is MovieDetailLoaded) {
            return Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) =>
                        RecommendationModal(movie: state.movieDetail),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Recomendar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
