import 'package:injectable/injectable.dart';
import '../../../core/typedef/typedef.dart';
import '../entities/character.dart';
import '../../data/repositories/character_repository.dart';

@injectable
class GetCharacters {
  final CharacterRepository _repository;

  GetCharacters(this._repository);

  ResultFuture<List<Character>> call({int page = 1}) async {
    return _repository.getCharacters(page: page);
  }
}
