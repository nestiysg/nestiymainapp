import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// "ITEM DETAILS" / "AMOUNT" column labels above the items list.
class FinanceItemsListHeader extends StatelessWidget {
  const FinanceItemsListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'ITEM DETAILS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppTheme.greyColor,
            ),
          ),
          Text(
            'AMOUNT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppTheme.greyColor,
            ),
          ),
        ],
      ),
    );
  }
}
