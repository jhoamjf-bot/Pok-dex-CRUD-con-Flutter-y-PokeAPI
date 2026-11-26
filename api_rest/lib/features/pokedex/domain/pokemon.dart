import '../../../core/generations.dart';
import '../../../core/pokemon_types.dart';

/// Elemento ligero de la lista (GET /pokemon).
class PokemonSummary {
  final int id;
  final String name;

  const PokemonSummary({required this.id, required this.name});

  factory PokemonSummary.fromJson(Map<String, dynamic> json) {
    final segments = Uri.parse(json['url'] as String)
        .pathSegments
        .where((s) => s.isNotEmpty);
    return PokemonSummary(
      id: int.parse(segments.last),
      name: json['name'] as String,
    );
  }

  String get displayName => prettyName(name);
  String get imageUrl => artworkUrl(id);
  Generation? get generation => generationOf(id);
}

/// Detalle completo (GET /pokemon/{id|nombre}).
class PokemonDetail {
  final int id;
  final String name;
  final List<String> types;
  final double heightM;
  final double weightKg;
  final int? baseExperience;
  final Map<String, int> stats;
  final List<String> abilities;

  const PokemonDetail({
    required this.id,
    required this.name,
    required this.types,
    required this.heightM,
    required this.weightKg,
    required this.baseExperience,
    required this.stats,
    required this.abilities,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    return PokemonDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      heightM: (json['height'] as int) / 10,
      weightKg: (json['weight'] as int) / 10,
      baseExperience: json['base_experience'] as int?,
      stats: {
        for (final s in json['stats'] as List)
          (s['stat']['name'] as String): s['base_stat'] as int,
      },
      abilities: (json['abilities'] as List)
          .map((a) => a['ability']['name'] as String)
          .toList(),
    );
  }

  String get displayName => prettyName(name);
  String get imageUrl => artworkUrl(id);
  Generation? get generation => generationOf(id);
}

/// Totales que muestra la cabecera (vienen de la API).
class PokedexSummary {
  final int species;
  final int generations;
  const PokedexSummary({required this.species, required this.generations});
}
