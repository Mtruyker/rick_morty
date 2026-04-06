import '../../core/errors/app_exception.dart';
import '../../domain/entities/rm_character.dart';
import '../../domain/models/characters_page.dart';
import '../../domain/repositories/characters_repository.dart';
import '../data_sources/local/characters_local_data_source.dart';
import '../data_sources/remote/characters_remote_data_source.dart';

class CharactersRepositoryImpl implements CharactersRepository {
  const CharactersRepositoryImpl({
    required CharactersRemoteDataSource remoteDataSource,
    required CharactersLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final CharactersRemoteDataSource _remoteDataSource;
  final CharactersLocalDataSource _localDataSource;

  @override
  Future<CharactersPage> fetchCharactersPage({required int page}) async {
    try {
      final remotePage = await _remoteDataSource.fetchCharactersPage(
        page: page,
      );

      await _localDataSource.cachePage(
        page: page,
        characters: remotePage.characters,
        hasMore: remotePage.hasMore,
      );

      return CharactersPage(
        characters: remotePage.characters
            .map((character) => character.toEntity())
            .toList(),
        hasMore: remotePage.hasMore,
        fromCache: false,
      );
    } on AppException {
      final cachedPage = _localDataSource.getCachedPage(page: page);
      if (cachedPage == null) {
        rethrow;
      }

      return CharactersPage(
        characters: cachedPage.characters
            .map((character) => character.toEntity())
            .toList(),
        hasMore: cachedPage.hasMore,
        fromCache: true,
      );
    } catch (_) {
      final cachedPage = _localDataSource.getCachedPage(page: page);
      if (cachedPage == null) {
        throw const AppException('Failed to load characters.');
      }

      return CharactersPage(
        characters: cachedPage.characters
            .map((character) => character.toEntity())
            .toList(),
        hasMore: cachedPage.hasMore,
        fromCache: true,
      );
    }
  }

  @override
  Future<Set<int>> getFavoriteIds() async {
    return _localDataSource.getFavoriteIds();
  }

  @override
  Future<List<RmCharacter>> getFavoriteCharacters() async {
    final favoriteIds = _localDataSource.getFavoriteIds().toList();
    final characters =
        _localDataSource
            .getCharactersByIds(favoriteIds)
            .map((character) => character.toEntity())
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));

    return characters;
  }

  @override
  Future<void> setFavorite({
    required int characterId,
    required bool isFavorite,
  }) {
    return _localDataSource.setFavorite(
      characterId: characterId,
      isFavorite: isFavorite,
    );
  }
}
