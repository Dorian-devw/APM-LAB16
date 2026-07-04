import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class AddMovieScreen extends StatefulWidget {
  const AddMovieScreen({Key? key}) : super(key: key);

  @override
  State<AddMovieScreen> createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  // Controladores para poder auto-rellenar con OMDb
  final _titleController = TextEditingController();
  final _directorController = TextEditingController();
  final _yearController = TextEditingController();
  final _posterUrlController = TextEditingController();
  final _reviewController = TextEditingController();

  double _rating = 3.0;
  bool _watched = false;
  bool _isSearching = false;

  @override
  void dispose() {
    _titleController.dispose();
    _directorController.dispose();
    _yearController.dispose();
    _posterUrlController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  // Método para buscar películas en OMDb y mostrar un diálogo de selección
  Future<void> _searchAndFillMovie() async {
    final query = _titleController.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe un título en el campo de texto para buscar en OMDb'),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }

    setState(() => _isSearching = true);

    try {
      final results = await _apiService.searchOmdb(query);
      setState(() => _isSearching = false);

      if (results.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se encontraron películas en OMDb con ese nombre'),
              backgroundColor: Colors.orangeAccent,
            ),
          );
        }
        return;
      }

      // Mostrar diálogo para seleccionar la película correcta
      if (mounted) {
        final selectedImdbId = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF161522),
            title: const Text('Resultados en OMDb', style: TextStyle(color: Colors.white)),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final movieData = results[index];
                  final title = movieData['Title'] ?? 'Sin título';
                  final year = movieData['Year'] ?? '';
                  final imdbId = movieData['imdbID'];
                  final poster = movieData['Poster'];

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: poster != 'N/A' && poster != null
                        ? Image.network(poster, width: 40, fit: BoxFit.cover)
                        : const Icon(Icons.movie, color: Colors.white30),
                    title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(year, style: const TextStyle(color: Colors.white54)),
                    onTap: () => Navigator.pop(context, imdbId),
                  );
                },
              ),
            ),
          ),
        );

        if (selectedImdbId != null) {
          // Obtener los detalles completos de la película seleccionada
          _fetchAndPopulateMovieDetails(selectedImdbId);
        }
      }
    } catch (e) {
      setState(() => _isSearching = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al conectar con OMDb: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // Obtener detalles de OMDb y auto-rellenar el formulario
  Future<void> _fetchAndPopulateMovieDetails(String imdbId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.amber)),
    );

    try {
      final details = await _apiService.fetchOmdbDetails(imdbId);
      if (mounted) Navigator.pop(context); // Cerrar indicador de carga

      if (details != null) {
        setState(() {
          _titleController.text = details['Title'] ?? '';
          _directorController.text = details['Director'] ?? 'Desconocido';
          _yearController.text = details['Year']?.toString().substring(0, 4) ?? '';
          
          final poster = details['Poster'];
          if (poster != 'N/A' && poster != null) {
            _posterUrlController.text = poster;
          }

          // Convertir rating de OMDb (ej. "8.2") a nuestra escala de 5.0 estrellas
          final imdbRatingStr = details['imdbRating'];
          if (imdbRatingStr != null && imdbRatingStr != 'N/A') {
            final parsedRating = double.tryParse(imdbRatingStr);
            if (parsedRating != null) {
              _rating = (parsedRating / 2.0).clamp(0.0, 5.0);
            }
          }
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Datos rellenados desde OMDb!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Cerrar carga en caso de error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al obtener detalles: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final movie = Movie(
      id: '',
      title: _titleController.text.trim(),
      director: _directorController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      rating: _rating,
      review: _reviewController.text.trim(),
      watched: _watched,
      posterUrl: _posterUrlController.text.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=500&auto=format&fit=crop&q=60'
          : _posterUrlController.text.trim(),
    );

    final success = await Provider.of<MovieProvider>(context, listen: false).addMovie(movie);

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
      } else {
        final error = Provider.of<MovieProvider>(context, listen: false).errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar película: $error'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0C14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Nueva Película',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- BUSCAR EN OMDB ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Título de la Película'),
                        TextFormField(
                          controller: _titleController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _buildInputDecoration('Ej. Inception'),
                          validator: (val) =>
                              val == null || val.trim().isEmpty ? 'El título es requerido' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isSearching ? null : _searchAndFillMovie,
                      child: _isSearching
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                            )
                          : const Icon(Icons.search, color: Colors.black),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- DIRECTOR ---
              _buildLabel('Director'),
              TextFormField(
                controller: _directorController,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDecoration('Ej. Christopher Nolan'),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'El director es requerido' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  // --- AÑO ---
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Año de estreno'),
                        TextFormField(
                          controller: _yearController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: _buildInputDecoration('2010'),
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Requerido';
                            final parsed = int.tryParse(val);
                            if (parsed == null || parsed < 1880 || parsed > DateTime.now().year + 5) {
                              return 'Año inválido';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // --- ESTADO ---
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('¿Ya la viste?'),
                        Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFF161522),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Text(
                                _watched ? 'Sí, vista' : 'Pendiente',
                                style: TextStyle(
                                  color: _watched ? Colors.amber : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Switch(
                                value: _watched,
                                activeColor: Colors.amber,
                                onChanged: (val) {
                                  setState(() {
                                    _watched = val;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- CALIFICACION ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLabel('Calificación Personal'),
                  Text(
                    '⭐ ${_rating.toStringAsFixed(1)} / 5.0',
                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              Slider(
                value: _rating,
                min: 0.0,
                max: 5.0,
                divisions: 10,
                activeColor: Colors.amber,
                inactiveColor: Colors.white10,
                onChanged: (val) {
                  setState(() {
                    _rating = val;
                  });
                },
              ),
              const SizedBox(height: 16),

              // --- RESEÑA ---
              _buildLabel('Tu Reseña'),
              TextFormField(
                controller: _reviewController,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: _buildInputDecoration('¿Qué te pareció esta película?'),
              ),
              const SizedBox(height: 16),

              // --- POSTER URL ---
              _buildLabel('URL del póster de la película'),
              TextFormField(
                controller: _posterUrlController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _buildInputDecoration('URL de imagen'),
              ),
              const SizedBox(height: 32),

              // --- BOTON GUARDAR ---
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _submitForm,
                  child: const Text(
                    'Guardar en Watchlist',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFF161522),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.amber, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
