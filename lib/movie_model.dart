class Movie {
  int id;
  String title;
  String overview;
  String posterPath;
  String backdropPath;
  double rating;
  String releaseDate;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.rating,
    required this.releaseDate,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      rating: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
    );
  }

  String get posterUrl {
    return posterPath.isNotEmpty
        ? 'https://image.tmdb.org/t/p/w500$posterPath'
        : '';
  }

  String get backdropUrl {
    return backdropPath.isNotEmpty
        ? 'https://image.tmdb.org/t/p/w780$backdropPath'
        : posterUrl;
  }

  String get releaseYear {
    return releaseDate.isNotEmpty && releaseDate.length >= 4
        ? releaseDate.substring(0, 4)
        : 'Unknown';
  }
}