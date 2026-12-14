import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_provider.dart';
import 'movie_widgets.dart';
import 'movie_model.dart';
import 'app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AppProvider provider;
  late AnimationController controller;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    provider = AppProvider();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    fadeAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutCubic,
      ),
    );

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    provider.dispose();
    super.dispose();
  }

  Widget movieSection(String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 25,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB52E),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 265,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 15),
                child: MovieCard(movie: movies[index]),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget heroSection(Movie movie) {
    return Container(
      height: 490,
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              movie.backdropUrl.isNotEmpty
                  ? movie.backdropUrl
                  : movie.posterUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFF171923),
                );
              },
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x33000000),
                    Color(0xF508090D),
                  ],
                  stops: [0.1, 0.45, 1],
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xCC111318),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0x55FFFFFF),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: Color(0xFFFFB52E),
                      size: 17,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'FEATURED MOVIE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 22,
              right: 22,
              bottom: 25,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR NEXT FAVORITE',
                    style: TextStyle(
                      color: Color(0xFFFFB52E),
                      fontSize: 11,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFB52E),
                        size: 19,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Text(
                        movie.releaseDate.isEmpty
                            ? 'Movie'
                            : movie.releaseDate.split('-').first,
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.push('/details', extra: movie);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB52E),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text(
                            'Explore Movie',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void toggleTheme() {
    setState(() {
      AppSettingsTheme.themeMode =
          AppSettingsTheme.themeMode == ThemeMode.dark
              ? ThemeMode.light
              : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: provider,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFFFB52E),
                  ),
                )
              : provider.errorMessage.isNotEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            color: Colors.white54,
                            size: 45,
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'Something went wrong',
                            style: TextStyle(color: Colors.white),
                          ),
                          ElevatedButton(
                            onPressed: provider.loadMovies,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    )
                  : FadeTransition(
                      opacity: fadeAnimation,
                      child: SlideTransition(
                        position: slideAnimation,
                        child: CustomScrollView(
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            SliverAppBar(
                              backgroundColor:
                                  Theme.of(context).scaffoldBackgroundColor,
                              floating: true,
                              title: Row(
                                children: [
                                  const Icon(
                                    Icons.movie_filter,
                                    color: Color(0xFFFFB52E),
                                    size: 28,
                                  ),
                                  const SizedBox(width: 9),
                                  Text(
                                    'CineScope',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 23,
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                IconButton(
                                  onPressed: () {
                                    context.push('/profile');
                                  },
                                  icon: Container(
                                    width: 35,
                                    height: 35,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFFFB52E)
                                          .withValues(alpha: 0.15),
                                      border: Border.all(
                                        color: const Color(0xFFFFB52E),
                                        width: 1.3,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      color: Color(0xFFFFB52E),
                                      size: 21,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'No new notifications',
                                        ),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.notifications_none_rounded,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                    size: 25,
                                  ),
                                ),
                                IconButton(
                                  onPressed: toggleTheme,
                                  icon: Icon(
                                    isDark
                                        ? Icons.light_mode_rounded
                                        : Icons.dark_mode_rounded,
                                    color: const Color(0xFFFFB52E),
                                    size: 23,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (provider.popularMovies.isNotEmpty)
                                    heroSection(
                                      provider.popularMovies.first,
                                    ),
                                  movieSection(
                                    'Trending Now',
                                    provider.trendingMovies,
                                  ),
                                  movieSection(
                                    'Popular Movies',
                                    provider.popularMovies,
                                  ),
                                  movieSection(
                                    'Top Rated',
                                    provider.topRatedMovies,
                                  ),
                                  const SizedBox(height: 25),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
          bottomNavigationBar: const AppBottomNavigation(
            selectedIndex: 0,
          ),
        );
      },
    );
  }
}