import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Logo tomado de `icon.jpeg`, presentado como insignia redonda.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.navy,
        border: Border.all(color: AppColors.amber, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.amber.withValues(alpha: 0.25),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'icon.jpeg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(
            Icons.terrain,
            color: AppColors.teal,
            size: 44,
          ),
        ),
      ),
    );
  }
}
