// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wattcharge/core/constants/app_colors.dart';

class CustomToast {
  static OverlayEntry? _currentOverlay;
  static Timer? _timer;

  CustomToast._();

  /// Displays a floating top-right custom toast alert.
  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
  }) {
    // Dismiss any active toast overlay first
    dismiss();

    final overlayState = Overlay.of(context);

    _currentOverlay = OverlayEntry(
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final safePaddingTop = MediaQuery.of(context).padding.top;

        return Positioned(
          top: safePaddingTop + 16,
          right: screenWidth > 600 ? 24 : 16,
          left: screenWidth > 600 ? null : 16,
          width: screenWidth > 600 ? 320 : null,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isError
                      ? Colors.redAccent.withOpacity(0.4)
                      : AppColors.secondryColor.withOpacity(0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    isError
                        ? Icons.cancel_outlined
                        : Icons.check_circle_outline_rounded,
                    color: isError ? Colors.redAccent : AppColors.secondryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: dismiss,
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textGray,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    overlayState.insert(_currentOverlay!);

    // Automatically dismiss the toast after 3 seconds
    _timer = Timer(const Duration(seconds: 3), () {
      dismiss();
    });
  }

  /// Force dismisses the active toast.
  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    if (_currentOverlay != null) {
      _currentOverlay!.remove();
      _currentOverlay = null;
    }
  }
}
