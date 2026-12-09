import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/withdrawal_request_model.dart';

class WithdrawalFilterTab extends StatelessWidget {
  final WithdrawalFilterTabType tab;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const WithdrawalFilterTab({
    super.key,
    required this.tab,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  Color _inactiveBgColor() {
    switch (tab) {
      case WithdrawalFilterTabType.all:
        return AppTheme.greyBg100;
      case WithdrawalFilterTabType.pending:
        return AppTheme.containeryellow;
      case WithdrawalFilterTabType.approved:
        return AppTheme.greenColor.withValues(alpha: 0.10);
      case WithdrawalFilterTabType.rejected:
        return AppTheme.redTextColor.withValues(alpha: 0.10);
    }
  }

  Color _inactiveFgColor() {
    switch (tab) {
      case WithdrawalFilterTabType.all:
        return AppTheme.secondaryColor;
      case WithdrawalFilterTabType.pending:
        return AppTheme.containertxt;
      case WithdrawalFilterTabType.approved:
        return AppTheme.greenColor;
      case WithdrawalFilterTabType.rejected:
        return AppTheme.redTextColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDeepBlue : _inactiveBgColor(),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '${tab.label} ($count)',
          style: AppFonts.semiBoldText.copyWith(
            fontSize: 12,
            color: isSelected ? Colors.white : _inactiveFgColor(),
          ),
        ),
      ),
    );
  }
}

class WithdrawalFilterTabBar extends StatelessWidget {
  final WithdrawalFilterTabType selectedTab;
  final int Function(WithdrawalFilterTabType tab) countForTab;
  final ValueChanged<WithdrawalFilterTabType> onSelect;

  const WithdrawalFilterTabBar({
    super.key,
    required this.selectedTab,
    required this.countForTab,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: WithdrawalFilterTabType.values.map((tab) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: WithdrawalFilterTab(
              tab: tab,
              count: countForTab(tab),
              isSelected: selectedTab == tab,
              onTap: () => onSelect(tab),
            ),
          );
        }).toList(),
      ),
    );
  }
}
