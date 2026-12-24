import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Project {
  Project({required this.id, required this.name, required this.type,
      required this.width, required this.height, required this.updatedAt});
  final String id, name, type;
  final int width, height;
  final DateTime updatedAt;

  Project copyWith({String? id, String? name}) => Project(
      id: id ?? this.id, name: name ?? this.name, type: type,
      width: width, height: height, updatedAt: DateTime.now());

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'type': type, 'width': width,
        'height': height, 'updatedAt': updatedAt.toIso8601String(),
      };

  factory Project.fromJson(Map<String, dynamic> j) => Project(
      id: j['id'], name: j['name'], type: j['type'], width: j['width'],
      height: j['height'], updatedAt: DateTime.parse(j['updatedAt']));
}

/// Atomic JSON storage that keeps the previous good copy as .bak
class ProjectRepository {
  ProjectRepository(this.dir);
  final Directory dir;
  File get _file => File('${dir.path}/projects.json');
  File get _bak => File('${_file.path}.bak');

  Future<List<Project>> _parse(File f) async => [
        for (final j in jsonDecode(await f.readAsString()) as List)
          Project.fromJson(j)
      ];

  Future<List<Project>> load() async {
    if (await _file.exists()) {
      try {
        return await _parse(_file);
      } catch (_) {
        if (!await _bak.exists()) rethrow;
      }
    }
    return await _bak.exists() ? _parse(_bak) : [];
  }

  Future<void> save(List<Project> items) async {
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(
        jsonEncode([for (final p in items) p.toJson()]), flush: true);
    if (await _file.exists()) {
      try {
        await _parse(_file);
        await _file.copy(_bak.path);
      } catch (_) {/* keep the older good backup */}
    }
    await tmp.rename(_file.path);
  }
}

final repoProvider =
    Provider<ProjectRepository>((ref) => throw UnimplementedError());

class Projects extends AsyncNotifier<List<Project>> {
  Future<void> _queue = Future.value();

  @override
  Future<List<Project>> build() => ref.read(repoProvider).load();

  Future<void> _change(List<Project> Function(List<Project>) edit) {
    final op = _queue.then((_) async {
      final next = edit(await future);
      await ref.read(repoProvider).save(next);
      state = AsyncData(next);
    });
    _queue = op.catchError((_) {});
    return op;
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> create(String type, int w, int h) => _change((l) => [
        Project(id: _newId(), name: type, type: type, width: w, height: h,
            updatedAt: DateTime.now()),
        ...l
      ]);
  Future<void> rename(String id, String name) => _change(
      (l) => [for (final p in l) p.id == id ? p.copyWith(name: name) : p]);
  Future<void> duplicate(Project p) => _change(
      (l) => [p.copyWith(id: _newId(), name: '${p.name} (نسخة)'), ...l]);
  Future<void> delete(String id) =>
      _change((l) => l.where((p) => p.id != id).toList());
}

final projectsProvider =
    AsyncNotifierProvider<Projects, List<Project>>(Projects.new);
