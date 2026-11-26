import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'features/pokedex/data/pokeapi_service.dart';
import 'features/pokedex/presentation/pokedex_provider.dart';
import 'features/team/data/local_team_repository.dart';
import 'features/team/data/remote_team_repository.dart';
import 'features/team/domain/team_repository.dart';
import 'features/team/presentation/team_provider.dart';
import 'home_shell.dart';

void main() => runApp(const PokeApp());

class PokeApp extends StatelessWidget {
  const PokeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final TeamRepository repo = AppConfig.useRemoteBackend
        ? RemoteTeamRepository(AppConfig.backendUrl)
        : LocalTeamRepository();

    return MultiProvider(
      providers: [
        Provider<PokeApiService>(create: (_) => PokeApiService()),
        ChangeNotifierProvider<PokedexProvider>(
          create: (c) => PokedexProvider(c.read<PokeApiService>()),
        ),
        ChangeNotifierProvider<TeamProvider>(
          create: (_) => TeamProvider(repo)..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Pokédex CRUD',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeShell(),
      ),
    );
  }
}
