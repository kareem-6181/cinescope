import 'package:flutter/material.dart';
import 'movie_model.dart';
import 'movie_service.dart';
import 'app_theme.dart';
import 'app_provider.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  final MovieService service = MovieService();

  late AppProvider provider;
  late Future<MovieDetails> detailsFuture;

  String selectedVibe = '';

  @override
  void initState() {
    super.initState();
    provider = AppProvider();
    detailsFuture = service.getFullMovieDetails(widget.movie.id);
  }

  @override
  void dispose() {
    provider.dispose();
    super.dispose();
  }

  String formatRuntime(int runtime) {
    if (runtime <= 0) return 'Runtime unavailable';

    final hours = runtime ~/ 60;
    final minutes = runtime % 60;

    return '${hours}h ${minutes}m';
  }

  String formatDate(String date) {
    if (date.isEmpty) return 'Release date unavailable';

    final parts = date.split('-');

    if (parts.length != 3) return date;

    return '${parts[1]}/${parts[2]}/${parts[0]}';
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRating(double rating) {
    final score = (rating * 10).round();

    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF081C22),
        border: Border.all(
          color: const Color(0xFF21D07A),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF21D07A).withValues(alpha: 0.15),
            blurRadius: 15,
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$score%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget buildVibeButton(String emoji, String label) {
    final selected = selectedVibe == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedVibe = selected ? '' : label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryColor.withValues(alpha: 0.18)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppTheme.primaryColor
                : Colors.grey.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 25),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildGenreChips(List<String> genres) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: genres.map((genre) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.grey.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            genre,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildPersonCard(MoviePerson person) {
    return SizedBox(
      width: 115,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: person.imageUrl.isNotEmpty
                ? Image.network(
                    person.imageUrl,
                    width: 115,
                    height: 145,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return personPlaceholder();
                    },
                  )
                : personPlaceholder(),
          ),
          const SizedBox(height: 9),
          Text(
            person.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            person.role,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget personPlaceholder() {
    return Container(
      width: 115,
      height: 145,
      color: Theme.of(context).cardColor,
      child: Icon(
        Icons.person,
        size: 45,
        color: Colors.grey.shade500,
      ),
    );
  }

  Widget buildPeopleSection(
    String title,
    List<MoviePerson> people,
  ) {
    if (people.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(title),
        SizedBox(
          height: 215,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: people.length,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 14);
            },
            itemBuilder: (context, index) {
              return buildPersonCard(people[index]);
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  void showTrailer(String key) {
    final url = 'https://www.youtube.com/watch?v=$key';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF171923),
          title: const Text(
            'Play Trailer',
            style: TextStyle(color: Colors.white),
          ),
          content: SelectableText(
            url,
            style: const TextStyle(
              color: Color(0xFFFFB52E),
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Close',
                style: TextStyle(color: Color(0xFFFFB52E)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildMovieHeader(MovieDetails details) {
    final movie = details.movie;

    return Stack(
      children: [
        SizedBox(
          height: 460,
          width: double.infinity,
          child: Image.network(
            movie.backdropUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppTheme.darkSurface,
              );
            },
          ),
        ),
        Container(
          height: 460,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x22000000),
                Color(0x88000000),
                Color(0xFF090B10),
              ],
              stops: [0.1, 0.55, 1],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  movie.posterUrl,
                  width: 125,
                  height: 185,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 125,
                      height: 185,
                      color: AppTheme.darkSurface,
                      child: const Icon(
                        Icons.movie,
                        color: Colors.white54,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 17),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        movie.releaseYear,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (details.genres.isNotEmpty)
                        Text(
                          details.genres.join(' • '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFFFB52E),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildMovieActions(MovieDetails details) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, child) {
        final isFavorite =
            provider.favoriteIds.contains(widget.movie.id);
        final isWatchlist =
            provider.watchlistIds.contains(widget.movie.id);

        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  provider.toggleFavorite(widget.movie.id);
                },
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite
                      ? Colors.redAccent
                      : AppTheme.primaryColor,
                ),
                label: Text(
                  isFavorite ? 'Favorited' : 'Favorite',
                  style: const TextStyle(fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      Theme.of(context).colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  provider.toggleWatchlist(widget.movie.id);
                },
                icon: Icon(
                  isWatchlist
                      ? Icons.bookmark
                      : Icons.bookmark_add_outlined,
                  color: AppTheme.primaryColor,
                ),
                label: Text(
                  isWatchlist ? 'In Watchlist' : 'Watchlist',
                  style: const TextStyle(fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      Theme.of(context).colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildDetailsContent(MovieDetails details) {
    final movie = details.movie;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              buildRating(movie.rating),
              const SizedBox(width: 13),
              const Expanded(
                child: Text(
                  'User Score',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (details.trailerKey != null)
                ElevatedButton.icon(
                  onPressed: () {
                    showTrailer(details.trailerKey!);
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Play Trailer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 25),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (details.certification.isNotEmpty)
                _infoChip(details.certification),
              _infoChip(formatDate(movie.releaseDate)),
              if (details.runtime > 0)
                _infoChip(formatRuntime(details.runtime)),
            ],
          ),
          const SizedBox(height: 30),
          sectionTitle("What's your Vibe?"),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildVibeButton('🔥', 'Excited'),
              buildVibeButton('❤️', 'Love'),
              buildVibeButton('😢', 'Emotional'),
              buildVibeButton('🤯', 'Mind Blown'),
            ],
          ),
          const SizedBox(height: 30),
          buildMovieActions(details),
          const SizedBox(height: 35),
          if (details.tagline.isNotEmpty) ...[
            Text(
              details.tagline,
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 28),
          ],
          sectionTitle('Overview'),
          Text(
            movie.overview.isEmpty
                ? 'No description available.'
                : movie.overview,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontSize: 15,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 35),
          buildPeopleSection('Cast', details.cast),
          buildPeopleSection('Crew', details.crew),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Movie data provided by TMDB',
              style: TextStyle(
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withValues(alpha: 0.6),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<MovieDetails>(
        future: detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 50,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Could not load movie details',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          detailsFuture =
                              service.getFullMovieDetails(widget.movie.id);
                        });
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final details = snapshot.data!;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 60,
                pinned: true,
                backgroundColor:
                    Theme.of(context).scaffoldBackgroundColor,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                title: Text(
                  details.movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: buildMovieHeader(details),
              ),
              SliverToBoxAdapter(
                child: buildDetailsContent(details),
              ),
            ],
          );
        },
      ),
    );
  }
}