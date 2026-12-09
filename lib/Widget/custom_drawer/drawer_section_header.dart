import 'package:flutter/material.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';

/// Reusable uppercase section heading for groups inside [CustomProfileDrawer].
class DrawerSectionHeader extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry padding;

  const DrawerSectionHeader({
    super.key,
    required this.title,
    this.padding = const EdgeInsets.fromLTRB(20, 6, 20, 6),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        title.toUpperCase(),
        style: AppFonts.semiBoldText.copyWith(
          fontSize: 11.5,
          letterSpacing: 0.7,
          color: AppTheme.hintTextColor,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
