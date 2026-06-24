import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/constants/app_colors.dart';
import 'package:wattcharge/core/widgets/custom_button.dart';
import 'package:wattcharge/features/auth/presentation/bloc/auth_bloc.dart';

class AddressTypeChip {
  final String label;
  final IconData icon;

  AddressTypeChip({required this.label, required this.icon});
}

class AddressDetailsScreen extends StatefulWidget {
  final String initialAddress;
  final double latitude;
  final double longitude;

  const AddressDetailsScreen({
    super.key,
    required this.initialAddress,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<AddressDetailsScreen> createState() => _AddressDetailsScreenState();
}

class _AddressDetailsScreenState extends State<AddressDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _addressController;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();
  final TextEditingController _parkingFloorController = TextEditingController();
  final TextEditingController _parkingNumberController =
      TextEditingController();

  String _selectedType = 'Home';

  final List<AddressTypeChip> _addressTypes = [
    AddressTypeChip(label: 'Home', icon: Icons.home_rounded),
    AddressTypeChip(label: 'Office', icon: Icons.work_rounded),
    AddressTypeChip(label: 'Others', icon: Icons.person_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    _landmarkController.dispose();
    _parkingFloorController.dispose();
    _parkingNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation row with back and close button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textLight,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Address details',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textLight,
                      size: 24,
                    ),
                    onPressed: () {
                      // Navigate back to the Locations Screen, canceling adding process
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white10, height: 1),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select address type',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGray,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Horizontal Chips List
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          children: [
                            // Selection Chips
                            ..._addressTypes.map((type) {
                              final isSelected = _selectedType == type.label;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedType = type.label;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.secondryColor.withValues(
                                            alpha: 0.15,
                                          )
                                        : AppColors.cardBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.secondryColor
                                          : Colors.white10,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        type.icon,
                                        color: isSelected
                                            ? AppColors.secondryColor
                                            : AppColors.textGray,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        type.label,
                                        style: GoogleFonts.manrope(
                                          color: isSelected
                                              ? AppColors.secondryColor
                                              : AppColors.textLight,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),

                            // Plus Add Chip
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Receiver's Name Field
                      Text(
                        'Receiver\'s name *',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGray,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter receiver\'s name';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: 'e.g. Ajay',
                          hintStyle: GoogleFonts.manrope(
                            color: Colors.white24,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: AppColors.cardBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.secondryColor,
                              width: 1.2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.white10,
                              width: 1.2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.2,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Complete Address Field
                      Text(
                        'Complete address *',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGray,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter complete address';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: 'Enter full address details',
                          hintStyle: GoogleFonts.manrope(
                            color: Colors.white24,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: AppColors.cardBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.secondryColor,
                              width: 1.2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.white10,
                              width: 1.2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.2,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Nearby Landmark Field
                      Text(
                        'Nearby Landmark (optional)',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGray,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _landmarkController,
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'e.g. Opposite Park / Near Metro Station',
                          hintStyle: GoogleFonts.manrope(
                            color: Colors.white24,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: AppColors.cardBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.secondryColor,
                              width: 1.2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.white10,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Parking Floor and Spot Fields (Row)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Parking Floor',
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textGray,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _parkingFloorController,
                                  style: GoogleFonts.manrope(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. B1, Ground',
                                    hintStyle: GoogleFonts.manrope(
                                      color: Colors.white24,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: AppColors.cardBg,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: AppColors.secondryColor,
                                        width: 1.2,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Colors.white10,
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Parking Spot/No.',
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textGray,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _parkingNumberController,
                                  style: GoogleFonts.manrope(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. A-12',
                                    hintStyle: GoogleFonts.manrope(
                                      color: Colors.white24,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: AppColors.cardBg,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: AppColors.secondryColor,
                                        width: 1.2,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Colors.white10,
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Save Address Button
                      CustomButton(
                        text: 'Save address',
                        backgroundColor: AppColors.secondryColor,
                        foregroundColor: AppColors.primaryColor,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            String userPhone = '+91 955 523 8994'; // default fallback
                            final authState = context.read<AuthBloc>().state;
                            if (authState is AuthAuthenticated) {
                              userPhone = authState.user.phoneNumber;
                            }
                            final result = {
                              'title': _selectedType,
                              'address': _addressController.text.trim(),
                              'landmark': _landmarkController.text.trim(),
                              'receiver': _nameController.text.trim(),
                              'parkingFloor': _parkingFloorController.text.trim(),
                              'parkingNumber': _parkingNumberController.text.trim(),
                              'phone': userPhone,
                              'latitude': widget.latitude,
                              'longitude': widget.longitude,
                            };
                            Navigator.pop(context, result);
                          }
                        },
                      ),
                    ],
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
