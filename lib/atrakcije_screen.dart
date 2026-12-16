import 'package:flutter/cupertino.dart'
    show CupertinoButton, showCupertinoModalPopup;
import 'package:flutter/material.dart';
import 'liquid_glass.dart';

class Attraction {
  final String city;
  final String title;
  final String description;
  final String imagePath;
  final String category;
  final bool isFeatured;

  const Attraction({
    required this.city,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.category,
    this.isFeatured = false,
  });
}

class AtrakcijeScreen extends StatefulWidget {
  const AtrakcijeScreen({super.key});

  @override
  State<AtrakcijeScreen> createState() => _AtrakcijeScreenState();
}

class _AtrakcijeScreenState extends State<AtrakcijeScreen> {
  static const Color _iosBlue = Color(0xFF007AFF);
  static const Color _iosGreyBg = Color(0xFFF2F2F7);
  static const Color _iosLabel = Color(0xFF1C1C1E);
  static const Color _iosSecondary = Color(0xFF6E6E73);

  final List<String> _categories = const [
    'Sve',
    'Historija',
    'Priroda',
    'Kultura',
    'Avantura',
  ];

  final List<Attraction> _allAttractions = const [
    Attraction(
      city: 'MOSTAR',
      title: 'Stari most',
      description:
          'Otkrijte kucajuće srce Hercegovine i zakoračite na kamen koji već stoljećima spaja obale, kulture i ljude.',
      imagePath: 'lib/assets/stari_most.jpg',
      category: 'Historija',
      isFeatured: true,
    ),
    Attraction(
      city: 'SARAJEVO',
      title: 'Baščaršija',
      description:
          'Prepoznatljiva drvena fontana u osmanskom stilu, smještena na Središnjem trgu. Legenda kaže: tko se jednom napije vode sa Sebilja, uvijek se vraća u Sarajevo.',
      imagePath: 'lib/assets/images.jpg',
      category: 'Kultura',
    ),
    Attraction(
      city: 'LJUBUŠKI',
      title: 'Vodopad Kravica',
      description:
          'Vodopad Kravica, smješten na rijeci Trebižat u blizini Ljubuškog, prirodni je amfiteatar od sedre koji stvara bajkovit prizor i pruža osvježenje ljeti.',
      imagePath: 'lib/assets/kravica.jpg',
      category: 'Priroda',
    ),
    Attraction(
      city: 'KONJIC',
      title: 'Kanjon Neretve',
      description:
          'Smaragdna rijeka okružena strmim liticama idealna je destinacija za rafting, kajak i nezaboravnu avanturu u netaknutoj prirodi.',
      imagePath: 'lib/assets/stari_most.jpg',
      category: 'Avantura',
    ),
  ];

