import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_config.dart';
import '../../../core/app_theme.dart';
import '../domain/team_member.dart';
import 'team_form_sheet.dart';
import 'team_provider.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final team = context.watch<TeamProvider>();
    final top = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mi equipo',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${team.members.length} Pokémon · '
                        '${AppConfig.useRemoteBackend ? "conectado a tu API" : "guardado en tu dispositivo"}',
                        style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Recargar',
                  onPressed: team.load,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(child: _body(context, team)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, TeamProvider team) {
    if (team.loading && team.members.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (team.error != null && team.members.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(team.error!),
            const SizedBox(height: 12),
            FilledButton(onPressed: team.load, child: const Text('Reintentar')),
          ],
        ),
      );
    }
    if (team.members.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.catching_pokemon, size: 84, color: Colors.grey.shade300),
              const SizedBox(height: 14),
              const Text(
                'Tu equipo está vacío',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Abre un Pokémon en el Pokédex y toca\n"Añadir a mi equipo".',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: team.members.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _MemberTile(member: team.members[i]),
    );
  }
}

Future<bool> _confirmDelete(BuildContext context, TeamMember m) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('¿Liberar Pokémon?'),
      content: Text('${m.nickname} saldrá de tu equipo.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Liberar')),
      ],
    ),
  );
  return res ?? false;
}

Future<void> _delete(BuildContext context, TeamMember m) async {
  final team = context.read<TeamProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final ok = await team.remove(m);
  messenger.showSnackBar(SnackBar(
    content: Text(ok ? '${m.nickname} fue liberado' : 'No se pudo eliminar'),
  ));
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final gen = member.generation;
    return Dismissible(
      key: ValueKey(member.id ?? '${member.pokemonId}-${member.nickname}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context, member),
      onDismissed: (_) => _delete(context, member),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showTeamForm(context, existing: member),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppTheme.brand.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Image.network(
                    member.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.catching_pokemon, color: Colors.grey.shade400),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.nickname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${member.speciesLabel}${gen == null ? "" : " · ${gen.label}"}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.ink,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Nv. ${member.level}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (member.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          member.notes,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') {
                      showTeamForm(context, existing: member);
                    } else if (await _confirmDelete(context, member)) {
                      if (context.mounted) _delete(context, member);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
