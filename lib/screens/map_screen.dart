import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../liquid_glass.dart';
import '../models/attraction.dart';

/// Screens 3 & 4 (`Mapa`): full-bleed interactive map with custom rating pill
/// markers and a draggable Liquid Glass `Atrakcije` sheet sliding behind the
/// floating Tab Bar.
class MapScreen extends StatefulWidget {
  final List<Attraction> attractions;
  final Attraction? focusedAttraction;
  final int focusVersion;
  final int reopenSheetVersion;
  final ValueChanged<Attraction> onOpenAttraction;
  final TileProvider? tileProvider;

  const MapScreen({
    super.key,
    required this.attractions,
    this.focusedAttraction,
    this.focusVersion = 0,
    this.reopenSheetVersion = 0,
    required this.onOpenAttraction,
    this.tileProvider,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _sarajevoCenter = LatLng(43.845, 18.375);
  static const Color _iosBlue = Color(0xFF007AFF);
  static const Color _iosLabel = Color(0xFF1C1C1E);
  static const Color _iosSecondary = Color(0xFF6E6E73);

  // Subtle green-leaning matrix to evoke Apple Maps' light topographic palette.
  static const ColorFilter _appleMapsTint = ColorFilter.matrix(<double>[
    0.92, 0.04, 0.02, 0, -4,
    0.02, 1.02, 0.02, 0, 2,
    0.02, 0.04, 0.90, 0, -6,
    0, 0, 0, 1, 0,
  ]);

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  bool _isSheetOpen = true;
  bool _showSearch = false;
  String _searchQuery = '';
  String? _selectedAttractionId;

  @override
  void initState() {
    super.initState();
    _selectedAttractionId = widget.focusedAttraction?.id;
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusVersion != oldWidget.focusVersion &&
        widget.focusedAttraction != null) {
      final target = widget.focusedAttraction!;
      setState(() {
        _selectedAttractionId = target.id;
        _isSheetOpen = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _mapController.move(LatLng(target.latitude, target.longitude), 12.5);
      });
    } else if (widget.reopenSheetVersion != oldWidget.reopenSheetVersion) {
      if (!_isSheetOpen) {
        setState(() => _isSheetOpen = true);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _focusMarker(Attraction item) {
    setState(() {
      _selectedAttractionId = item.id;
      _isSheetOpen = true;
    });
    _mapController.move(LatLng(item.latitude, item.longitude), 12.0);
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      if (_showSearch) {
        _isSheetOpen = true;
      } else {
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  List<Attraction> _orderedSheetAttractions() {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = widget.attractions.where((a) {
      if (query.isEmpty) return true;
      return a.title.toLowerCase().contains(query) ||
          a.city.toLowerCase().contains(query) ||
          a.category.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      if (a.id == _selectedAttractionId) return -1;
      if (b.id == _selectedAttractionId) return 1;
      if (a.showOnMapOverview && !b.showOnMapOverview) return -1;
      if (!a.showOnMapOverview && b.showOnMapOverview) return 1;
      return 0;
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final sheetItems = _orderedSheetAttractions();

    return Scaffold(
      backgroundColor: const Color(0xFFCDE5BE),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFC4E1B2),
                    Color(0xFFD7EAC9),
                    Color(0xFFBEDDA9),
                  ],
                ),
              ),
              child: FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _sarajevoCenter,
                  initialZoom: 10.8,
                  minZoom: 6.5,
                  maxZoom: 17.5,
                ),
                children: [
                  ColorFiltered(
                    colorFilter: _appleMapsTint,
                    child: TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.travelapp',
                      tileProvider: widget.tileProvider,
                      evictErrorTileStrategy: EvictErrorTileStrategy.none,
                    ),
                  ),
                  MarkerLayer(
                    markers: widget.attractions.map((item) {
                      final isSelected = item.id == _selectedAttractionId;
                      return Marker(
                        point: LatLng(item.latitude, item.longitude),
                        width: 132,
                        height: 56,
                        alignment: Alignment.topCenter,
                        child: _RatingPillMarker(
                          attraction: item,
                          isSelected: isSelected,
                          onTap: () => _focusMarker(item),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Top search control (floating Liquid Glass)
          Positioned(
            top: topPadding + 10,
            left: 16,
            right: 16,
            child: Row(
              children: [
                if (_showSearch)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: LiquidGlassSurface(
                        borderRadius: 999,
                        blurSigma: 24,
                        tintColor: Colors.white,
                        tintOpacity: 0.78,
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          decoration: const InputDecoration(
                            hintText: 'Pretraži na mapi...',
                            hintStyle:
                                TextStyle(color: _iosSecondary, fontSize: 14.5),
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              color: _iosSecondary,
                              size: 18,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                LiquidGlassIconButton(
                  icon: _showSearch
                      ? CupertinoIcons.xmark
                      : CupertinoIcons.search,
                  sfSymbol: _showSearch ? 'xmark' : 'magnifyingglass',
                  iconSize: 19,
                  tintOpacity: 0.80,
                  tooltip: _showSearch ? 'Zatvori pretragu' : 'Pretraži mapu',
                  onPressed: _toggleSearch,
                ),
              ],
            ),
          ),

          // Screen 3 draggable Liquid Glass bottom sheet (slides behind Tab Bar)
          if (_isSheetOpen)
            DraggableScrollableSheet(
              initialChildSize: 0.50,
              minChildSize: 0.28,
              maxChildSize: 0.86,
              builder: (context, scrollController) {
                return LiquidGlassSurface(
                  customBorderRadius: const BorderRadius.vertical(
                    top: Radius.circular(34),
                  ),
                  blurSigma: 28,
                  tintColor: const Color(0xFFF7F8FA),
                  tintOpacity: 0.74,
                  shadows: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 28,
                      offset: const Offset(0, -6),
                    ),
                  ],
                  child: ListView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 118),
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          LiquidGlassIconButton(
                            icon: CupertinoIcons.xmark,
                            sfSymbol: 'xmark',
                            iconSize: 17,
                            size: 38,
                            tintOpacity: 0.76,
                            tooltip: 'Zatvori listu atrakcija',
                            onPressed: () =>
                                setState(() => _isSheetOpen = false),
                          ),
                          const Expanded(
                            child: Text(
                              'Atrakcije',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.25,
                                color: _iosLabel,
                              ),
                            ),
                          ),
                          const SizedBox(width: 38),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (sheetItems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Text(
                            'Nema atrakcija za traženi pojam.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: _iosSecondary,
                            ),
                          ),
                        )
                      else
                        ...sheetItems.map(
                          (item) => _MapAttractionSection(
                            attraction: item,
                            isHighlighted: item.id == _selectedAttractionId,
                            onInfoTap: () => widget.onOpenAttraction(item),
                            onTitleTap: () => _focusMarker(item),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

          // Small blue indicator pill when collapsed & an attraction is focused
          if (!_isSheetOpen && _selectedAttractionId != null)
            Positioned(
              left: 18,
              top: topPadding + 10,
              child: LiquidGlassButton(
                label: 'Atrakcije',
                sfSymbol: 'list.bullet',
                prominent: true,
                width: 132,
                height: 40,
                tintColor: _iosBlue,
                tintOpacity: 0.85,
                darkStyle: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                onPressed: () => setState(() => _isSheetOpen = true),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.list_bullet,
                      size: 16,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Atrakcije',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RatingPillMarker extends StatelessWidget {
  final Attraction attraction;
  final bool isSelected;
  final VoidCallback onTap;

  const _RatingPillMarker({
    required this.attraction,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF007AFF)
                    : Colors.white.withValues(alpha: 0.95),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? const Color(0xFF007AFF) : Colors.black)
                      .withValues(alpha: isSelected ? 0.30 : 0.16),
                  blurRadius: isSelected ? 14 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: Color(0xFF1C1C1E),
                ),
                const SizedBox(width: 2.5),
                Text(
                  attraction.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C1E),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              attraction.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1C1E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapAttractionSection extends StatelessWidget {
  final Attraction attraction;
  final bool isHighlighted;
  final VoidCallback onInfoTap;
  final VoidCallback onTitleTap;

  const _MapAttractionSection({
    required this.attraction,
    required this.isHighlighted,
    required this.onInfoTap,
    required this.onTitleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTitleTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attraction.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                          color: isHighlighted
                              ? const Color(0xFF007AFF)
                              : const Color(0xFF1C1C1E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            attraction.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6E6E73),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Color(0xFFFFB800),
                          ),
                          Text(
                            ' · ${attraction.distanceLabel}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF6E6E73),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onInfoTap,
                tooltip: 'Otvori detalje',
                icon: const Icon(
                  CupertinoIcons.info_circle,
                  size: 20,
                  color: Color(0xFF3A3A3C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: attraction.galleryImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: onInfoTap,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      attraction.galleryImages[index],
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
