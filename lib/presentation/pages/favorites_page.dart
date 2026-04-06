import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/characters_controller.dart';
import '../widgets/character_card.dart';
import '../widgets/empty_state.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CharactersController>(
      builder: (context, controller, child) {
        final favorites = controller.filteredFavorites;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: controller.updateFavoritesQuery,
                decoration: InputDecoration(
                  hintText: 'Search favorites',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            controller.updateFavoritesQuery('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
            Expanded(
              child: favorites.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        EmptyState(
                          icon: Icons.star_border_rounded,
                          title: controller.favoriteCharacters.isEmpty
                              ? 'No favorite characters yet'
                              : 'No matching favorites',
                          subtitle: controller.favoriteCharacters.isEmpty
                              ? 'Tap the star on a character card to keep it here.'
                              : 'Try a different search query.',
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final character = favorites[index];
                        return CharacterCard(
                          character: character,
                          isFavorite: controller.isFavorite(character.id),
                          onFavoritePressed: () {
                            controller.toggleFavorite(character);
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
