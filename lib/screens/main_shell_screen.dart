import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import '../liquid_glass.dart';
import '../models/attraction.dart';
import 'attraction_detail_screen.dart';
import 'discover_screen.dart';
import 'history_screen.dart';
import 'map_screen.dart';

/// Root iOS 27 shell holding the persistent floating Liquid Glass Tab Bar above
/// all tab navigators and the draggable Map bottom sheet.
class MainShellScreen extends StatefulWidget {
  final TileProvider? mapTileProvider;

  const MainShellScreen({
    super.key,
    this.mapTileProvider,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<NavigatorState> _discoverNavKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _historyNavKey = GlobalKey<NavigatorState>();

  int _selectedTab = 0;
  bool _isLoggedIn = false;
  Attraction? _focusedMapAttraction;
  int _mapFocusVersion = 0;
  int _mapReopenVersion = 0;

  late final List<Attraction> _history;
  late final Set<String> _savedIds;
  final ValueNotifier<int> _shellRevision = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _history = [
      kAttractions.firstWhere((a) => a.id == 'bascarsija'),
      kAttractions.firstWhere((a) => a.id == 'vodopad_kravica'),
      kAttractions.firstWhere((a) => a.id == 'stari_most'),
    ];
    _savedIds = {'stari_most', 'bascarsija'};
  }

  @override
  void dispose() {
    _shellRevision.dispose();
    super.dispose();
  }

  void _recordHistory(Attraction item) {
    setState(() {
      _history.removeWhere((a) => a.id == item.id);
      _history.insert(0, item);
      _shellRevision.value++;
    });
  }

  void _toggleSaved(Attraction item) {
    setState(() {
      if (!_savedIds.add(item.id)) {
        _savedIds.remove(item.id);
      }
      _shellRevision.value++;
    });
  }

  void _setLoggedIn(bool value) {
    setState(() {
      _isLoggedIn = value;
      _shellRevision.value++;
    });
  }

  void _showOnMap(Attraction item) {
    setState(() {
      _focusedMapAttraction = item;
      _mapFocusVersion++;
      _selectedTab = 1;
    });
  }

  void _openDetailInNavigator(
    GlobalKey<NavigatorState> navKey,
    Attraction item,
  ) {
    _recordHistory(item);
    navKey.currentState?.push(
      CupertinoPageRoute<void>(
        builder: (_) => ValueListenableBuilder<int>(
          valueListenable: _shellRevision,
          builder: (_, _, _) {
            return AttractionDetailScreen(
              attraction: item,
              isSaved: _savedIds.contains(item.id),
              onToggleSaved: () => _toggleSaved(item),
              onShowOnMap: _showOnMap,
            );
          },
        ),
      ),
    );
  }

  void _onTabTap(int index) {
    if (index == _selectedTab) {
      if (index == 0) {
        _discoverNavKey.currentState?.popUntil((r) => r.isFirst);
      } else if (index == 1) {
        setState(() => _mapReopenVersion++);
      } else if (index == 2) {
        _historyNavKey.currentState?.popUntil((r) => r.isFirst);
      }
      return;
    }
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Stack(
            children: [
              IndexedStack(
                index: _selectedTab,
                children: [
                  Navigator(
                    key: _discoverNavKey,
                    onGenerateRoute: (_) => CupertinoPageRoute<void>(
                      builder: (_) => DiscoverScreen(
                        attractions: kAttractions,
                        onOpenAttraction: (item) =>
                            _openDetailInNavigator(_discoverNavKey, item),
                      ),
                    ),
                  ),
                  MapScreen(
                    attractions: kAttractions,
                    focusedAttraction: _focusedMapAttraction,
                    focusVersion: _mapFocusVersion,
                    reopenSheetVersion: _mapReopenVersion,
                    tileProvider: widget.mapTileProvider,
                    onOpenAttraction: (item) {
                      _recordHistory(item);
                      setState(() => _selectedTab = 0);
                      _openDetailInNavigator(_discoverNavKey, item);
                    },
                  ),
                  Navigator(
                    key: _historyNavKey,
                    onGenerateRoute: (_) => CupertinoPageRoute<void>(
                      builder: (_) => ValueListenableBuilder<int>(
                        valueListenable: _shellRevision,
                        builder: (_, _, _) {
                          final savedList = kAttractions
                              .where((a) => _savedIds.contains(a.id))
                              .toList();
                          return HistoryScreen(
                            isLoggedIn: _isLoggedIn,
                            history: List<Attraction>.unmodifiable(_history),
                            savedAttractions: savedList,
                            onLoginSuccess: () => _setLoggedIn(true),
                            onLogout: () => _setLoggedIn(false),
                            onOpenAttraction: (item) =>
                                _openDetailInNavigator(_historyNavKey, item),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: useNativeAppleLiquidGlass ? 0 : 28,
                right: useNativeAppleLiquidGlass ? 0 : 28,
                bottom: useNativeAppleLiquidGlass ? 0 : 18,
                child: SafeArea(
                  top: false,
                  child: LiquidGlassTabBar(
                    currentIndex: _selectedTab,
                    onTap: _onTabTap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
