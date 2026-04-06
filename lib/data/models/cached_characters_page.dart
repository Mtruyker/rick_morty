import 'character_model.dart';

class CachedCharactersPage {
  const CachedCharactersPage({required this.characters, required this.hasMore});

  final List<CharacterModel> characters;
  final bool hasMore;
}
