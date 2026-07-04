import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class MovieProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Movie> _movies = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Movie> get movies => _movies;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Cargar películas
  Future<void> loadMovies() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _movies = await _apiService.fetchMovies();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Agregar película
  Future<bool> addMovie(Movie movie) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newMovie = await _apiService.createMovie(movie);
      _movies.add(newMovie);
      _errorMessage = '';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Actualizar película
  Future<bool> updateMovie(Movie movie) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updatedMovie = await _apiService.updateMovie(movie);
      final index = _movies.indexWhere((m) => m.id == updatedMovie.id);
      if (index != -1) {
        _movies[index] = updatedMovie;
      }
      _errorMessage = '';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Alternar estado de visto
  Future<void> toggleWatched(Movie movie) async {
    final updatedMovie = movie.copyWith(watched: !movie.watched);
    await updateMovie(updatedMovie);
  }

  // Eliminar película
  Future<bool> deleteMovie(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.deleteMovie(id);
      _movies.removeWhere((m) => m.id == id);
      _errorMessage = '';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
