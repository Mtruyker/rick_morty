import '../../domain/entities/rm_character.dart';

class CharacterModel {
  const CharacterModel({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.image,
  });

  final int id;
  final String name;
  final String status;
  final String species;
  final String type;
  final String gender;
  final String origin;
  final String location;
  final String image;

  factory CharacterModel.fromApi(Map<String, dynamic> json) {
    final locationData = json['location'];
    final originData = json['origin'];

    return CharacterModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown',
      status: (json['status'] as String?)?.trim() ?? 'Unknown',
      species: (json['species'] as String?)?.trim() ?? 'Unknown',
      type: (json['type'] as String?)?.trim() ?? '',
      gender: (json['gender'] as String?)?.trim() ?? 'Unknown',
      origin: locationNameFromMap(originData),
      location: locationNameFromMap(locationData),
      image: (json['image'] as String?)?.trim() ?? '',
    );
  }

  factory CharacterModel.fromCache(Map<String, dynamic> json) {
    return CharacterModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? 'Unknown',
      status: (json['status'] as String?)?.trim() ?? 'Unknown',
      species: (json['species'] as String?)?.trim() ?? 'Unknown',
      type: (json['type'] as String?)?.trim() ?? '',
      gender: (json['gender'] as String?)?.trim() ?? 'Unknown',
      origin: (json['origin'] as String?)?.trim() ?? 'Unknown',
      location: (json['location'] as String?)?.trim() ?? 'Unknown',
      image: (json['image'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,
      'origin': origin,
      'location': location,
      'image': image,
    };
  }

  RmCharacter toEntity() {
    return RmCharacter(
      id: id,
      name: name,
      status: status,
      species: species,
      type: type,
      gender: gender,
      origin: origin,
      location: location,
      image: image,
    );
  }

  static String locationNameFromMap(Object? data) {
    if (data is! Map) {
      return 'Unknown';
    }

    final map = Map<String, dynamic>.from(data);
    return (map['name'] as String?)?.trim() ?? 'Unknown';
  }
}
