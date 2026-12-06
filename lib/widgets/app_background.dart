import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class AppBackground extends StatelessWidget {
  final bool isDark;

  const AppBackground({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (!isDark) {
      return const ColoredBox(color: AppColors.lightSurface);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF21176D), Color(0xFF17104F), Color(0xFF1B1464)],
            ),
          ),
        ),
        Positioned(
          top: -150,
          right: -120,
          child: _Glow(color: const Color(0x38FF3D8B), size: 360),
        ),
        Positioned(
          top: 220,
          left: -190,
          child: _Glow(color: const Color(0x3019D3F5), size: 390),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;

  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
