import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/projects.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  Future<void> _action(
      BuildContext context, WidgetRef ref, String a, Project p) async {
    final store = ref.read(projectsProvider.notifier);
    try {
      if (a == 'copy') {
        await store.duplicate(p);
        return;
      }
      var name = p.name;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(a == 'delete' ? 'حذف المشروع؟' : 'إعادة التسمية'),
          content: a == 'delete'
              ? Text(p.name)
              : TextFormField(
                  initialValue: name, onChanged: (v) => name = v),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('إلغاء')),
            FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: Text(a == 'delete' ? 'حذف' : 'حفظ')),
          ],
        ),
      );
      if (ok != true) return;
      if (a == 'delete') {
        await store.delete(p.id);
      } else if (name.trim().isNotEmpty) {
        await store.rename(p.id, name.trim());
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر حفظ التغيير')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(projectsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) =>
                const Center(child: Text('تعذرت قراءة ملف المشاريع')),
            data: (list) => list.isEmpty
                ? const Center(child: Text('أنشئ أول مشروع من الرئيسية'))
                : ListView(children: [
                    for (final p in list)
                      ListTile(
                        title: Text(p.name),
                        subtitle: Text(
                            '${p.type}، ${p.width}×${p.height}\nآخر تعديل ${p.updatedAt.toString().substring(0, 16)}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (a) => _action(context, ref, a, p),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                                value: 'rename', child: Text('إعادة تسمية')),
                            PopupMenuItem(value: 'copy', child: Text('نسخ')),
                            PopupMenuItem(value: 'delete', child: Text('حذف')),
                          ],
                        ),
                      ),
                  ]),
          );
}
