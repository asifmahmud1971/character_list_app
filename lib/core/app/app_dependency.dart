import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:hive/hive.dart';
import 'app_dependency.config.dart';
import 'hive_init.dart';
import '../../data/datasources/local/character_local_datasource.dart';
import '../../data/models/character_model.dart';

final instance = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  // Manual initialization of Hive and Boxes
  final boxes = await HiveInit.init();
  
  final characterLocalDataSource = CharacterLocalDataSourceImpl(
    boxes['cache'] as Box<CharacterModel>,
    boxes['override'] as Box<CharacterModel>,
    boxes['favorite'] as Box<bool>,
  );

  instance.registerLazySingleton<CharacterLocalDataSource>(() => characterLocalDataSource);

  // Initialize generated dependencies
  instance.init();
}
