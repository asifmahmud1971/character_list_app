// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:pridesys_task/core/app/app_preference.dart' as _i82;
import 'package:pridesys_task/core/network/api_client.dart' as _i302;
import 'package:pridesys_task/core/network/api_request.dart' as _i862;
import 'package:pridesys_task/core/network/dio_module.dart' as _i1025;
import 'package:pridesys_task/data/datasources/local/character_local_datasource.dart'
    as _i563;
import 'package:pridesys_task/data/repositories/character_repository.dart'
    as _i820;
import 'package:pridesys_task/data/repositories/character_repository_impl.dart'
    as _i749;
import 'package:pridesys_task/domain/usecases/get_character.dart' as _i211;
import 'package:pridesys_task/domain/usecases/get_characters.dart' as _i852;
import 'package:pridesys_task/domain/usecases/reset_character_override.dart'
    as _i698;
import 'package:pridesys_task/domain/usecases/toggle_favorite.dart' as _i805;
import 'package:pridesys_task/domain/usecases/update_character.dart' as _i707;
import 'package:pridesys_task/presentation/cubit/character_detail_cubit.dart'
    as _i950;
import 'package:pridesys_task/presentation/cubit/character_list_cubit.dart'
    as _i632;
import 'package:pridesys_task/presentation/cubit/favorites_cubit.dart' as _i987;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final dioModule = _$DioModule();
    gh.factory<_i82.AppPreferences>(() => _i82.AppPreferences());
    gh.factory<_i862.ApiRequest>(() => _i862.ApiRequest());
    gh.lazySingleton<_i361.Dio>(() => dioModule.dio);
    gh.factory<_i302.ApiClient>(() => _i302.ApiClient(gh<_i361.Dio>()));
    gh.factory<_i820.CharacterRepository>(() => _i749.CharacterRepositoryImp(
          apiRequest: gh<_i862.ApiRequest>(),
          localDataSource: gh<_i563.CharacterLocalDataSource>(),
        ));
    gh.factory<_i987.FavoritesCubit>(
        () => _i987.FavoritesCubit(gh<_i563.CharacterLocalDataSource>()));
    gh.factory<_i707.UpdateCharacter>(
        () => _i707.UpdateCharacter(gh<_i820.CharacterRepository>()));
    gh.factory<_i852.GetCharacters>(
        () => _i852.GetCharacters(gh<_i820.CharacterRepository>()));
    gh.factory<_i211.GetCharacter>(
        () => _i211.GetCharacter(gh<_i820.CharacterRepository>()));
    gh.factory<_i805.ToggleFavorite>(
        () => _i805.ToggleFavorite(gh<_i820.CharacterRepository>()));
    gh.factory<_i698.ResetCharacterOverride>(
        () => _i698.ResetCharacterOverride(gh<_i820.CharacterRepository>()));
    gh.factory<_i950.CharacterDetailCubit>(() => _i950.CharacterDetailCubit(
          gh<_i211.GetCharacter>(),
          gh<_i805.ToggleFavorite>(),
          gh<_i707.UpdateCharacter>(),
          gh<_i698.ResetCharacterOverride>(),
        ));
    gh.factory<_i632.CharacterListCubit>(() => _i632.CharacterListCubit(
          gh<_i852.GetCharacters>(),
          gh<_i805.ToggleFavorite>(),
        ));
    return this;
  }
}

class _$DioModule extends _i1025.DioModule {}
