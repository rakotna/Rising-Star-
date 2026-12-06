import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final Color fill;
  final Color border;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;

  const Glass({
    super.key,
    required this.child,
    this.radius = 9999,
    this.blur = 18,
    this.fill = AppColors.glassFill,
    this.border = AppColors.glassBorder,
    this.padding,
    this.width,
    this.height,
    this.shadows,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    Widget content = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: borderRadius,
            border: Border.all(color: border),
          ),
          child: child,
        ),
      ),
    );

    if (shadows != null) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: shadows,
        ),
        child: content,
      );
    }

    return onTap == null
        ? content
        : Pressable(onTap: onTap!, child: content);
  }
}

class Pressable extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;
  final double scale;

  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.scale = 0.95,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
