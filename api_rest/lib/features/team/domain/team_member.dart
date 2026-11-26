import '../../../core/generations.dart';
import '../../../core/pokemon_types.dart';

/// Un Pokémon dentro de "Mi equipo" (la entidad sobre la que hacemos el CRUD).
class TeamMember {
  final String? id;
  final int pokemonId;
  final String pokemonName;
  final String nickname;
  final int level;
  final String notes;

  const TeamMember({
    this.id,
    required this.pokemonId,
    required this.pokemonName,
    required this.nickname,
    required this.level,
    this.notes = '',
  });

  TeamMember copyWith({String? id, String? nickname, int? level, String? notes}) {
    return TeamMember(
      id: id ?? this.id,
      pokemonId: pokemonId,
      pokemonName: pokemonName,
      nickname: nickname ?? this.nickname,
      level: level ?? this.level,
      notes: notes ?? this.notes,
    );
  }

  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
        id: (json['_id'] ?? json['id'])?.toString(),
        pokemonId: (json['pokemonId'] as num).toInt(),
        pokemonName: json['pokemonName'] as String,
        nickname: json['nickname'] as String,
        level: (json['level'] as num).toInt(),
        notes: (json['notes'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'pokemonId': pokemonId,
        'pokemonName': pokemonName,
        'nickname': nickname,
        'level': level,
        'notes': notes,
      };

  String get imageUrl => artworkUrl(pokemonId);
  String get speciesLabel => prettyName(pokemonName);
  Generation? get generation => generationOf(pokemonId);
}
