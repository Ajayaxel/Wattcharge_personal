import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/constants/app_colors.dart';
import 'package:wattcharge/features/home/presentation/pages/home_screen.dart';
import 'package:wattcharge/features/service/presentation/service_screen.dart';
import 'package:wattcharge/features/profile/presentation/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    ServiceScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final hasNotch = bottomPadding > 0;
    final navBarHeight = hasNotch ? 76.0 : 58.0;

    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        height: navBarHeight,
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(top: BorderSide(color: Colors.white10, width: 1.0)),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: hasNotch ? 12.0 : 0.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildNavItem(
                0,
                Icons.home_outlined,
                Icons.home_rounded,
                'Home',
              ),
              _buildNavItem(
                1,
                Icons.bolt_outlined,
                Icons.bolt_rounded,
                'Services',
              ),
              _buildNavItem(
                2,
                Icons.person_outline_rounded,
                Icons.person_rounded,
                'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData outlineIcon,
    IconData solidIcon,
    String label,
  ) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.secondryColor : AppColors.textGray;
    final icon = isSelected ? solidIcon : outlineIcon;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 3),
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
