import 'package:hive/hive.dart';
import '../../models/character_model.dart';

abstract class CharacterLocalDataSource {
  Future<List<CharacterModel>> getCachedCharacters();
  Future<void> cacheCharacters(List<CharacterModel> characters);
  CharacterModel? getOverrideSync(int id);     // sync — for use inside fromJson
  Future<CharacterModel?> getOverride(int id); // async — for other uses
  Future<void> saveOverride(CharacterModel character);
  Future<void> resetOverride(int id);
  bool isFavorite(int id);
  Future<void> toggleFavorite(int id);
}

class CharacterLocalDataSourceImpl implements CharacterLocalDataSource {
  final Box<CharacterModel> _cacheBox;
  final Box<CharacterModel> _overrideBox;
  final Box<bool> _favoriteBox;

  CharacterLocalDataSourceImpl(
    this._cacheBox,
    this._overrideBox,
    this._favoriteBox,
  );

  @override
  Future<List<CharacterModel>> getCachedCharacters() async {
    return _cacheBox.values.toList();
  }

  @override
  Future<void> cacheCharacters(List<CharacterModel> characters) async {
    final Map<int, CharacterModel> charMap = {
      for (var char in characters) char.id: char
    };
    await _cacheBox.putAll(charMap); // additive — preserves other pages
  }

  @override
  CharacterModel? getOverrideSync(int id) => _overrideBox.get(id);

  @override
  Future<CharacterModel?> getOverride(int id) async => _overrideBox.get(id);

  @override
  Future<void> saveOverride(CharacterModel character) async {
    await _overrideBox.put(character.id, character);
  }

  @override
  Future<void> resetOverride(int id) async {
    await _overrideBox.delete(id);
  }

  @override
  bool isFavorite(int id) {
    return _favoriteBox.get(id, defaultValue: false) ?? false;
  }

  @override
  Future<void> toggleFavorite(int id) async {
    final current = isFavorite(id);
    await _favoriteBox.put(id, !current);
  }
}
