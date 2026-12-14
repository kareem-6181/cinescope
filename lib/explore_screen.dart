import 'package:flutter/material.dart';
import 'app_provider.dart';
import 'movie_widgets.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late AppProvider provider;
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    provider = AppProvider();
  }

  @override
  void dispose() {
    searchController.dispose();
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
            title: const Text('Explore Movies'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  onChanged: provider.search,
                  decoration: InputDecoration(
                    hintText: 'Search for a movie...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: provider.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : provider.searchResults.isEmpty
                          ? const Center(
                              child: Text('Search for your favorite movies'),
                            )
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.55,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: provider.searchResults.length,
                              itemBuilder: (context, index) {
                                return MovieCard(
                                  movie: provider.searchResults[index],
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const AppBottomNavigation(
            selectedIndex: 1,
          ),
        );
      },
    );
  }
}