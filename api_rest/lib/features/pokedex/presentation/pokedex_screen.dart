import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_theme.dart';
import '../../../core/generations.dart';
import '../../../core/pokemon_types.dart';
import '../data/pokeapi_service.dart';
import 'pokedex_provider.dart';
import 'pokemon_card.dart';
import 'pokemon_detail_screen.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) {
      context.read<PokedexProvider>().loadMore();
    }
  }

  Future<void> _submitSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    final api = context.read<PokeApiService>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _searching = true);
    try {
      final found = await api.fetchDetail(q);
      if (!mounted) return;
      navigator.push(MaterialPageRoute(
        builder: (_) => PokemonDetailScreen(id: found.id, initial: found),
      ));
    } on PokeApiException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(e.status == 404
            ? 'No existe ningún Pokémon con "$q"'
            : 'No se pudo buscar. Intenta de nuevo.'),
      ));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sin conexión. Revisa tu internet.')),
      );
    }
    if (mounted) setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PokedexProvider>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        children: [
          _Header(
            controller: _search,
            searching: _searching,
            onSubmit: _submitSearch,
            total: p.totalSpecies,
            gens: p.totalGenerations,
          ),
          _GenerationBar(provider: p),
          Expanded(child: _buildBody(p)),
        ],
      ),
    );
  }

  Widget _buildBody(PokedexProvider p) {
    if (p.items.isEmpty && p.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (p.items.isEmpty && p.error != null) {
      return _ErrorView(message: p.error!, onRetry: p.refresh);
    }
    final extra = (p.hasMore || p.error != null) ? 1 : 0;
    return RefreshIndicator(
      onRefresh: p.refresh,
      child: GridView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 210,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: .82,
        ),
        itemCount: p.items.length + extra,
        itemBuilder: (_, i) {
          if (i < p.items.length) return PokemonCard(pokemon: p.items[i]);
          if (p.error != null) {
            return Center(
              child: IconButton.filledTonal(
                onPressed: p.loadMore,
                icon: const Icon(Icons.refresh),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator(strokeWidth: 3));
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.searching,
    required this.onSubmit,
    required this.total,
    required this.gens,
  });

  final TextEditingController controller;
  final bool searching;
  final ValueChanged<String> onSubmit;
  final int total;
  final int gens;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.brand, Color(0xFFB71C2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.catching_pokemon, color: Colors.white, size: 30),
              SizedBox(width: 10),
              Text(
                'Pokédex',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$total Pokémon · $gens generaciones',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            onSubmitted: onSubmit,
            decoration: InputDecoration(
              hintText: 'Buscar por nombre o número (ej. pikachu, 25)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _GenerationBar extends StatelessWidget {
  const _GenerationBar({required this.provider});

  final PokedexProvider provider;

  @override
  Widget build(BuildContext context) {
    final selected = provider.generation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            children: [
              _chip(context, 'Todas', selected == null, () => provider.setGeneration(null)),
              for (final g in generations)
                _chip(
                  context,
                  '${g.label} · ${g.region}',
                  selected?.number == g.number,
                  () => provider.setGeneration(g),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            selected == null
                ? 'Mostrando todas las generaciones'
                : 'Generación ${selected.roman} · ${selected.region} — '
                    '${selected.count} Pokémon (${dexNumber(selected.first)} a ${dexNumber(selected.last)})',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, String label, bool on, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: on,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: on ? Colors.white : AppTheme.ink,
        ),
        selectedColor: AppTheme.brand,
        backgroundColor: Colors.white,
        side: BorderSide.none,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
