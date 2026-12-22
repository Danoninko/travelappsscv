import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoScrollBehavior;
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'screens/main_shell_screen.dart';

void main() {
  runApp(const MojaAplikacija());
}

class MojaAplikacija extends StatelessWidget {
  final TileProvider? mapTileProvider;

  const MojaAplikacija({
    super.key,
    this.mapTileProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travelapp',
      scrollBehavior: const CupertinoScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        platform: TargetPlatform.iOS,
        scaffoldBackgroundColor: Colors.white,
        colorSchemeSeed: const Color(0xFF007AFF),
      ),
      home: MainShellScreen(mapTileProvider: mapTileProvider),
    );
  }
}
