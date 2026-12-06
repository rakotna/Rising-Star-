import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'glass.dart';

class GradientButton extends StatelessWidget {
  final VoidCallback onTap;
  final double height;
  final EdgeInsetsGeometry padding;
  final Widget child;
  final bool shadow;
  final double pressScale;

  const GradientButton({
    super.key,
    required this.onTap,
    required this.child,
    this.height = 60,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
    this.shadow = true,
    this.pressScale = 0.98,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: pressScale,
      child: Container(
        height: height,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppColors.buttonGradient,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: shadow
              ? const [
                  BoxShadow(
                    color: Color(0x597B4DFF),
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ]
              : null,
        ),
        child: child,
      ),
    );
  }
}

class BrandGradientText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const BrandGradientText(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => AppColors.brandGradient.createShader(bounds),
      child: Text(text, style: style),
    );
  }
}
