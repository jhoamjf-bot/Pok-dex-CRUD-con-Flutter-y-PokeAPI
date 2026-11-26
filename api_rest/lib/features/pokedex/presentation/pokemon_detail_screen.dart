import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_theme.dart';
import '../../../core/pokemon_types.dart';
import '../../team/presentation/team_form_sheet.dart';
import '../data/pokeapi_service.dart';
import '../domain/pokemon.dart';
import 'type_chip.dart';

class PokemonDetailScreen extends StatefulWidget {
  const PokemonDetailScreen({super.key, required this.id, this.initial});

  final int id;
  final PokemonDetail? initial;

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  late Future<PokemonDetail> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = widget.initial != null
        ? Future.value(widget.initial!)
        : context.read<PokeApiService>().fetchDetail('${widget.id}');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PokemonDetail>(
      future: _future,
      builder: (context, snap) {
        final data = snap.data;
        final color = data == null
            ? AppTheme.brand
            : typeInfo(data.types.first).color;

        return Scaffold(
          backgroundColor: color,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            title: Text(
              data?.displayName ?? '',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      right: 16,
                      top: 96,
                      child: Text(
                        dexNumber(widget.id),
                        style: TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.w900,
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 70),
                      child: Hero(
                        tag: 'poke-${widget.id}',
                        child: Image.network(
                          artworkUrl(widget.id),
                          height: 220,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.catching_pokemon,
                            size: 120,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF4F5F9),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: _content(snap, data, color),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(AsyncSnapshot<PokemonDetail> snap, PokemonDetail? d, Color color) {
    if (snap.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No se pudo cargar este Pokémon'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => setState(_load),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (d == null) return const Center(child: CircularProgressIndicator());

    final gen = d.generation;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
            children: [
              Text(
                d.displayName,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [for (final t in d.types) TypeChip(t)],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _InfoTile(
                    label: 'Generación',
                    value: gen == null ? '—' : gen.roman,
                    sub: gen?.region,
                  ),
                  const SizedBox(width: 10),
                  _InfoTile(label: 'Altura', value: '${d.heightM.toStringAsFixed(1)} m'),
                  const SizedBox(width: 10),
                  _InfoTile(label: 'Peso', value: '${d.weightKg.toStringAsFixed(1)} kg'),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'Habilidades',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in d.abilities)
                    Chip(
                      label: Text(prettyName(a)),
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Estadísticas base',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (final e in d.stats.entries)
                _StatBar(label: statLabels[e.key] ?? e.key, value: e.value, color: color),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.ink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => showTeamForm(
                  context,
                  pokemonId: d.id,
                  pokemonName: d.name,
                ),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text(
                  'Añadir a mi equipo',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.sub});

  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            if (sub != null)
              Text(sub!, style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          ),
          SizedBox(
            width: 34,
            child: Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (value / 200).clamp(0.0, 1.0),
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
