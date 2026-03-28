import 'package:injectable/injectable.dart';
import '../../core/typedef/typedef.dart';
import '../../data/repositories/character_repository.dart';

@injectable
class ResetCharacterOverride {
  final CharacterRepository _repository;

  ResetCharacterOverride(this._repository);

  Result<void> call(int id) => _repository.resetOverride(id);
}
