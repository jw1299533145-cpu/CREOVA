import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/projects.dart';

const types = [
  ('مشروع فيديو', 1080, 1920), ('تصميم صورة', 1080, 1080),
  ('منشور', 1080, 1350), ('إعلان', 1080, 1080),
  ('قصة عمودية', 1080, 1920), ('غلاف فيديو', 1920, 1080),
  ('مصغر YouTube', 1280, 720),
];

const studios = [
  ('استوديو الفيديو', Icons.movie), ('استوديو الصور', Icons.image),
  ('استوديو التصميم', Icons.dashboard), ('النصوص والترجمة', Icons.title),
  ('الصوت والموسيقى', Icons.mic), ('الذكاء الاصطناعي', Icons.auto_awesome),
];

class HomePage extends ConsumerWidget {
  const HomePage({super.key, required this.onCreated});
  final VoidCallback onCreated;

  Future<void> _newProject(BuildContext context, WidgetRef ref) async {
    final t = await showModalBottomSheet<(String, int, int)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final t in types)
            ListTile(
              title: Text(t.$1),
              subtitle: Text('${t.$2} × ${t.$3}',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right),
              onTap: () => Navigator.pop(c, t),
            ),
          ListTile(
            title: const Text('أبعاد مخصصة'),
            onTap: () async {
              final size = await _customSize(c);
              if (size != null && c.mounted) Navigator.pop(c, size);
            },
          ),
        ]),
      ),
    );
    if (t == null || !context.mounted) return;
    try {
      await ref.read(projectsProvider.notifier).create(t.$1, t.$2, t.$3);
      onCreated();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر حفظ المشروع')));
      }
    }
  }

  Future<(String, int, int)?> _customSize(BuildContext context) {
    var w = '', h = '';
    bool ok(int? v) => v != null && v >= 64 && v <= 8000;
    return showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('أبعاد مخصصة (64 - 8000)'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'العرض'),
              onChanged: (v) => w = v),
          TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الارتفاع'),
              onChanged: (v) => h = v),
        ]),
        actions: [
          FilledButton(
            onPressed: () {
              final x = int.tryParse(w), y = int.tryParse(h);
              if (ok(x) && ok(y)) Navigator.pop(c, ('مخصص', x!, y!));
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(colors: [violet, blue]),
        ),
        child: Column(children: [
          const Text('استوديو الإبداع الشامل',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () => _newProject(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('مشروع جديد'),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 1.3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final s in studios)
            Card(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(s.$2, size: 32),
                    Text(s.$1, textAlign: TextAlign.center),
                    Text('قريباً',
                        style: Theme.of(context).textTheme.labelSmall),
                  ]),
            ),
        ],
      ),
    ]);
  }
}
