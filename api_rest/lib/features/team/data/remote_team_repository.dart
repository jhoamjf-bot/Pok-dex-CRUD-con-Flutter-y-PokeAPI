import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/team_member.dart';
import '../domain/team_repository.dart';

/// CRUD contra TU API REST (proyecto formativo) usando los 4 verbos HTTP:
///   GET    {base}/team        -> lista
///   POST   {base}/team        -> crea
///   PUT    {base}/team/{id}   -> actualiza
///   DELETE {base}/team/{id}   -> elimina
class RemoteTeamRepository implements TeamRepository {
  RemoteTeamRepository(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const _headers = {'Content-Type': 'application/json'};

  Uri _uri([String path = '']) => Uri.parse('$baseUrl/team$path');

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  Map<String, dynamic> _asMap(dynamic body) {
    final map = body as Map<String, dynamic>;
    return (map['data'] ?? map) as Map<String, dynamic>;
  }

  @override
  Future<List<TeamMember>> getAll() async {
    final res = await _client.get(_uri());
    _check(res);
    final body = json.decode(res.body);
    final list = body is List ? body : (body['data'] as List? ?? const []);
    return list
        .map((e) => TeamMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TeamMember> create(TeamMember member) async {
    final res = await _client.post(
      _uri(),
      headers: _headers,
      body: json.encode(member.toJson()),
    );
    _check(res);
    return TeamMember.fromJson(_asMap(json.decode(res.body)));
  }

  @override
  Future<TeamMember> update(TeamMember member) async {
    final res = await _client.put(
      _uri('/${member.id}'),
      headers: _headers,
      body: json.encode(member.toJson()),
    );
    _check(res);
    return member;
  }

  @override
  Future<void> delete(String id) async {
    final res = await _client.delete(_uri('/$id'));
    _check(res);
  }
}
