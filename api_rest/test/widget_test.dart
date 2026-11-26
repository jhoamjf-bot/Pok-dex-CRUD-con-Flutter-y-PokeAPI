import 'package:flutter_test/flutter_test.dart';

import 'package:api_rest/core/generations.dart';
import 'package:api_rest/features/pokedex/domain/pokemon.dart';
import 'package:api_rest/features/team/domain/team_member.dart';

void main() {
  test('las 9 generaciones suman 1025 Pokémon', () {
    expect(generations.length, 9);
    expect(generations.fold<int>(0, (s, g) => s + g.count), 1025);
  });

  test('generationOf ubica bien los límites', () {
    expect(generationOf(1)?.roman, 'I');
    expect(generationOf(151)?.roman, 'I');
    expect(generationOf(152)?.roman, 'II');
    expect(generationOf(1025)?.roman, 'IX');
    expect(generationOf(10001), isNull);
  });

  test('PokemonSummary saca el id desde la url', () {
    final p = PokemonSummary.fromJson({
      'name': 'pikachu',
      'url': 'https://pokeapi.co/api/v2/pokemon/25/',
    });
    expect(p.id, 25);
    expect(p.generation?.region, 'Kanto');
  });

  test('TeamMember serializa y deserializa (acepta _id de MongoDB)', () {
    const m = TeamMember(
      id: 'abc',
      pokemonId: 6,
      pokemonName: 'charizard',
      nickname: 'Drako',
      level: 50,
    );
    final back = TeamMember.fromJson({..._asMongo(m.toJson())});
    expect(back.id, 'abc');
    expect(back.nickname, 'Drako');
  });
}

Map<String, dynamic> _asMongo(Map<String, dynamic> j) =>
    {...j, '_id': j['id']}..remove('id');
