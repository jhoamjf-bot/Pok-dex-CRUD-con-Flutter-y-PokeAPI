import 'package:flutter/material.dart';

class TypeInfo {
  final String label;
  final Color color;
  const TypeInfo(this.label, this.color);
}

const Map<String, TypeInfo> _types = {
  'normal': TypeInfo('Normal', Color(0xFFA8A77A)),
  'fire': TypeInfo('Fuego', Color(0xFFEE8130)),
  'water': TypeInfo('Agua', Color(0xFF6390F0)),
  'electric': TypeInfo('Eléctrico', Color(0xFFF7D02C)),
  'grass': TypeInfo('Planta', Color(0xFF7AC74C)),
  'ice': TypeInfo('Hielo', Color(0xFF96D9D6)),
  'fighting': TypeInfo('Lucha', Color(0xFFC22E28)),
  'poison': TypeInfo('Veneno', Color(0xFFA33EA1)),
  'ground': TypeInfo('Tierra', Color(0xFFE2BF65)),
  'flying': TypeInfo('Volador', Color(0xFFA98FF3)),
  'psychic': TypeInfo('Psíquico', Color(0xFFF95587)),
  'bug': TypeInfo('Bicho', Color(0xFFA6B91A)),
  'rock': TypeInfo('Roca', Color(0xFFB6A136)),
  'ghost': TypeInfo('Fantasma', Color(0xFF735797)),
  'dragon': TypeInfo('Dragón', Color(0xFF6F35FC)),
  'dark': TypeInfo('Siniestro', Color(0xFF705746)),
  'steel': TypeInfo('Acero', Color(0xFFB7B7CE)),
  'fairy': TypeInfo('Hada', Color(0xFFD685AD)),
};

TypeInfo typeInfo(String apiName) =>
    _types[apiName] ?? const TypeInfo('???', Color(0xFF9E9E9E));

const Map<String, String> statLabels = {
  'hp': 'PS',
  'attack': 'Ataque',
  'defense': 'Defensa',
  'special-attack': 'At. Esp.',
  'special-defense': 'Def. Esp.',
  'speed': 'Velocidad',
};

String prettyName(String apiName) => apiName
    .split('-')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

String dexNumber(int id) => '#${id.toString().padLeft(4, '0')}';

String artworkUrl(int id) =>
    'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
