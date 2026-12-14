import 'package:flutter/material.dart';
import 'app_provider.dart';
import 'movie_widgets.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late AppProvider provider;

  @override
  void initState() {
    super.initState();
    provider = AppProvider();
  }

  @override
  void dispose() {
    provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Favorites'),
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.favorites.isEmpty
                  ? const Center(
                      child: Text('No favorite movies yet'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.55,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: provider.favorites.length,
                      itemBuilder: (context, index) {
                        return MovieCard(
                          movie: provider.favorites[index],
                        );
                      },
                    ),
          bottomNavigationBar: const AppBottomNavigation(
            selectedIndex: 2,
          ),
        );
      },
    );
  }
}