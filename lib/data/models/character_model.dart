import 'package:hive/hive.dart';
import '../../domain/entities/character.dart';

part 'character_model.g.dart';

@HiveType(typeId: 0)
class CharacterModel extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String status;
  @HiveField(3)
  final String species;
  @HiveField(4)
  final String type;
  @HiveField(5)
  final String gender;
  @HiveField(6)
  final String originName;
  @HiveField(7)
  final String locationName;
  @HiveField(8)
  final String image;
  @HiveField(9, defaultValue: [])
  final List<String> episode;

  CharacterModel({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.originName,
    required this.locationName,
    required this.image,
    this.episode = const [],
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    return CharacterModel(
      id: json['id'] as int,
      name: json['name'] as String,
      status: json['status'] as String,
      species: json['species'] as String,
      type: json['type'] as String,
      gender: json['gender'] as String,
      originName: (json['origin'] as Map<String, dynamic>)['name'] as String,
      locationName: (json['location'] as Map<String, dynamic>)['name'] as String,
      image: json['image'] as String,
      episode: (json['episode'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Character toEntity({bool isFavorite = false}) {
    return Character(
      id: id,
      name: name,
      status: status,
      species: species,
      type: type,
      gender: gender,
      originName: originName,
      locationName: locationName,
      image: image,
      episode: episode,
      isFavorite: isFavorite,
    );
  }

  factory CharacterModel.fromEntity(Character character) {
    return CharacterModel(
      id: character.id,
      name: character.name,
      status: character.status,
      species: character.species,
      type: character.type,
      gender: character.gender,
      originName: character.originName,
      locationName: character.locationName,
      image: character.image,
      episode: character.episode,
    );
  }
}
