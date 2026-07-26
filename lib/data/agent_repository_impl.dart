import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/firebase_bootstrap.dart';
import '../domain/entities/agent.dart';
import '../domain/repositories/agent_repository.dart';
import 'agent_seed.dart';

class AgentRepositoryImpl implements AgentRepository {
  AgentRepositoryImpl._();
  static final AgentRepositoryImpl instance = AgentRepositoryImpl._();

  factory AgentRepositoryImpl() => instance;

  final List<Agent> _agents = [];
  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('agents');

  void reset() {
    _agents
      ..clear()
      ..addAll(seedAgents());
    _loaded = true;
  }

  Future<void> load() async {
    if (_loaded) return;

    if (!FirebaseBootstrap.isSupportedPlatform) {
      reset();
      return;
    }

    try {
      await _seedMissingAgents();
      final snap = await _collection.get();
      final loaded =
          snap.docs
              .map((doc) => _fromMap(doc.id, doc.data()))
              .whereType<Agent>()
              .toList()
            ..sort((a, b) => a.id.compareTo(b.id));

      if (loaded.isEmpty) {
        reset();
        return;
      }

      _agents
        ..clear()
        ..addAll(loaded);
      _loaded = true;
    } catch (_) {
      reset();
    }
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    await load();
  }

  Future<void> _seedMissingAgents() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final agent in seedAgents()) {
      final ref = _collection.doc('${agent.id}');
      final snap = await ref.get();
      final data = snap.data();
      if (!snap.exists || data == null || data.isEmpty) {
        batch.set(ref, _toMap(agent), SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  Map<String, dynamic> _toMap(Agent agent) {
    return {
      'id': agent.id,
      'name': agent.name,
      'shop': agent.shop,
      'region': agent.region,
      'status': agent.status,
      'tl': agent.tl,
      'phone': agent.phone,
      'country': agent.country,
      'biometricEnrolled': agent.biometricEnrolled,
    };
  }

  Agent? _fromMap(String docId, Map<String, dynamic> data) {
    if (data.isEmpty && int.tryParse(docId) == null) return null;

    final idValue = data['id'];
    final parsedId = idValue is int
        ? idValue
        : idValue is String
        ? int.tryParse(idValue)
        : int.tryParse(docId);
    if (parsedId == null) return null;

    return Agent(
      id: parsedId,
      name: '${data['name'] ?? 'Agent $parsedId'}',
      shop: '${data['shop'] ?? 'Kampala Main'}',
      region: '${data['region'] ?? 'Central'}',
      status: '${data['status'] ?? 'active'}',
      tl: '${data['tl'] ?? 'Amara Osei'}',
      phone: '${data['phone'] ?? ''}',
      country: '${data['country'] ?? 'Uganda'}',
      biometricEnrolled: data['biometricEnrolled'] == true,
    );
  }

  @override
  Future<List<Agent>> getAgents() async {
    await _ensureLoaded();
    return List.unmodifiable(_agents);
  }

  @override
  Future<Agent?> getAgentById(int id) async {
    await _ensureLoaded();
    try {
      return _agents.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Agent?> getByName(String name) async {
    await _ensureLoaded();
    try {
      return _agents.firstWhere(
        (a) => a.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Agent?> getByPhone(String phone) async {
    await _ensureLoaded();
    try {
      return _agents.firstWhere((a) => a.phone == phone);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addAgent(Agent agent) async {
    await _ensureLoaded();
    final nextId = _agents.isEmpty
        ? 1
        : _agents.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;
    final created = Agent(
      id: nextId,
      name: agent.name,
      shop: agent.shop,
      region: agent.region,
      status: agent.status,
      tl: agent.tl,
      phone: agent.phone,
      country: agent.country,
      biometricEnrolled: agent.biometricEnrolled,
    );
    _agents.add(created);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('$nextId').set(_toMap(created));
    }
  }

  @override
  Future<void> updateAgent(Agent agent) async {
    await _ensureLoaded();
    final i = _agents.indexWhere((a) => a.id == agent.id);
    if (i >= 0) _agents[i] = agent;

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection
          .doc('${agent.id}')
          .set(_toMap(agent), SetOptions(merge: true));
    }
  }

  @override
  Future<void> deleteAgent(int id) async {
    await _ensureLoaded();
    _agents.removeWhere((a) => a.id == id);

    if (FirebaseBootstrap.isSupportedPlatform) {
      await _collection.doc('$id').delete();
    }
  }
}
