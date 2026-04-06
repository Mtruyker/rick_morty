import 'dart:convert';

import 'package:hive/hive.dart';

import '../../models/cached_characters_page.dart';
import '../../models/character_model.dart';

class CharactersLocalDataSource {
  const CharactersLocalDataSource({
    required Box<dynamic> cacheBox,
    required Box<dynamic> favoritesBox,
  }) : _cacheBox = cacheBox,
       _favoritesBox = favoritesBox;

  final Box<dynamic> _cacheBox;
  final Box<dynamic> _favoritesBox;

  Future<void> cachePage({
    required int page,
    required List<CharacterModel> characters,
    required bool hasMore,
  }) async {
    final payload = jsonEncode(<String, dynamic>{
      'page': page,
      'hasMore': hasMore,
      'characters': characters.map((character) => character.toJson()).toList(),
    });

    await _cacheBox.put(_pageKey(page), payload);

    for (final character in characters) {
      await _cacheBox.put(
        _characterKey(character.id),
        jsonEncode(character.toJson()),
      );
    }
  }

  CachedCharactersPage? getCachedPage({required int page}) {
    final raw = _cacheBox.get(_pageKey(page));
    if (raw is! String) {
      return null;
    }

    final json = jsonDecode(raw) as Map<String, dynamic>;
    final characters =
        (json['characters'] as List<dynamic>? ?? const <dynamic>[])
            .map(
              (dynamic item) => CharacterModel.fromCache(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();

    return CachedCharactersPage(
      characters: characters,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }

  List<CharacterModel> getCharactersByIds(Iterable<int> ids) {
    final characters = <CharacterModel>[];

    for (final id in ids) {
      final raw = _cacheBox.get(_characterKey(id));
      if (raw is! String) {
        continue;
      }

      final json = jsonDecode(raw) as Map<String, dynamic>;
      characters.add(CharacterModel.fromCache(json));
    }

    return characters;
  }

  Set<int> getFavoriteIds() {
    final favorites = <int>{};

    for (final key in _favoritesBox.keys) {
      final id = int.tryParse(key.toString());
      if (id == null) {
        continue;
      }

      final isFavorite = _favoritesBox.get(key) == true;
      if (isFavorite) {
        favorites.add(id);
      }
    }

    return favorites;
  }

  Future<void> setFavorite({
    required int characterId,
    required bool isFavorite,
  }) async {
    if (isFavorite) {
      await _favoritesBox.put(characterId.toString(), true);
      return;
    }

    await _favoritesBox.delete(characterId.toString());
  }

  String _pageKey(int page) => 'page_$page';

  String _characterKey(int id) => 'character_$id';
}
