import 'package:injectable/injectable.dart';
import '../../../core/typedef/typedef.dart';
import '../entities/character.dart';
import '../../data/repositories/character_repository.dart';

@injectable
class GetCharacter {
  final CharacterRepository _repository;

  GetCharacter(this._repository);

  ResultFuture<Character> call(int id) async {
    return _repository.getCharacter(id);
  }
}
