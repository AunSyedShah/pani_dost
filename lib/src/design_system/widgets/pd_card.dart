import 'package:flutter/material.dart';

import '../tokens/pd_colors.dart';
import '../tokens/pd_radius.dart';
import '../tokens/pd_shadows.dart';
import '../tokens/pd_spacing.dart';

class PDCard extends StatelessWidget {
  const PDCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PDSpacing.lg),
    this.margin,
    this.onTap,
    this.showShadow = true,
    this.borderColor,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool showShadow;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color resolvedBackground =
        backgroundColor ?? (isDark ? PDColors.darkSurface : PDColors.surface);

    final Color resolvedBorder =
        borderColor ?? (isDark ? PDColors.darkBorder : PDColors.border);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: resolvedBackground,
        borderRadius: PDRadius.radiusLg,
        border: Border.all(color: resolvedBorder),
        boxShadow: showShadow ? PDShadows.soft : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: PDRadius.radiusLg,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}