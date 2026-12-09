import 'package:flutter/material.dart';
import '../../Utilities/app_theme.dart';

/// Subtle section divider used between drawer navigation groups.
class DrawerDivider extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const DrawerDivider({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      height: 1,
      color: AppTheme.fieldBorderColor.withValues(alpha: 0.75),
    );
  }
}
