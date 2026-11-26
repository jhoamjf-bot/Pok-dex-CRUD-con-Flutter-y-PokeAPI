import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/pokemon.dart';

class PokeApiException implements Exception {
  final String message;
  final int? status;
  const PokeApiException(this.message, [this.status]);

  @override
  String toString() => message;
}

/// Cliente de PokeAPI (https://pokeapi.co). Es una API de SOLO LECTURA (GET).
class PokeApiService {
  PokeApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://pokeapi.co/api/v2';

  Future<Map<String, dynamic>> _get(String path) async {
    final res = await _client.get(Uri.parse('$_base$path'));
    if (res.statusCode == 404) {
      throw const PokeApiException('No encontrado', 404);
    }
    if (res.statusCode != 200) {
      throw PokeApiException('Error del servidor (${res.statusCode})', res.statusCode);
    }
    return json.decode(res.body) as Map<String, dynamic>;
  }

  Future<int> _count(String resource) async {
    final data = await _get('/$resource?limit=1');
    return data['count'] as int;
  }

  /// Cuántos Pokémon (especies) y generaciones existen, según la API.
  Future<PokedexSummary> fetchSummary() async {
    final r = await Future.wait([_count('pokemon-species'), _count('generation')]);
    return PokedexSummary(species: r[0], generations: r[1]);
  }

  /// GET /pokemon?limit=&offset=
  Future<List<PokemonSummary>> fetchPage({required int offset, required int limit}) async {
    final data = await _get('/pokemon?limit=$limit&offset=$offset');
    return (data['results'] as List)
        .map((e) => PokemonSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /pokemon/{id o nombre}
  Future<PokemonDetail> fetchDetail(String idOrName) async {
    final key = Uri.encodeComponent(
      idOrName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-'),
    );
    return PokemonDetail.fromJson(await _get('/pokemon/$key'));
  }
}
