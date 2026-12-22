import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import '../liquid_glass.dart';
import '../models/attraction.dart';
import '../widgets/attraction_card.dart';

/// Screen 1 (`Atrakcije`) matching the iOS 27 Liquid Glass reference design.
class DiscoverScreen extends StatefulWidget {
  final List<Attraction> attractions;
  final ValueChanged<Attraction> onOpenAttraction;

  const DiscoverScreen({
    super.key,
    required this.attractions,
    required this.onOpenAttraction,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const Color _iosLabel = Color(0xFF1C1C1E);
  static const Color _iosSecondary = Color(0xFF6E6E73);
  static const Color _iosGreyBg = Color(0xFFF2F2F7);

  int _selectedCategory = 0;
  bool _showSearch = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
      if (!_showSearch) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final featured = widget.attractions.firstWhere(
      (a) => a.isFeatured,
      orElse: () => widget.attractions.first,
    );
    final selectedCat = kAttractionCategories[_selectedCategory];
    final query = _searchQuery.trim().toLowerCase();

    final showFeatured = query.isEmpty &&
        (selectedCat == 'Sve' || featured.category == selectedCat);

    final nearby = widget.attractions.where((a) {
      if (showFeatured && a.id == featured.id) {
        return false;
      }
      final matchesCategory =
          selectedCat == 'Sve' || a.category == selectedCat;
      final matchesSearch = query.isEmpty ||
          a.title.toLowerCase().contains(query) ||
          a.city.toLowerCase().contains(query) ||
          a.shortDescription.toLowerCase().contains(query) ||
          a.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 118),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                LiquidGlassIconButton(
                  icon: _showSearch
                      ? CupertinoIcons.xmark
                      : CupertinoIcons.search,
                  sfSymbol: _showSearch ? 'xmark' : 'magnifyingglass',
                  iconSize: 19,
                  tooltip: _showSearch ? 'Zatvori pretragu' : 'Pretraži',
                  onPressed: _toggleSearch,
                ),
              ],
            ),
            const Text(
              'Atrakcije',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.7,
                height: 1.1,
                color: _iosLabel,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: _showSearch
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: LiquidGlassSurface(
                        borderRadius: 18,
                        blurSigma: 22,
                        tintColor: _iosGreyBg,
                        tintOpacity: 0.78,
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          decoration: const InputDecoration(
                            hintText: 'Pretraži atrakcije ili gradove...',
                            hintStyle:
                                TextStyle(color: _iosSecondary, fontSize: 15),
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              color: _iosSecondary,
                              size: 18,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),
            LiquidGlassSegmentedControl(
              labels: kAttractionCategories,
              selectedIndex: _selectedCategory,
              onChanged: (index) => setState(() => _selectedCategory = index),
            ),
            if (showFeatured) ...[
              const SizedBox(height: 18),
              _FeaturedAttractionCard(
                attraction: featured,
                onTap: () => widget.onOpenAttraction(featured),
              ),
            ],
            const SizedBox(height: 22),
            Text(
              query.isNotEmpty ? 'Rezultati pretrage' : 'Popularno u blizini',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
                color: _iosLabel,
              ),
            ),
            const SizedBox(height: 12),
            if (nearby.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _iosGreyBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Nema pronađenih atrakcija za ovaj filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _iosSecondary, fontSize: 14),
                ),
              )
            else
              ...nearby.map(
                (item) => AttractionListCard(
                  attraction: item,
                  onTap: () => widget.onOpenAttraction(item),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedAttractionCard extends StatelessWidget {
  final Attraction attraction;
  final VoidCallback onTap;

  const _FeaturedAttractionCard({
    required this.attraction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 248,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                attraction.imagePath,
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.08),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.80),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: LiquidGlassSurface(
                  darkStyle: true,
                  clearStyle: true,
                  borderRadius: 999,
                  blurSigma: 18,
                  tintColor: Colors.black,
                  tintOpacity: 0.30,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 6,
                  ),
                  shadows: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  child: const Text(
                    'Izdvojeno',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: LiquidGlassIconButton(
                  icon: CupertinoIcons.info,
                  sfSymbol: 'info',
                  iconSize: 17,
                  size: 32,
                  iconColor: Colors.white,
                  tintColor: Colors.black,
                  tintOpacity: 0.30,
                  darkStyle: true,
                  tooltip: 'Detalji atrakcije',
                  onPressed: onTap,
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.map,
                          size: 13,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          attraction.city,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      attraction.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      attraction.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.90),
                        fontSize: 12.8,
                        height: 1.32,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
