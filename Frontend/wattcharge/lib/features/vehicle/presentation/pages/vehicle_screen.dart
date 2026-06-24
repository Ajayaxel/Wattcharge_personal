import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/constants/app_colors.dart';
import 'package:wattcharge/core/widgets/custom_loading_indicator.dart';
import 'package:wattcharge/features/home/presentation/pages/main_navigation_screen.dart';
import 'package:wattcharge/features/home/presentation/pages/car_details_screen.dart';
import '../../model/vehicle_model.dart';
import '../../repo/vehicle_repository.dart';

class VehicleScreen extends StatefulWidget {
  const VehicleScreen({super.key});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  String _selectedBrand = 'BMW';
  String _selectedType = 'SUV'; // Default to SUV as shown active in mockup
  String _searchQuery = '';
  
  List<VehicleModel> _vehicles = [];
  List<Map<String, String>> _brands = [];
  bool _isLoading = false;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    // Fetch initial list of vehicles on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchVehicles();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// Fetches filtered vehicles list from backend database
  Future<void> _fetchVehicles() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repository = context.read<VehicleRepository>();
      
      // Fetch brands list dynamically from backend if not already loaded
      if (_brands.isEmpty) {
        final fetchedBrands = await repository.getBrands();
        _brands = fetchedBrands;
        if (_brands.isNotEmpty && !_brands.any((b) => b['name']?.toLowerCase() == _selectedBrand.toLowerCase())) {
          _selectedBrand = _brands.first['name'] ?? '';
        }
      }

      final list = await repository.getVehicles(
        brand: _selectedBrand,
        type: _selectedType,
        search: _searchQuery,
      );
      
      if (mounted) {
        setState(() {
          _vehicles = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Centered Title Header with Navigation option
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Spacer to balance the right icon
                  const SizedBox(width: 40),
                  Expanded(
                    child: Text(
                      'Select your vehicle',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                  // Dashboard Navigation Button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const MainNavigationScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                          width: 1.0,
                        ),
                      ),
                      child: const Icon(
                        Icons.dashboard_rounded,
                        color: AppColors.secondryColor,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Search Vehicles Input Bar with Debouncer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                    width: 1.0,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    // Cancel prior timer and trigger debounce fetching
                    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
                    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
                      _fetchVehicles();
                    });
                  },
                  style: GoogleFonts.manrope(
                    color: AppColors.textLight,
                    fontSize: 15,
                  ),
                  cursorColor: AppColors.secondryColor,
                  decoration: InputDecoration(
                    hintText: 'Search Vehicles',
                    hintStyle: GoogleFonts.manrope(
                      color: AppColors.textGray,
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textGray,
                      size: 22,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 3. Brands Section Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Brands',
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _brands.length,
                itemBuilder: (context, index) {
                  final brand = _brands[index];
                  final brandName = brand['name']!;
                  final logoUrl = brand['logoUrl']!;
                  final isSelected = _selectedBrand == brandName;

                  return Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: GestureDetector(
                      onTap: () {
                        if (_selectedBrand == brandName) return;
                        setState(() {
                          _selectedBrand = brandName;
                        });
                        _fetchVehicles();
                      },
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? AppColors.secondryColor.withValues(alpha: 0.12)
                                  : AppColors.cardBg,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.secondryColor
                                    : Colors.white.withValues(alpha: 0.08),
                                width: 2.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.secondryColor.withValues(alpha: 0.25),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: ClipOval(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.network(
                                  logoUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Text(
                                        brandName[0],
                                        style: GoogleFonts.manrope(
                                          color: isSelected ? AppColors.secondryColor : AppColors.textLight,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            brandName,
                            style: GoogleFonts.manrope(
                              fontSize: 12.5,
                              color: isSelected ? AppColors.secondryColor : AppColors.textGray,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // 5. Vehicles Section Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Vehicles',
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 6. Category Selection Chips: Sedan / SUV
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildCategoryChip('Sedan', Icons.directions_car_filled_rounded),
                  const SizedBox(width: 12),
                  _buildCategoryChip('SUV', Icons.airport_shuttle_rounded),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 7. Dynamic List Area (Load, Error, Empty, Card List)
            Expanded(
              child: _buildVehiclesContainer(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesContainer() {
    if (_isLoading) {
      return const Center(child: CustomLoadingIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 52,
              ),
              const SizedBox(height: 14),
              Text(
                'Failed to fetch vehicles list',
                style: GoogleFonts.manrope(
                  color: AppColors.textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: AppColors.textGray,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _fetchVehicles,
                icon: const Icon(Icons.refresh_rounded, color: AppColors.primaryColor),
                label: Text(
                  'Retry',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_vehicles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.directions_car_filled_outlined,
              color: AppColors.textGray,
              size: 54,
            ),
            const SizedBox(height: 12),
            Text(
              'No vehicles matching criteria',
              style: GoogleFonts.manrope(
                color: AppColors.textGray,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: ListView.builder(
        key: ValueKey('list_${_selectedBrand}_${_selectedType}_$_searchQuery'),
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: _vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = _vehicles[index];
          return _buildHorizontalVehicleCard(context, vehicle);
        },
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData iconData) {
    final isSelected = _selectedType.toLowerCase() == label.toLowerCase();
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedType = ''; // Deselect to show both
          } else {
            _selectedType = label;
          }
        });
        _fetchVehicles();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.secondryColor 
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected 
                ? AppColors.secondryColor 
                : Colors.white.withValues(alpha: 0.08),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.secondryColor.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              iconData,
              color: isSelected ? AppColors.primaryColor : AppColors.textGray,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primaryColor : AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalVehicleCard(BuildContext context, VehicleModel vehicle) {
    final nameParts = vehicle.modelName.split(' ');
    final modelFirstLine = nameParts.isNotEmpty ? nameParts[0] : '';
    final modelSecondLine = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const CarDetailsScreen(),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 135,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1.0,
          ),
        ),
        child: Row(
          children: [
            // Left Column: Bold model title
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      modelSecondLine.isNotEmpty 
                          ? '$modelFirstLine\n$modelSecondLine' 
                          : modelFirstLine,
                      style: GoogleFonts.manrope(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textLight,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Right Container: High-quality transparent car image
            Expanded(
              flex: 5,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: Container(
                  height: double.infinity,
                  padding: const EdgeInsets.all(8),
                  child: Hero(
                    tag: 'vehicle_image_${vehicle.id}',
                    child: Image.network(
                      vehicle.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: AppColors.textGray.withValues(alpha: 0.5),
                            size: 40,
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondryColor),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
