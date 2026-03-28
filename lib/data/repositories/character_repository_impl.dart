import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/enum/http_method.dart';
import '../../core/network/api_request.dart';
import '../../core/network/api_urls.dart';
import '../../core/typedef/typedef.dart';
import '../../domain/entities/character.dart';
import '../datasources/local/character_local_datasource.dart';
import '../models/character_model.dart';
import 'character_repository.dart';

@Injectable(as: CharacterRepository)
class CharacterRepositoryImp implements CharacterRepository {
  CharacterRepositoryImp({
    required this.apiRequest,
    required this.localDataSource,
  });

  final ApiRequest apiRequest;
  final CharacterLocalDataSource localDataSource;

  @override
  Result<List<Character>> getCharacters({int page = 1}) async {
    final result = await apiRequest.performRequest<List<Character>>(
      url: ApiUrls.character,
      method: HttpMethod.get,
      params: {'page': page},
      fromJson: (json) {
        final results = json['results'] as List<dynamic>;
        final models = results
            .map((e) => CharacterModel.fromJson(e as Map<String, dynamic>))
            .toList();
        unawaited(localDataSource.cacheCharacters(models));
        return models.map((m) {
          final override = localDataSource.getOverrideSync(m.id);
          return (override ?? m).toEntity(
              isFavorite: localDataSource.isFavorite(m.id));
        }).toList();
      },
    );

    if (result.isLeft()) {
      if (page == 1) {
        final cached = await localDataSource.getCachedCharacters();
        if (cached.isNotEmpty) {
          return Right(cached.map((m) {
            final override = localDataSource.getOverrideSync(m.id);
            return (override ?? m).toEntity(
                isFavorite: localDataSource.isFavorite(m.id));
          }).toList());
        }
      }
      return result;
    }

    return result;
  }

  @override
  Result<Character> getCharacter(int id) {
    return apiRequest.performRequest(
      url: ApiUrls.character,
      method: HttpMethod.get,
      id: id,
      fromJson: (json) {
        final model = CharacterModel.fromJson(json as Map<String, dynamic>);
        final override = localDataSource.getOverrideSync(id);
        return (override ?? model).toEntity(
            isFavorite: localDataSource.isFavorite(id));
      },
    );
  }

  @override
  Result<void> toggleFavorite(int id) async {
    await localDataSource.toggleFavorite(id);
    return const Right(null);
  }

  @override
  Result<void> saveOverride(Character character) async {
    await localDataSource.saveOverride(CharacterModel.fromEntity(character));
    return const Right(null);
  }

  @override
  Result<void> resetOverride(int id) async {
    await localDataSource.resetOverride(id);
    return const Right(null);
  }
}
