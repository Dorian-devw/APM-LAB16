class Movie {
  final String id;
  final String title;
  final String director;
  final int year;
  final double rating;
  final String review;
  final bool watched;
  final String posterUrl;

  Movie({
    required this.id,
    required this.title,
    required this.director,
    required this.year,
    required this.rating,
    required this.review,
    required this.watched,
    required this.posterUrl,
  });

  // Convierte a Map para peticiones HTTP (JSON Body)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'director': director,
      'year': year,
      'rating': rating,
      'review': review,
      'watched': watched,
      'posterUrl': posterUrl,
    };
  }

  // Crea una instancia de Movie a partir de un JSON de la API
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      director: json['director'] ?? '',
      year: json['year'] is int ? json['year'] : int.tryParse(json['year']?.toString() ?? '') ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      review: json['review'] ?? '',
      watched: json['watched'] == true,
      posterUrl: json['posterUrl'] ?? '',
    );
  }

  Movie copyWith({
    String? id,
    String? title,
    String? director,
    int? year,
    double? rating,
    String? review,
    bool? watched,
    String? posterUrl,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      director: director ?? this.director,
      year: year ?? this.year,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      watched: watched ?? this.watched,
      posterUrl: posterUrl ?? this.posterUrl,
    );
  }
}
