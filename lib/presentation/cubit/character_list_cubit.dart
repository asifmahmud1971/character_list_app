import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/character.dart';
import '../../domain/usecases/get_characters.dart';
import '../../domain/usecases/toggle_favorite.dart';

part 'character_list_state.dart';

@injectable
class CharacterListCubit extends Cubit<CharacterListState> {
  CharacterListCubit(this._getCharacters, this._toggleFavorite)
      : super(const CharacterListState());

  final GetCharacters _getCharacters;
  final ToggleFavorite _toggleFavorite;

  Future<void> fetchCharacters() async {
    if (state.status == CharacterListStatus.loading) return;
    if (state.hasReachedMax) return;

    final page = state.currentPage + 1;
    emit(state.copyWith(status: CharacterListStatus.loading));

    final result = await _getCharacters(page: page);

    result.fold(
      (failure) => emit(state.copyWith(
        status: CharacterListStatus.error,
        error: failure.message,
      )),
      (newCharacters) => emit(state.copyWith(
        status: CharacterListStatus.loaded,
        characters: [...state.characters, ...newCharacters],
        hasReachedMax: newCharacters.isEmpty,
        currentPage: page,
        error: null,
      )),
    );
  }

  Future<void> refreshCharacters() async {
    emit(const CharacterListState());
    await fetchCharacters();
  }

  Future<void> toggleFavorite(int id) async {
    // Optimistic update
    final updated = state.characters.map((c) {
      return c.id == id ? c.copyWith(isFavorite: !c.isFavorite) : c;
    }).toList();
    emit(state.copyWith(characters: updated));
    await _toggleFavorite(id);
  }

  void syncUpdatedCharacter(Character updatedCharacter) {
    if (state.status != CharacterListStatus.loaded) return;
    final updatedList = state.characters.map((c) {
      return c.id == updatedCharacter.id ? updatedCharacter : c;
    }).toList();
    emit(state.copyWith(characters: updatedList));
  }
}