  int _selectedCategory = 0;
  int _selectedTab = 0;
  bool _showSearch = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final List<Attraction> _history = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(Attraction item) {
    setState(() {
      _history.remove(item);
      _history.insert(0, item);
    });

    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) {
        return Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LiquidGlassSurface(
              borderRadius: 30,
              blurSigma: 30,
              tintOpacity: 0.78,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 210,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(item.imagePath, fit: BoxFit.cover),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: LiquidGlassButton(
                              darkStyle: true,
                              tintColor: Colors.black,
                              tintOpacity: 0.35,
                              padding: const EdgeInsets.all(7),
                              onPressed: () => Navigator.pop(context),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.map_outlined,
                                size: 14,
                                color: _iosSecondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${item.city} · ${item.category}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _iosSecondary,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: _iosLabel,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 15,
                              color: _iosSecondary,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: CupertinoButton(
                              color: _iosBlue,
                              borderRadius: BorderRadius.circular(18),
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                'Zatvori',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: _buildCurrentTab(),
              ),
              Positioned(
                left: 30,
                right: 30,
                bottom: 20,
                child: SafeArea(
                  top: false,
                  child: _buildFloatingLiquidGlassTabBar(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTab() {
    if (_selectedTab == 1) {
      return _buildMapPlaceholder();
    }
    if (_selectedTab == 2) {
      return _buildHistoryTab();
    }
    return _buildDiscoverTab();
  }

  Widget _buildDiscoverTab() {
    final featured = _allAttractions.firstWhere((a) => a.isFeatured);
    final selectedCat = _categories[_selectedCategory];
    final query = _searchQuery.trim().toLowerCase();

    final nearby = _allAttractions.where((a) {
      if (a.isFeatured && selectedCat == 'Sve' && query.isEmpty) {
        return false;
      }
      final matchesCategory =
          selectedCat == 'Sve' || a.category == selectedCat;
      final matchesSearch = query.isEmpty ||
          a.title.toLowerCase().contains(query) ||
          a.city.toLowerCase().contains(query) ||
          a.description.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

    final showFeatured = query.isEmpty &&
        (selectedCat == 'Sve' || featured.category == selectedCat);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 118),
      children: [
        // Top-right Liquid Glass circular search button
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            LiquidGlassButton(
              borderRadius: 999,
              padding: const EdgeInsets.all(11),
              tintOpacity: 0.72,
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchQuery = '';
                    _searchController.clear();
                  }
                });
              },
              child: Icon(
                _showSearch ? Icons.close_rounded : Icons.search_rounded,
                color: _iosLabel,
                size: 22,
              ),
            ),
          ],
        ),

        // Large iOS title
        const Text(
          'Atrakcije',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: _iosLabel,
          ),
        ),

        if (_showSearch) ...[
          const SizedBox(height: 12),
          LiquidGlassSurface(
            borderRadius: 16,
            blurSigma: 20,
            tintColor: _iosGreyBg,
            tintOpacity: 0.72,
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Pretraži atrakcije ili gradove...',
                hintStyle: TextStyle(color: _iosSecondary, fontSize: 15),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: _iosSecondary,
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Liquid Glass segmented category pill bar
        _buildCategoryBar(),

        if (showFeatured) ...[
          const SizedBox(height: 20),
          _buildFeaturedCard(featured),
        ],

        const SizedBox(height: 24),

        Text(
          query.isNotEmpty ? 'Rezultati pretrage' : 'Popularno u blizini',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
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
          ...nearby.map(_buildNearbyCard),
      ],
    );
  }

  Widget _buildCategoryBar() {
    return LiquidGlassSurface(
      borderRadius: 999,
      blurSigma: 18,
      tintColor: _iosGreyBg,
      tintOpacity: 0.78,
      padding: const EdgeInsets.all(4),
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(_categories.length, (index) {
            final isSelected = index == _selectedCategory;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  border: isSelected
                      ? Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 0.8,
                        )
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  _categories[index],
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: _iosLabel,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(Attraction item) {
    return GestureDetector(
      onTap: () => _openDetails(item),
      child: Container(
        height: 245,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                item.imagePath,
                fit: BoxFit.cover,
              ),

              // Bottom dark gradient for text readability
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.42, 1.0],
                  ),
                ),
              ),

              // Top-left Liquid Glass "Izdvojeno" badge
              Positioned(
                top: 14,
                left: 14,
                child: LiquidGlassSurface(
                  darkStyle: true,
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

              // Top-right Liquid Glass info button
              Positioned(
                top: 12,
                right: 12,
                child: LiquidGlassButton(
                  darkStyle: true,
                  borderRadius: 999,
                  tintColor: Colors.black,
                  tintOpacity: 0.28,
                  padding: const EdgeInsets.all(7),
                  onPressed: () => _openDetails(item),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),

              // Bottom text stack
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
                          Icons.map_outlined,
                          size: 13,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          item.city,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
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

  Widget _buildNearbyCard(Attraction item) {
    return GestureDetector(
      onTap: () => _openDetails(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _iosGreyBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                item.imagePath,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.map_outlined,
                        size: 13,
                        color: _iosSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.city,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _iosSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: _iosLabel,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _iosSecondary,
                      height: 1.32,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 118),
      children: [
        const Text(
          'Mapa',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: _iosLabel,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 280,
          decoration: BoxDecoration(
            color: _iosGreyBg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.map_outlined, size: 48, color: _iosBlue),
                SizedBox(height: 10),
                Text(
                  'Bosna i Hercegovina',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: _iosLabel,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Odaberite lokaciju ispod za detalje',
                  style: TextStyle(fontSize: 13, color: _iosSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        ..._allAttractions.map(_buildNearbyCard),
      ],
    );
  }

  Widget _buildHistoryTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 118),
      children: [
        const Text(
          'Historija',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: _iosLabel,
          ),
        ),
        const SizedBox(height: 16),
        if (_history.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _iosGreyBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(Icons.history_rounded, size: 40, color: _iosSecondary),
                SizedBox(height: 10),
                Text(
                  'Još niste otvorili nijednu atrakciju.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: _iosSecondary),
                ),
              ],
            ),
          )
        else
          ..._history.map(_buildNearbyCard),
      ],
    );
  }

  Widget _buildFloatingLiquidGlassTabBar() {
    const items = [
      (
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome,
        label: 'Otkrij',
      ),
      (
        icon: Icons.map_outlined,
        activeIcon: Icons.map_rounded,
        label: 'Mapa',
      ),
      (
        icon: Icons.history_rounded,
        activeIcon: Icons.history_rounded,
        label: 'Historija',
      ),
    ];

    return LiquidGlassSurface(
      borderRadius: 38,
      blurSigma: 28,
      tintColor: Colors.white,
      tintOpacity: 0.56,
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        height: 58,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / items.length;
            return Stack(
              children: [
                // Gliding Liquid Glass droplet pill behind the active tab
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  left: _selectedTab * tabWidth,
                  top: 0,
                  bottom: 0,
                  width: tabWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.85),
                          const Color(0xFFE8F1FF).withValues(alpha: 0.55),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _iosBlue.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),

                // Tab icons & labels
                Row(
                  children: List.generate(items.length, (index) {
                    final isActive = index == _selectedTab;
                    final color = isActive ? _iosBlue : _iosLabel;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _selectedTab = index),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedScale(
                                scale: isActive ? 1.08 : 1.0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  isActive
                                      ? items[index].activeIcon
                                      : items[index].icon,
                                  color: color,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                items[index].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
