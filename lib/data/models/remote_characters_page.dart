import 'character_model.dart';

class RemoteCharactersPage {
  const RemoteCharactersPage({required this.characters, required this.hasMore});

  final List<CharacterModel> characters;
  final bool hasMore;
}
