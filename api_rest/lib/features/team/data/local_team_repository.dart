import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/team_member.dart';
import '../domain/team_repository.dart';

/// CRUD guardado en el dispositivo (PokeAPI no permite escribir datos).
class LocalTeamRepository implements TeamRepository {
  static const _key = 'team_members_v1';

  Future<List<TeamMember>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    return (json.decode(raw) as List)
        .map((e) => TeamMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _write(List<TeamMember> members) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(members.map((m) => m.toJson()).toList()),
    );
  }

  @override
  Future<List<TeamMember>> getAll() => _read();

  @override
  Future<TeamMember> create(TeamMember member) async {
    final saved = member.copyWith(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
    );
    final all = await _read();
    await _write([...all, saved]);
    return saved;
  }

  @override
  Future<TeamMember> update(TeamMember member) async {
    final all = await _read();
    await _write([for (final m in all) m.id == member.id ? member : m]);
    return member;
  }

  @override
  Future<void> delete(String id) async {
    final all = await _read();
    await _write(all.where((m) => m.id != id).toList());
  }
}
