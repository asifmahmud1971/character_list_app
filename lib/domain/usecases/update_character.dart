import 'package:injectable/injectable.dart';
import '../../core/typedef/typedef.dart';
import '../entities/character.dart';
import '../../data/repositories/character_repository.dart';

@injectable
class UpdateCharacter {
  final CharacterRepository _repository;

  UpdateCharacter(this._repository);

  Result<void> call(Character character) => _repository.saveOverride(character);
}
