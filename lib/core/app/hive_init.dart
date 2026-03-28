import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/character_model.dart';

class HiveInit {
  static Future<Map<String, Box>> init() async {
    await Hive.initFlutter();
    
    // Register Adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CharacterModelAdapter());
    }

    // Open Boxes
    final cacheBox = await Hive.openBox<CharacterModel>('characters_cache');
    final overrideBox = await Hive.openBox<CharacterModel>('characters_overrides');
    final favoriteBox = await Hive.openBox<bool>('characters_favorites');

    return {
      'cache': cacheBox,
      'override': overrideBox,
      'favorite': favoriteBox,
    };
  }
}
