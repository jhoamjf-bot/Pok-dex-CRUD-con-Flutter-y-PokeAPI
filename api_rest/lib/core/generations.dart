/// Las 9 generaciones de Pokémon (rangos del Pokédex Nacional).
class Generation {
  final int number;
  final String roman;
  final String region;
  final int first;
  final int last;

  const Generation(this.number, this.roman, this.region, this.first, this.last);

  int get count => last - first + 1;
  String get label => 'Gen $roman';
}

const List<Generation> generations = [
  Generation(1, 'I', 'Kanto', 1, 151),
  Generation(2, 'II', 'Johto', 152, 251),
  Generation(3, 'III', 'Hoenn', 252, 386),
  Generation(4, 'IV', 'Sinnoh', 387, 493),
  Generation(5, 'V', 'Teselia', 494, 649),
  Generation(6, 'VI', 'Kalos', 650, 721),
  Generation(7, 'VII', 'Alola', 722, 809),
  Generation(8, 'VIII', 'Galar', 810, 905),
  Generation(9, 'IX', 'Paldea', 906, 1025),
];

/// Devuelve la generación a la que pertenece un número de Pokédex.
Generation? generationOf(int pokedexId) {
  for (final g in generations) {
    if (pokedexId >= g.first && pokedexId <= g.last) return g;
  }
  return null;
}
