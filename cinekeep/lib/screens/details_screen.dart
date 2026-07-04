import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../providers/movie_provider.dart';

class DetailsScreen extends StatefulWidget {
  final Movie movie;

  const DetailsScreen({Key? key, required this.movie}) : super(key: key);

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late bool _watched;
  late double _rating;
  late TextEditingController _reviewController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _watched = widget.movie.watched;
    _rating = widget.movie.rating;
    _reviewController = TextEditingController(text: widget.movie.review);
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _updateMovie() async {
    final updatedMovie = widget.movie.copyWith(
      watched: _watched,
      rating: _rating,
      review: _reviewController.text.trim(),
    );

    final success = await Provider.of<MovieProvider>(context, listen: false)
        .updateMovie(updatedMovie);

    if (mounted) {
      if (success) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Película actualizada con éxito'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final error = Provider.of<MovieProvider>(context, listen: false).errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar: $error'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _deleteMovie() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161522),
        title: const Text('¿Eliminar de tu Watchlist?', style: TextStyle(color: Colors.white)),
        content: const Text(
          '¿Estás seguro de que quieres eliminar esta película?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await Provider.of<MovieProvider>(context, listen: false)
          .deleteMovie(widget.movie.id);
      if (success && mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0C14),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Banner de imagen de la película
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFF0D0C14),
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.black45,
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context, true),
            ),
            actions: [
              CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: Icon(
                    _isEditing ? Icons.close : Icons.edit,
                    color: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      if (_isEditing) {
                        // Revertir cambios
                        _watched = widget.movie.watched;
                        _rating = widget.movie.rating;
                        _reviewController.text = widget.movie.review;
                      }
                      _isEditing = !_isEditing;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: _deleteMovie,
                ),
              ),
              const SizedBox(width: 16),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                widget.movie.posterUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.white10,
                    child: const Icon(Icons.movie, color: Colors.white38, size: 80),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título e info básica
                  Text(
                    widget.movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dirigida por ${widget.movie.director} • Año ${widget.movie.year}',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 15,
                    ),
                  ),
                  const Divider(color: Colors.white10, height: 40),

                  // Configuración de visualización / edición
                  if (!_isEditing) ...[
                    // --- VISTA DETALLES LECTURA ---
                    Row(
                      children: [
                        _buildStatusBadge(),
                        const Spacer(),
                        const Icon(Icons.star, color: Colors.amber, size: 24),
                        const SizedBox(width: 6),
                        Text(
                          _rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          ' / 5.0',
                          style: TextStyle(color: Colors.white30, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Mi Reseña',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161522),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _reviewController.text.isEmpty
                            ? 'Aún no has escrito ninguna reseña para esta película. ¡Toca el botón editar arriba!'
                            : _reviewController.text,
                        style: TextStyle(
                          color: _reviewController.text.isEmpty
                              ? Colors.white24
                              : Colors.white70,
                          fontSize: 15,
                          height: 1.4,
                          fontStyle: _reviewController.text.isEmpty
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                      ),
                    ),
                  ] else ...[
                    // --- VISTA EDICIÓN ---
                    _buildLabel('Estado de reproducción'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161522),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _watched ? 'Vista' : 'Pendiente por ver',
                            style: TextStyle(
                              color: _watched ? Colors.amber : Colors.white54,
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
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildLabel('Calificación'),
                        Text(
                          '⭐ ${_rating.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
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
                    const SizedBox(height: 20),

                    _buildLabel('Editar Reseña'),
                    TextField(
                      controller: _reviewController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Escribe tu reseña...',
                        hintStyle: const TextStyle(color: Colors.white24),
                        filled: true,
                        fillColor: const Color(0xFF161522),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _updateMovie,
                        child: const Text(
                          'Guardar Cambios',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _watched ? Colors.amber.withOpacity(0.15) : Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _watched ? Colors.amber.withOpacity(0.4) : Colors.white24,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _watched ? Icons.check_circle : Icons.watch_later_outlined,
            color: _watched ? Colors.amber : Colors.white70,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            _watched ? 'Vista' : 'Pendiente',
            style: TextStyle(
              color: _watched ? Colors.amber : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
