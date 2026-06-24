import 'package:flutter/material.dart';
import 'package:wattcharge/core/constants/app_colors.dart';

class TechRow extends StatelessWidget {
  const TechRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.cardBg,
            ),
            height: 130,
            child: Row(),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.cardBg,
            ),
            height: 130,
          ),
        ),
      ],
    );
  }
}
