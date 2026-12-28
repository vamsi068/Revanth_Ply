import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class GoogleMapEmbed extends StatelessWidget {
  const GoogleMapEmbed({
    super.key,
    required this.embedUrl,
    required this.directionsUrl,
    required this.brandLabel,
    required this.title,
  });

  final String embedUrl;
  final String directionsUrl;
  final String brandLabel;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEDEBE4),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.map_outlined, size: 36, color: AppColors.brandOrange),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
