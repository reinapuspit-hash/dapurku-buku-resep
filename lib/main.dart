import 'package:material_ui/material_ui.dart';

import 'screens/main_shell_screen.dart';
import 'utils/app_theme.dart';
import 'utils/konstanta.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: namaAplikasi,
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      home: const MainShellScreen(),
    );
  }
}
