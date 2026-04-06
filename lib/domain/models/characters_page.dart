import '../entities/rm_character.dart';

class CharactersPage {
  const CharactersPage({
    required this.characters,
    required this.hasMore,
    required this.fromCache,
  });

  final List<RmCharacter> characters;
  final bool hasMore;
  final bool fromCache;
}
