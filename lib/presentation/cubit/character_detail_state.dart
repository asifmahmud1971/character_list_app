part of 'character_detail_cubit.dart';

enum CharacterDetailStatus { initial, loading, loaded, error }

class CharacterDetailState extends Equatable {
  final CharacterDetailStatus status;
  final Character? character;
  final String? error;

  const CharacterDetailState({
    this.status = CharacterDetailStatus.initial,
    this.character,
    this.error,
  });

  CharacterDetailState copyWith({
    CharacterDetailStatus? status,
    Character? character,
    String? error,
  }) {
    return CharacterDetailState(
      status: status ?? this.status,
      character: character ?? this.character,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, character, error];
}
