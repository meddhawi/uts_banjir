import 'package:material_ui/material_ui.dart';

import 'checklist/halaman_checklist.dart';
import 'cuaca/halaman_cuaca.dart';
import 'titik/halaman_titik.dart';

void main() => runApp(const SiagaBanjirApp());

class SiagaBanjirApp extends StatelessWidget {
  const SiagaBanjirApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Siaga Banjir',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF006D60)),
    home: const Beranda(),
  );
}

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  var _tab = 0;

  static const _judul = ['Titik evakuasi', 'Prakiraan cuaca', 'Checklist'];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_judul[_tab])),
    body: IndexedStack(
      index: _tab,
      children: const [HalamanTitik(), HalamanCuaca(), HalamanChecklist()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.location_on_outlined),
          label: 'Titik',
        ),
        NavigationDestination(icon: Icon(Icons.cloud_outlined), label: 'Cuaca'),
        NavigationDestination(
          icon: Icon(Icons.checklist_outlined),
          label: 'Checklist',
        ),
      ],
    ),
  );
}
