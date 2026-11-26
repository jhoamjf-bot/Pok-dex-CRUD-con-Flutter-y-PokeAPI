import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/generations.dart';
import '../data/pokeapi_service.dart';
import '../domain/pokemon.dart';

class PokedexProvider extends ChangeNotifier {
  PokedexProvider(this._api) {
    _loadSummary();
    _reset();
  }

  static const _pageSize = 30;
  static const _fallbackTotal = 1025;

  final PokeApiService _api;

  final List<PokemonSummary> items = [];
  PokedexSummary? summary;
  Generation? generation; // null = todas
  bool loading = false;
  bool hasMore = true;
  String? error;

  int _next = 0; // offset de la API
  int _end = _fallbackTotal;
  int _token = 0; // invalida respuestas viejas al cambiar de filtro

  int get totalSpecies => summary?.species ?? _fallbackTotal;
  int get totalGenerations => summary?.generations ?? generations.length;

  Future<void> _loadSummary() async {
    try {
      summary = await _api.fetchSummary();
      notifyListeners();
    } catch (_) {
      // Si falla, se usan los valores por defecto.
    }
  }

  Future<void> setGeneration(Generation? g) async {
    if (g?.number == generation?.number) return;
    generation = g;
    await _reset();
  }

  Future<void> refresh() => _reset();

  Future<void> _reset() async {
    _token++;
    items.clear();
    error = null;
    hasMore = true;
    loading = false;
    _next = (generation?.first ?? 1) - 1;
    _end = generation?.last ?? totalSpecies;
    notifyListeners();
    await loadMore();
  }

  Future<void> loadMore() async {
    if (loading || !hasMore) return;
    loading = true;
    error = null;
    notifyListeners();

    final token = _token;
    try {
      final limit = min(_pageSize, _end - _next);
      if (limit <= 0) {
        hasMore = false;
      } else {
        final page = await _api.fetchPage(offset: _next, limit: limit);
        if (token != _token) return;
        items.addAll(page);
        _next += page.length;
        hasMore = _next < _end && page.isNotEmpty;
      }
    } catch (e) {
      if (token != _token) return;
      error = 'No se pudo cargar el Pokédex. Revisa tu conexión.';
    }
    loading = false;
    notifyListeners();
  }
}
