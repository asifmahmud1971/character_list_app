import '../../core/typedef/typedef.dart';
import '../../domain/entities/character.dart';

abstract class CharacterRepository {
  Result<List<Character>> getCharacters({int page = 1});
  Result<Character> getCharacter(int id);
  Result<void> toggleFavorite(int id);
  Result<void> saveOverride(Character character);
  Result<void> resetOverride(int id);
}
