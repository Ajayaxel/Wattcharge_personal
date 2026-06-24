import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/constants/app_colors.dart';
import 'package:wattcharge/features/home/presentation/widgets/header_widgets.dart';

class ServiceScreen extends StatelessWidget {
  const ServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderWidgets(),
              SizedBox(height: 16),
              SearchBar(),
              SizedBox(height: 16),
              Text(
                'Select a service to proceed',
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textGray,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.1,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _ServiceGridCard(
                      icon: Icons.battery_alert_rounded,
                      iconColor: AppColors.secondryColor,
                      label: 'Emergency',
                      title: 'Low Battery',
                      imagePath: 'images/services/low_battery.png',
                      onTap: () {},
                    ),
                    _ServiceGridCard(
                      icon: Icons.ev_station_rounded,
                      iconColor: AppColors.secondryColor,
                      label: 'Charging',
                      title: 'Charging Station',
                      imagePath: 'images/services/charging_station.png',
                      onTap: () {},
                    ),
                    _ServiceGridCard(
                      icon: Icons.build_circle_rounded,
                      iconColor: AppColors.secondryColor,
                      label: 'Mechanical',
                      title: 'Mechanical Issue',
                      imagePath: 'images/services/mechanical_issue.png',
                      onTap: () {},
                    ),
                    _ServiceGridCard(
                      icon: Icons.tire_repair_rounded,
                      iconColor: AppColors.secondryColor,
                      label: 'Tyre Issue',
                      title: 'Flat Tyre',
                      imagePath: 'images/services/flat_tyre.png',
                      onTap: () {},
                    ),
                    _ServiceGridCard(
                      icon: Icons.local_shipping_rounded,
                      iconColor: AppColors.secondryColor,
                      label: 'Rescue / Tow',
                      title: 'Tow / Pickup Required',
                      imagePath: 'images/services/tow_pickup.png',
                      onTap: () {},
                    ),
                    _ServiceGridCard(
                      icon: Icons.more_horiz_rounded,
                      iconColor: AppColors.secondryColor,
                      label: 'Support',
                      title: 'Other',
                      imagePath: 'images/services/other_service.png',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchBar extends StatelessWidget {
  const SearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: TextField(
        // The text style for what the user types
        style: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.white, // Adjust typed text color as needed
        ),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: 'Search Services',
          hintStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textGray,
          ),
          prefixIcon: Icon(Icons.search, color: AppColors.textGray, size: 20),
          // Remove all default borders from the TextField
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          isDense: true,
          // Adjust padding to ensure it centers vertically in the 42px height
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _ServiceGridCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String title;
  final String imagePath;
  final VoidCallback onTap;

  const _ServiceGridCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: iconColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGray,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.center,
                  child: Image.asset(
                    imagePath,
                    height: 72,
                    fit: BoxFit.contain,
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
