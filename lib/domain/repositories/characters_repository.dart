import '../entities/rm_character.dart';
import '../models/characters_page.dart';

abstract class CharactersRepository {
  Future<CharactersPage> fetchCharactersPage({required int page});

  Future<Set<int>> getFavoriteIds();

  Future<List<RmCharacter>> getFavoriteCharacters();

  Future<void> setFavorite({
    required int characterId,
    required bool isFavorite,
  });
}
