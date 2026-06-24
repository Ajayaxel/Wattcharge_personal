import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wattcharge/core/constants/app_colors.dart';

class CustomLoadingIndicator extends StatelessWidget {
  final double radius;
  final Color color;

  const CustomLoadingIndicator({
    super.key,
    this.radius = 12.0,
    this.color = AppColors.secondryColor,
  });

  @override
  Widget build(BuildContext context) {
    // Check if running on iOS (using Cupertino look)
    if (!kIsWeb) {
      try {
        if (Platform.isIOS || Platform.isMacOS) {
          return CupertinoActivityIndicator(
            radius: radius,
            color: color,
          );
        }
      } catch (_) {}
    }

    // Default Material progress indicator
    return Center(
      child: SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: CircularProgressIndicator(
          strokeWidth: 3.0,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }
}
