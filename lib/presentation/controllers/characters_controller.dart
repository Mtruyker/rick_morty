import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/rm_character.dart';
import '../../domain/repositories/characters_repository.dart';

class CharactersController extends ChangeNotifier {
  CharactersController({required CharactersRepository repository})
    : _repository = repository;

  final CharactersRepository _repository;

  final List<RmCharacter> _characters = <RmCharacter>[];
  List<RmCharacter> _favoriteCharacters = <RmCharacter>[];
  Set<int> _favoriteIds = <int>{};

  bool _isInitializing = false;
  bool _isInitialLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _usedCachedData = false;
  bool _initialized = false;
  int _currentPage = 0;

  String _charactersQuery = '';
  String _favoritesQuery = '';
  String? _initialError;
  String? _paginationError;

  List<RmCharacter> get characters =>
      List<RmCharacter>.unmodifiable(_characters);

  List<RmCharacter> get favoriteCharacters =>
      List<RmCharacter>.unmodifiable(_favoriteCharacters);

  bool get isInitializing => _isInitializing;

  bool get isInitialLoading => _isInitialLoading;

  bool get isLoadingMore => _isLoadingMore;

  bool get hasMore => _hasMore;

  bool get usedCachedData => _usedCachedData;

  String? get initialError => _initialError;

  String? get paginationError => _paginationError;

  String get charactersQuery => _charactersQuery;

  String get favoritesQuery => _favoritesQuery;

  int get favoritesCount => _favoriteIds.length;

  List<RmCharacter> get filteredCharacters =>
      _applyQuery(_characters, _charactersQuery);

  List<RmCharacter> get filteredFavorites =>
      _applyQuery(_favoriteCharacters, _favoritesQuery);

  bool isFavorite(int characterId) => _favoriteIds.contains(characterId);

  Future<void> initialize() async {
    if (_initialized || _isInitializing) {
      return;
    }

    _isInitializing = true;
    notifyListeners();

    try {
      await _reloadFavorites();
      await refreshCharacters();
      _initialized = true;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> refreshCharacters() async {
    _characters.clear();
    _currentPage = 0;
    _hasMore = true;
    _usedCachedData = false;
    _initialError = null;
    _paginationError = null;
    notifyListeners();

    await loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (_isLoadingMore || !_hasMore) {
      return;
    }

    final isFirstPage = _currentPage == 0;

    if (isFirstPage) {
      _isInitialLoading = true;
      _initialError = null;
    } else {
      _isLoadingMore = true;
      _paginationError = null;
    }
    notifyListeners();

    try {
      final page = await _repository.fetchCharactersPage(
        page: _currentPage + 1,
      );
      _usedCachedData = _usedCachedData || page.fromCache;
      _hasMore = page.hasMore;

      final existingIds = _characters.map((character) => character.id).toSet();
      for (final character in page.characters) {
        if (!existingIds.add(character.id)) {
          continue;
        }
        _characters.add(character);
      }

      _currentPage += 1;
      await _reloadFavorites();
    } on AppException catch (error) {
      if (isFirstPage && _characters.isEmpty) {
        _initialError = error.message;
      } else {
        _paginationError = error.message;
      }
    } catch (_) {
      if (isFirstPage && _characters.isEmpty) {
        _initialError = 'Failed to load characters.';
      } else {
        _paginationError = 'Failed to load more characters.';
      }
    } finally {
      _isInitialLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(RmCharacter character) async {
    final nextValue = !_favoriteIds.contains(character.id);
    await _repository.setFavorite(
      characterId: character.id,
      isFavorite: nextValue,
    );
    await _reloadFavorites();
    notifyListeners();
  }

  void updateCharactersQuery(String query) {
    _charactersQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void updateFavoritesQuery(String query) {
    _favoritesQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  Future<void> _reloadFavorites() async {
    _favoriteIds = await _repository.getFavoriteIds();
    _favoriteCharacters = await _repository.getFavoriteCharacters();
  }

  List<RmCharacter> _applyQuery(List<RmCharacter> source, String query) {
    if (query.isEmpty) {
      return List<RmCharacter>.unmodifiable(source);
    }

    return source
        .where((character) {
          final name = character.name.toLowerCase();
          final status = character.status.toLowerCase();
          final species = character.species.toLowerCase();
          final location = character.location.toLowerCase();

          return name.contains(query) ||
              status.contains(query) ||
              species.contains(query) ||
              location.contains(query);
        })
        .toList(growable: false);
  }
}
