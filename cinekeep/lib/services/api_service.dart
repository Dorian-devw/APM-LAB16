import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  // OMDb API Key configurada
  static const String omdbApiKey = 'ff333750';
  static const String omdbUrl = 'https://www.omdbapi.com/';

  // IP local detectada de tu computadora en la red Wi-Fi
  static const String localPcIp = '10.88.222.240';

  // Configuración dinámica del host de la API local según la plataforma
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    } else {
      // Usamos la IP de tu PC para que funcione tanto en celular físico (conectado al mismo Wi-Fi) como en emulador
      return 'http://$localPcIp:3000/api';
    }
  }

  // --- MÉTODOS DE LA API DE CINEKEEP (CRUD) ---

  Future<List<Movie>> fetchMovies() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/movies'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar películas de la watchlist: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión a la API Watchlist ($baseUrl): $e');
    }
  }

  Future<Movie> createMovie(Movie movie) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/movies'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(movie.toMap()),
      );

      if (response.statusCode == 201) {
        return Movie.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al crear película: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión a la API: $e');
    }
  }

  Future<Movie> updateMovie(Movie movie) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/movies/${movie.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(movie.toMap()),
      );

      if (response.statusCode == 200) {
        return Movie.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al actualizar película: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión a la API: $e');
    }
  }

  Future<void> deleteMovie(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/movies/$id'));

      if (response.statusCode != 200) {
        throw Exception('Error al eliminar película: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Fallo de conexión a la API: $e');
    }
  }

  // --- MÉTODOS DE LA API DE OMDB (BÚSQUEDA) ---

  Future<List<Map<String, dynamic>>> searchOmdb(String query) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final response = await http.get(Uri.parse('$omdbUrl?apikey=$omdbApiKey&s=$encodedQuery&type=movie'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['Response'] == 'True') {
          final List<dynamic> searchResults = data['Search'];
          return List<Map<String, dynamic>>.from(searchResults);
        } else {
          return [];
        }
      } else {
        throw Exception('Error en respuesta de OMDb: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al buscar en OMDb: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchOmdbDetails(String imdbId) async {
    try {
      final response = await http.get(Uri.parse('$omdbUrl?apikey=$omdbApiKey&i=$imdbId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return data;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener detalles de OMDb: $e');
    }
  }
}
