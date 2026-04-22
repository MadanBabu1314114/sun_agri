import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF22C55E);
  static const Color primaryDark = Color(0xFF15803D);
  static const Color secondary = Color(0xFF84CC16);
  static const Color accent = Color(0xFFF59E0B);
  
  static const Color blue = Color(0xFF3B82F6);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color indigo = Color(0xFF6366F1);
  static const Color amber = Color(0xFFF59E0B);
  static const Color lime = Color(0xFF84CC16);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color teal = Color(0xFF14B8A6);
  static const Color pink = Color(0xFFEC4899);
  static const Color rose = Color(0xFFF43F5E);
  static const Color orange = Color(0xFFF97316);
  static const Color yellow = Color(0xFFEAB308);
  static const Color red = Color(0xFFEF4444);
}

class AppStyles {
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.1),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
  
  static BoxDecoration featureCardDecoration(Color color) => BoxDecoration(
    color: color.withValues(alpha: 0.1),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: color.withValues(alpha: 0.3)),
  );
  
  static TextStyle headingStyle = const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );
  
  static TextStyle subheadingStyle = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  
  static TextStyle bodyStyle = const TextStyle(
    fontSize: 16,
  );
  
  static TextStyle captionStyle = const TextStyle(
    fontSize: 14,
    color: Colors.grey,
  );
}

String cn(String a, String b) => '$a $b';

class Feature {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final Widget Function(BuildContext context) page;
  
  const Feature({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.page,
  });
}

class FeatureCard extends StatelessWidget {
  final Feature feature;
  final VoidCallback onTap;
  
  const FeatureCard({super.key, required this.feature, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppStyles.featureCardDecoration(feature.color),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: feature.color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(feature.icon, color: feature.color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              feature.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: feature.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}