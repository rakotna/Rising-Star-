import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class Glow {
  final double cx;
  final double cy;
  final Color color;
  final double stop;

  const Glow(this.cx, this.cy, this.color, this.stop);
}

class AppCanvas extends StatelessWidget {
  final List<Glow> glows;
  final Widget child;

  const AppCanvas({super.key, required this.glows, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final shortSide = math.min(width, height);

              return Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-0.574, -0.819),
                        end: Alignment(0.574, 0.819),
                        colors: [
                          AppColors.bgIndigo,
                          AppColors.bgPurple,
                          AppColors.bgMagenta,
                        ],
                        stops: [0, 0.5, 1],
                      ),
                    ),
                  ),
                  for (final glow in glows)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(glow.cx * 2 - 1, glow.cy * 2 - 1),
                          radius: _glowRadius(glow, width, height, shortSide),
                          colors: [
                            glow.color,
                            glow.color.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  child,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  double _glowRadius(Glow glow, double width, double height, double shortSide) {
    final dx = (glow.cx > 0.5 ? glow.cx : 1 - glow.cx) * width;
    final dy = (glow.cy > 0.5 ? glow.cy : 1 - glow.cy) * height;
    return math.sqrt(dx * dx + dy * dy) * glow.stop / shortSide;
  }
}
