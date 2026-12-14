import 'package:flutter/material.dart';
import 'movie_model.dart';
import 'movie_service.dart';
import 'storage_service.dart';

class AppProvider extends ChangeNotifier {
  final MovieService service = MovieService();

  List<Movie> popularMovies = [];
  List<Movie> topRatedMovies = [];
  List<Movie> trendingMovies = [];
  List<Movie> searchResults = [];
  List<Movie> savedMovies = [];

  List<int> favoriteIds = [];
  List<int> watchlistIds = [];

  bool isLoading = false;
  String errorMessage = '';

  AppProvider() {
    favoriteIds = StorageService.getFavorites();
    watchlistIds = StorageService.getWatchlist();
    loadMovies();
  }

  List<Movie> get allMovies {
    final Map<int, Movie> movies = {};

    for (final movie in [
      ...popularMovies,
      ...topRatedMovies,
      ...trendingMovies,
      ...searchResults,
      ...savedMovies,
    ]) {
      movies[movie.id] = movie;
    }

    return movies.values.toList();
  }

  Future<void> loadMovies() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      popularMovies = await service.getMovies('popular');
      topRatedMovies = await service.getMovies('top_rated');
      trendingMovies = await service.getMovies('now_playing');

      await loadSavedMovies();
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadSavedMovies() async {
    final ids = {...favoriteIds, ...watchlistIds}.toList();

    final existingIds = allMovies.map((movie) => movie.id).toSet();

    final missingIds = ids.where((id) => !existingIds.contains(id));

    for (final id in missingIds) {
      try {
        final movie = await service.getMovieDetails(id);
        savedMovies.add(movie);
      } catch (e) {
        continue;
      }
    }
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      searchResults = await service.searchMovies(query);
      errorMessage = '';
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  void toggleFavorite(int id) {
    if (favoriteIds.contains(id)) {
      favoriteIds.remove(id);
    } else {
      favoriteIds.add(id);
    }

    StorageService.saveFavorites(favoriteIds);
    notifyListeners();
  }

  void toggleWatchlist(int id) {
    if (watchlistIds.contains(id)) {
      watchlistIds.remove(id);
    } else {
      watchlistIds.add(id);
    }

    StorageService.saveWatchlist(watchlistIds);
    notifyListeners();
  }

  List<Movie> get favorites {
    return allMovies
        .where((movie) => favoriteIds.contains(movie.id))
        .toList();
  }

  List<Movie> get watchlist {
    return allMovies
        .where((movie) => watchlistIds.contains(movie.id))
        .toList();
  }
}