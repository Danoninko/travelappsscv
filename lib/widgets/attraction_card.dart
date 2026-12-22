import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import '../models/attraction.dart';

/// Clean rounded `#F2F2F7` list card matching Screens 1 and 6 of the reference
/// layout, preserving high legibility against Liquid Glass chrome overlays.
class AttractionListCard extends StatelessWidget {
  final Attraction attraction;
  final VoidCallback onTap;

  const AttractionListCard({
    super.key,
    required this.attraction,
    required this.onTap,
  });

  static const Color _cardBg = Color(0xFFF2F2F7);
  static const Color _label = Color(0xFF1C1C1E);
  static const Color _secondary = Color(0xFF6E6E73);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    attraction.imagePath,
                    width: 88,
                    height: 88,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            CupertinoIcons.map,
                            size: 12,
                            color: _secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            attraction.city,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: _secondary,
                              letterSpacing: 0.45,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        attraction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                          color: _label,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        attraction.shortDescription,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _secondary,
                          height: 1.3,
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
  }
}
