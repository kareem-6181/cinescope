import 'package:dio/dio.dart';
import 'movie_model.dart';

class MovieService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      headers: {
        'Authorization': 'Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIxNjMxZGFlNzc1MjBjODY0NzllMTRmMjdmYTI5M2VmMCIsIm5iZiI6MTc5NzA5NDA3MS44MjgsInN1YiI6IjZiMWQ3YWI3ZmFjYzUwZDk2MjI5OGI1YiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.JO61uprZyi4a2l6b56MQNN3evZ6hnkL0Au04Og2UipM',
        'accept': 'application/json',
      },
    ),
  );

  Future<List<Movie>> getMovies(String category) async {
    try {
      Response response = await dio.get('/movie/$category');

      List data = response.data['results'];

      return data.map((movie) => Movie.fromJson(movie)).toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Something went wrong');
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    try {
      Response response = await dio.get(
        '/search/movie',
        queryParameters: {
          'query': query,
        },
      );

      List data = response.data['results'];

      return data.map((movie) => Movie.fromJson(movie)).toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Search failed');
    }
  }

  Future<Movie> getMovieDetails(int id) async {
    try {
      Response response = await dio.get('/movie/$id');

      return Movie.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Could not load movie');
    }
  }

  Future<MovieDetails> getFullMovieDetails(int id) async {
    try {
      Response response = await dio.get(
        '/movie/$id',
        queryParameters: {
          'append_to_response':
              'credits,videos,release_dates',
        },
      );

      return MovieDetails.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Could not load movie details');
    }
  }
}

class MovieDetails {
  final Movie movie;
  final String tagline;
  final int runtime;
  final String certification;
  final List<String> genres;
  final List<MoviePerson> cast;
  final List<MoviePerson> crew;
  final String? trailerKey;

  MovieDetails({
    required this.movie,
    required this.tagline,
    required this.runtime,
    required this.certification,
    required this.genres,
    required this.cast,
    required this.crew,
    this.trailerKey,
  });

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    final credits = json['credits'] ?? {};
    final videos = json['videos']?['results'] ?? [];
    final releaseDates = json['release_dates']?['results'] ?? [];

    String certification = '';

    for (final country in releaseDates) {
      if (country['iso_3166_1'] == 'US') {
        final dates = country['release_dates'] ?? [];

        for (final date in dates) {
          if ((date['certification'] ?? '').toString().isNotEmpty) {
            certification = date['certification'];
            break;
          }
        }
      }

      if (certification.isNotEmpty) break;
    }

    String? trailerKey;

    for (final video in videos) {
      if (video['site'] == 'YouTube' &&
          video['type'] == 'Trailer') {
        trailerKey = video['key'];
        break;
      }
    }

    final castData = credits['cast'] ?? [];
    final crewData = credits['crew'] ?? [];

    return MovieDetails(
      movie: Movie.fromJson(json),
      tagline: json['tagline'] ?? '',
      runtime: json['runtime'] ?? 0,
      certification: certification,
      genres: (json['genres'] ?? [])
          .map<String>((genre) => genre['name'].toString())
          .toList(),
      cast: castData
          .take(15)
          .map<MoviePerson>((person) => MoviePerson.fromJson(person))
          .toList(),
      crew: crewData
          .where((person) =>
              person['job'] == 'Director' ||
              person['job'] == 'Writer' ||
              person['job'] == 'Screenplay')
          .map<MoviePerson>((person) => MoviePerson.fromJson(person))
          .toList(),
      trailerKey: trailerKey,
    );
  }
}

class MoviePerson {
  final int id;
  final String name;
  final String role;
  final String? profilePath;

  MoviePerson({
    required this.id,
    required this.name,
    required this.role,
    this.profilePath,
  });

  factory MoviePerson.fromJson(Map<String, dynamic> json) {
    return MoviePerson(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      role: json['job'] ?? json['character'] ?? '',
      profilePath: json['profile_path'],
    );
  }

  String get imageUrl {
    if (profilePath == null) return '';

    return 'https://image.tmdb.org/t/p/w185$profilePath';
  }
}