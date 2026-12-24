import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import 'home.dart';
import 'projects_page.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('كريوفا CREOVA')),
        body: [
          HomePage(onCreated: () => setState(() => index = 1)),
          const ProjectsPage(),
          ListView(children: [
            SwitchListTile(
              title: const Text('الوضع الداكن'),
              value: ref.watch(themeProvider) == ThemeMode.dark,
              onChanged: (v) => ref.read(themeProvider.notifier).state =
                  v ? ThemeMode.dark : ThemeMode.light,
            ),
            const ListTile(
                title: Text('إصدار التطبيق'), subtitle: Text('0.1.0')),
          ]),
        ][index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.folder), label: 'مشاريعي'),
            NavigationDestination(icon: Icon(Icons.more_horiz), label: 'المزيد'),
          ],
        ),
      );
}
