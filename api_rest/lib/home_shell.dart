import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/pokedex/presentation/pokedex_screen.dart';
import 'features/team/presentation/team_provider.dart';
import 'features/team/presentation/team_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final count = context.select<TeamProvider, int>((t) => t.members.length);

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [PokedexScreen(), TeamScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Pokédex',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.groups_rounded),
            ),
            label: 'Mi equipo',
          ),
        ],
      ),
    );
  }
}
