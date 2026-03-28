import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/character.dart';
import '../../domain/usecases/get_character.dart';
import '../../domain/usecases/reset_character_override.dart';
import '../../domain/usecases/toggle_favorite.dart';
import '../../domain/usecases/update_character.dart';

part 'character_detail_state.dart';

@injectable
class CharacterDetailCubit extends Cubit<CharacterDetailState> {
  CharacterDetailCubit(
    this._getCharacter,
    this._toggleFavorite,
    this._updateCharacter,
    this._resetCharacterOverride,
  ) : super(const CharacterDetailState());

  final GetCharacter _getCharacter;
  final ToggleFavorite _toggleFavorite;
  final UpdateCharacter _updateCharacter;
  final ResetCharacterOverride _resetCharacterOverride;

  Future<void> fetchCharacter(int id) async {
    emit(state.copyWith(status: CharacterDetailStatus.loading, error: null));

    final result = await _getCharacter(id);

    result.fold(
      (failure) => emit(state.copyWith(
        status: CharacterDetailStatus.error,
        error: failure.message,
      )),
      (character) => emit(state.copyWith(
        status: CharacterDetailStatus.loaded,
        character: character,
      )),
    );
  }

  Future<void> toggleFavorite() async {
    final character = state.character;
    if (character == null) return;

    final updated = character.copyWith(isFavorite: !character.isFavorite);
    emit(state.copyWith(character: updated));
    await _toggleFavorite(character.id);
  }

  Future<void> updateCharacter(Character character) async {
    emit(state.copyWith(character: character));
    await _updateCharacter(character);
  }

  Future<void> resetOverride(int id) async {
    await _resetCharacterOverride(id);
    await fetchCharacter(id);
  }
}
