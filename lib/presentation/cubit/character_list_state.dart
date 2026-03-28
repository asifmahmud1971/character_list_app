part of 'character_list_cubit.dart';

enum CharacterListStatus { initial, loading, loaded, error }

class CharacterListState extends Equatable {
  final CharacterListStatus status;
  final List<Character> characters;
  final bool hasReachedMax;
  final int currentPage;
  final String? error;

  const CharacterListState({
    this.status = CharacterListStatus.initial,
    this.characters = const [],
    this.hasReachedMax = false,
    this.currentPage = 0,
    this.error,
  });

  CharacterListState copyWith({
    CharacterListStatus? status,
    List<Character>? characters,
    bool? hasReachedMax,
    int? currentPage,
    String? error,
  }) {
    return CharacterListState(
      status: status ?? this.status,
      characters: characters ?? this.characters,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, characters, hasReachedMax, currentPage, error];
}
