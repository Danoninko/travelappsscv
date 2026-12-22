import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import '../liquid_glass.dart';
import '../models/attraction.dart';

/// Screen 2 (`Stari most, Mostar`) rendered inside the nested tab Navigator so
/// the floating Liquid Glass Tab Bar stays visible at the bottom.
class AttractionDetailScreen extends StatelessWidget {
  final Attraction attraction;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final ValueChanged<Attraction> onShowOnMap;

  const AttractionDetailScreen({
    super.key,
    required this.attraction,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onShowOnMap,
  });

  static const Color _iosBlue = Color(0xFF007AFF);
  static const Color _iosLabel = Color(0xFF1C1C1E);
  static const Color _iosSecondary = Color(0xFF6E6E73);
  static const Color _bentoBg = Color(0xFFF2F2F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 118),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LiquidGlassIconButton(
                    icon: CupertinoIcons.chevron_back,
                    sfSymbol: 'chevron.left',
                    iconSize: 19,
                    tooltip: 'Nazad',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  LiquidGlassIconButton(
                    icon: CupertinoIcons.search,
                    sfSymbol: 'magnifyingglass',
                    iconSize: 19,
                    tooltip: 'Pretraži',
                    onPressed: () => Navigator.of(context).popUntil(
                      (route) => route.isFirst,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                attraction.fullTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  height: 1.15,
                  color: _iosLabel,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 245,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    attraction.imagePath,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: 12,
                    right: 14,
                    child: LiquidGlassIconButton(
                      icon: isSaved
                          ? CupertinoIcons.bookmark_fill
                          : CupertinoIcons.bookmark,
                      sfSymbol: isSaved ? 'bookmark.fill' : 'bookmark',
                      iconSize: 18,
                      size: 38,
                      iconColor: isSaved ? const Color(0xFFFFD60A) : Colors.white,
                      tintColor: Colors.black,
                      tintOpacity: 0.34,
                      darkStyle: true,
                      tooltip: isSaved ? 'Ukloni iz zabilježenih' : 'Zabilježi',
                      onPressed: onToggleSaved,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.map,
                        size: 13,
                        color: _iosSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        attraction.typeLabel,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _iosSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    attraction.fullDescription,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.45,
                      color: _iosLabel,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _BentoInfoTile(
                          icon: CupertinoIcons.location_solid,
                          label: 'Lokacija / Adresa',
                          value: attraction.address,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: _BentoInfoTile(
                          label: 'Udaljenost',
                          value: attraction.distanceLabel,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: _bentoBg,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Zaštita baštine',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: _iosSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                attraction.heritage,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: _iosLabel,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.workspace_premium_outlined,
                          size: 24,
                          color: _iosLabel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: LiquidGlassButton(
                      label: 'Prikaži na mapi',
                      sfSymbol: 'map.fill',
                      prominent: true,
                      width: 230,
                      height: 50,
                      tintColor: _iosBlue,
                      tintOpacity: 0.90,
                      darkStyle: true,
                      borderRadius: 999,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 14,
                      ),
                      shadows: [
                        BoxShadow(
                          color: _iosBlue.withValues(alpha: 0.30),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      onPressed: () => onShowOnMap(attraction),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.map_fill,
                            size: 17,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Prikaži na mapi',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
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
}

class _BentoInfoTile extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;

  const _BentoInfoTile({
    this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: const Color(0xFF8E8E93)),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6E6E73),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1C1C1E),
            ),
          ),
        ],
      ),
    );
  }
}
