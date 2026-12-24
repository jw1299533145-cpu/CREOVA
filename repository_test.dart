import 'dart:io';
import 'package:creova/data/projects.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('save, load, and recover from a damaged file', () async {
    final dir = await Directory.systemTemp.createTemp();
    final repo = ProjectRepository(dir);
    final p = Project(id: '1', name: 'تجربة', type: 'منشور',
        width: 10, height: 20, updatedAt: DateTime.now());
    await repo.save([p]);
    await repo.save([p]);
    expect((await repo.load()).single.name, 'تجربة');
    await File('${dir.path}/projects.json').writeAsString('{broken');
    expect((await repo.load()).single.id, '1');
    await dir.delete(recursive: true);
  });
}
