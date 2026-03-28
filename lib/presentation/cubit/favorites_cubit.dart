import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/character.dart';
import '../../data/datasources/local/character_local_datasource.dart';

@injectable
class FavoritesCubit extends Cubit<List<Character>> {
  final CharacterLocalDataSource _localDataSource;

  FavoritesCubit(this._localDataSource) : super([]);

  Future<void> fetchFavorites() async {
    // Read directly from local Hive cache — no network call
    final cached = await _localDataSource.getCachedCharacters();
    final favorites = cached
        .where((model) => _localDataSource.isFavorite(model.id))
        .map((model) => model.toEntity(isFavorite: true))
        .toList();
    emit(favorites);
  }

  Future<void> toggleFavorite(int id) async {
    await _localDataSource.toggleFavorite(id);
    await fetchFavorites(); // Refresh the list
  }
}
