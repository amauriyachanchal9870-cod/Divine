import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';

class AddBankAccountCard extends StatelessWidget {
  final VoidCallback onTap;

  const AddBankAccountCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          radius: const Radius.circular(14),
          color: AppTheme.primaryDeepBlue.withValues(alpha: 0.35),
          strokeWidth: 1.2,
          dashPattern: const [6, 4],
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.whiteColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.blueLightBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryDeepBlue.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: AppTheme.primaryDeepBlue,
                  size: 24,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Add New Bank Account',
                style: AppFonts.semiBoldText.copyWith(
                  fontSize: 14,
                  color: AppTheme.primaryDeepBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
