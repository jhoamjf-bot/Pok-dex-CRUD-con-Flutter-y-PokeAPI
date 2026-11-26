import 'package:flutter/foundation.dart';

import '../domain/team_member.dart';
import '../domain/team_repository.dart';

class TeamProvider extends ChangeNotifier {
  TeamProvider(this._repo);

  final TeamRepository _repo;

  List<TeamMember> members = [];
  bool loading = false;
  String? error;

  /// READ
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      members = await _repo.getAll();
    } catch (e) {
      error = 'No se pudo cargar tu equipo.';
    }
    loading = false;
    notifyListeners();
  }

  /// CREATE
  Future<bool> add(TeamMember member) async {
    try {
      final saved = await _repo.create(member);
      members = [...members, saved];
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// UPDATE
  Future<bool> edit(TeamMember member) async {
    try {
      final saved = await _repo.update(member);
      members = [for (final m in members) m.id == saved.id ? saved : m];
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// DELETE (optimista: se quita de la lista y se revierte si la API falla)
  Future<bool> remove(TeamMember member) async {
    final id = member.id;
    if (id == null) return false;
    final backup = members;
    members = members.where((m) => m.id != id).toList();
    notifyListeners();
    try {
      await _repo.delete(id);
      return true;
    } catch (_) {
      members = backup;
      notifyListeners();
      return false;
    }
  }
}
