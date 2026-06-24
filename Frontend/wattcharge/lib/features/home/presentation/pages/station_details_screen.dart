import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/constants/app_colors.dart';

class StationDetailsScreen extends StatelessWidget {
  const StationDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                
                // Top Station Display Card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Charging Station Hero Image with Back Button Overlay
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                            child: Image.asset(
                              "images/home/tesla_station.png",
                              height: 220,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Station description
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Ratings & Plug Count
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: List.generate(5, (index) {
                                    final isActive = index < 4;
                                    return Icon(
                                      Icons.star_rounded,
                                      color: isActive ? AppColors.secondryColor : AppColors.textGray,
                                      size: 20,
                                    );
                                  }),
                                ),
                                Text.rich(
                                  TextSpan(
                                    text: r'$60',
                                    style: GoogleFonts.manrope(
                                      color: AppColors.secondryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '/100v  •  ',
                                        style: GoogleFonts.manrope(
                                          color: AppColors.textGray,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '8/10 plug',
                                        style: GoogleFonts.manrope(
                                          color: AppColors.secondryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            // Station Title
                            Text(
                              'Tesla Station',
                              style: GoogleFonts.manrope(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            
                            // Location Address & Phone Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Hanover St. 24',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    color: AppColors.textGray,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.phone_rounded,
                                      color: AppColors.secondryColor,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '+1-701-802-0741',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
                                        color: AppColors.secondryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Port Type Specifications Card
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              'Port Type',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: AppColors.textGray,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Station',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: AppColors.textGray,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            'Price/Min',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              color: AppColors.textGray,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 24), // Offset for chevron align
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 24),
                      
                      // 1. Type 1 Row
                      _buildPortRow(
                        icon: Icons.electric_car_rounded,
                        title: 'Type 1',
                        activeDots: 2,
                        totalDots: 3,
                        priceText: 'Free',
                      ),
                      const Divider(color: Colors.white10, height: 24),
                      
                      // 2. CHAdeMO Row
                      _buildPortRow(
                        icon: Icons.power_rounded,
                        title: 'CHAdeMO',
                        activeDots: 4,
                        totalDots: 4,
                        priceText: r'$0.12',
                      ),
                      const Divider(color: Colors.white10, height: 24),
                      
                      // 3. Tesla Row
                      _buildPortRow(
                        icon: Icons.flash_on_rounded,
                        title: 'Tesla',
                        activeDots: 2,
                        totalDots: 3,
                        priceText: r'$0.12',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Bottom Map Navigation Route Card
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                      width: 1.0,
                    ),
                    image: const DecorationImage(
                      image: AssetImage("images/home/mapimage.png"),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.navigation_rounded,
                            color: AppColors.secondryColor,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Navigate to Station',
                            style: GoogleFonts.manrope(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortRow({
    required IconData icon,
    required String title,
    required int activeDots,
    required int totalDots,
    required String priceText,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Title & Icon
        Expanded(
          flex: 3,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.textLight, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.manrope(
                    color: AppColors.textLight,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        
        // Station Availability Dots
        Expanded(
          flex: 2,
          child: Row(
            children: List.generate(totalDots, (index) {
              final isActive = index < activeDots;
              return Container(
                margin: const EdgeInsets.only(right: 4),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.secondryColor : Colors.white24,
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
        ),
        
        // Price Tag
        Text(
          priceText,
          style: GoogleFonts.manrope(
            color: AppColors.secondryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        
        // Action Chevron
        const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textGray,
          size: 20,
        ),
      ],
    );
  }
}
