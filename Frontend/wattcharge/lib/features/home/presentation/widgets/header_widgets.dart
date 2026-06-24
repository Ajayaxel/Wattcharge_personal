import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/constants/app_colors.dart';

class HeaderWidgets extends StatelessWidget {
  const HeaderWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text.rich(
          TextSpan(
            text: 'Good Morning  ',
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textLight,
            ),
            children: [
              TextSpan(
                text: 'Ajay',
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondryColor,
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.secondryColor,
          child: const Icon(Icons.person, color: AppColors.textLight),
        ),
      ],
    );
  }
}
