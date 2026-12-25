import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A network image with a loading placeholder and an error fallback.
class FoodImage extends StatelessWidget {
  const FoodImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.accentSoft,
      child: url.isEmpty
          ? const _ImagePlaceholder(icon: Icons.restaurant_rounded)
          : Image.network(
              url,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              excludeFromSemantics: true,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const _ImagePlaceholder(icon: Icons.restaurant_rounded),
              errorBuilder: (context, error, stackTrace) =>
                  const _ImagePlaceholder(icon: Icons.no_photography_outlined),
            ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        icon,
        size: 32,
        color: AppColors.accent.withValues(alpha: 0.45),
      ),
    );
  }
}
