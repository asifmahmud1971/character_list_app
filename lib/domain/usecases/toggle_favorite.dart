import 'package:injectable/injectable.dart';
import '../../core/typedef/typedef.dart';
import '../../data/repositories/character_repository.dart';

@injectable
class ToggleFavorite {
  final CharacterRepository _repository;

  ToggleFavorite(this._repository);

  Result<void> call(int id) => _repository.toggleFavorite(id);
}
