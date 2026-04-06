import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/characters_controller.dart';
import '../widgets/character_card.dart';
import '../widgets/empty_state.dart';

class CharactersPage extends StatefulWidget {
  const CharactersPage({super.key});

  @override
  State<CharactersPage> createState() => _CharactersPageState();
}

class _CharactersPageState extends State<CharactersPage> {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_handleScroll);
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 240) {
      return;
    }

    context.read<CharactersController>().loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CharactersController>(
      builder: (context, controller, child) {
        final characters = controller.filteredCharacters;

        if (controller.isInitialLoading && controller.characters.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.initialError != null && controller.characters.isEmpty) {
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Unable to load characters',
            subtitle: controller.initialError!,
            actionLabel: 'Retry',
            onAction: controller.refreshCharacters,
          );
        }

        return Column(
          children: [
            if (controller.usedCachedData)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Showing cached data. Pull to refresh when connection is back.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: controller.updateCharactersQuery,
                decoration: InputDecoration(
                  hintText: 'Search by name, status or species',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            controller.updateCharactersQuery('');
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
              child: RefreshIndicator(
                onRefresh: controller.refreshCharacters,
                child: characters.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 80),
                          EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'Nothing found',
                            subtitle:
                                'Try a different search query or clear the filter.',
                          ),
                        ],
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: characters.length + 1,
                        itemBuilder: (context, index) {
                          if (index == characters.length) {
                            return _CharactersFooter(controller: controller);
                          }

                          final character = characters[index];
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
            ),
          ],
        );
      },
    );
  }
}

class _CharactersFooter extends StatelessWidget {
  const _CharactersFooter({required this.controller});

  final CharactersController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.paginationError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: FilledButton.tonalIcon(
            onPressed: () {
              controller.loadNextPage();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: Text(controller.paginationError!),
          ),
        ),
      );
    }

    if (!controller.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'All available characters are loaded.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    return const SizedBox(height: 16);
  }
}
