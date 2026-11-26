import 'team_member.dart';

/// Contrato del CRUD. La UI solo conoce esta interfaz, así puedes cambiar
/// de almacenamiento (local <-> tu API REST) sin tocar las pantallas.
abstract class TeamRepository {
  Future<List<TeamMember>> getAll(); // READ
  Future<TeamMember> create(TeamMember member); // CREATE
  Future<TeamMember> update(TeamMember member); // UPDATE
  Future<void> delete(String id); // DELETE
}
