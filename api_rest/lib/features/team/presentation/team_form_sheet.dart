import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/pokemon_types.dart';
import '../domain/team_member.dart';
import 'team_provider.dart';

/// Hoja inferior para CREAR (pasando pokemonId/pokemonName)
/// o EDITAR (pasando [existing]) un integrante del equipo.
Future<void> showTeamForm(
  BuildContext context, {
  TeamMember? existing,
  int? pokemonId,
  String? pokemonName,
}) {
  assert(existing != null || (pokemonId != null && pokemonName != null));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _TeamForm(
      existing: existing,
      pokemonId: existing?.pokemonId ?? pokemonId!,
      pokemonName: existing?.pokemonName ?? pokemonName!,
    ),
  );
}

class _TeamForm extends StatefulWidget {
  const _TeamForm({
    required this.existing,
    required this.pokemonId,
    required this.pokemonName,
  });

  final TeamMember? existing;
  final int pokemonId;
  final String pokemonName;

  @override
  State<_TeamForm> createState() => _TeamFormState();
}

class _TeamFormState extends State<_TeamForm> {
  late final TextEditingController _nick;
  late final TextEditingController _notes;
  late double _level;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nick = TextEditingController(text: widget.existing?.nickname ?? '');
    _notes = TextEditingController(text: widget.existing?.notes ?? '');
    _level = (widget.existing?.level ?? 50).toDouble();
  }

  @override
  void dispose() {
    _nick.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final team = context.read<TeamProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final species = prettyName(widget.pokemonName);
    final nick = _nick.text.trim().isEmpty ? species : _nick.text.trim();

    final bool ok;
    if (_isEdit) {
      ok = await team.edit(widget.existing!.copyWith(
        nickname: nick,
        level: _level.round(),
        notes: _notes.text.trim(),
      ));
    } else {
      ok = await team.add(TeamMember(
        pokemonId: widget.pokemonId,
        pokemonName: widget.pokemonName,
        nickname: nick,
        level: _level.round(),
        notes: _notes.text.trim(),
      ));
    }

    if (!mounted) return;
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(
        content: Text(_isEdit ? '$nick actualizado' : '¡$nick se unió a tu equipo!'),
      ));
    } else {
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final species = prettyName(widget.pokemonName);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.network(
                  artworkUrl(widget.pokemonId),
                  width: 72,
                  height: 72,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.catching_pokemon, size: 48),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEdit ? 'Editar integrante' : 'Añadir al equipo',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        '$species · ${dexNumber(widget.pokemonId)}',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nick,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Apodo',
                hintText: species,
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text('Nivel', style: TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(
                  '${_level.round()}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            Slider(
              value: _level,
              min: 1,
              max: 100,
              divisions: 99,
              onChanged: (v) => setState(() => _level = v),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notas',
                hintText: 'Movimientos, estrategia, dónde lo atrapaste…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEdit ? 'Guardar cambios' : 'Añadir'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
