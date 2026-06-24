import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:wattcharge/core/constants/app_colors.dart';
import 'package:wattcharge/features/profile/presentation/location/address_details_screen.dart';

class MockPlace {
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String? placeId;

  MockPlace({
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.placeId,
  });
}

class AddAddressMapScreen extends StatefulWidget {
  const AddAddressMapScreen({super.key});

  @override
  State<AddAddressMapScreen> createState() => _AddAddressMapScreenState();
}

class _AddAddressMapScreenState extends State<AddAddressMapScreen> {
  GoogleMapController? _mapController;
  LatLng _currentLatLng = const LatLng(28.4595, 77.0266); // Default: Gurugram
  bool _isLoadingLocation = true;
  String _selectedPlaceName = 'Jiva, Sector 21B';
  String _selectedPlaceAddress =
      'Jiva sector 21B, Block B, Industrial area faridabad NIT - 121001';

  final TextEditingController _searchController = TextEditingController();
  List<MockPlace> _searchResults = [];
  bool _isSearching = false;

  final Dio _dio = Dio();
  CancelToken? _searchCancelToken;

  @override
  void dispose() {
    _searchController.dispose();
    _searchCancelToken?.cancel();
    super.dispose();
  }

  // Custom Dark Map Theme matching AppColors
  final String _darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#0F1218"
        }
      ]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#FFFFFF"
        }
      ]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [
        {
          "color": "#0F1218"
        }
      ]
    },
    {
      "featureType": "administrative",
      "elementType": "geometry.stroke",
      "stylers": [
        {
          "color": "#38C9AD"
        },
        {
          "weight": 0.5
        }
      ]
    },
    {
      "featureType": "administrative.land_parcel",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#979797"
        }
      ]
    },
    {
      "featureType": "landscape",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#08090C"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#0F1218"
        }
      ]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#38C9AD"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#1A1F29"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "geometry.stroke",
      "stylers": [
        {
          "color": "#0F1218"
        }
      ]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#979797"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#212836"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry.stroke",
      "stylers": [
        {
          "color": "#0F1218"
        }
      ]
    },
    {
      "featureType": "road.highway",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#FFFFFF"
        }
      ]
    },
    {
      "featureType": "transit",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#1A1F29"
        }
      ]
    },
    {
      "featureType": "transit.station",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#38C9AD"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#070E1B"
        }
      ]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.fill",
      "stylers": [
        {
          "color": "#38C9AD"
        }
      ]
    }
  ]
  ''';

  // Mock locations for local search
  final List<MockPlace> _mockPlaces = [
    MockPlace(
      name: 'Jiva, Sector 21B',
      description:
          'Jiva sector 21B, Block B, Industrial area faridabad NIT - 121001',
      latitude: 28.3847,
      longitude: 77.2982,
    ),
    MockPlace(
      name: 'Wellington Estate',
      description:
          'W3-092, Wellington Estate, DLF Phase 5, Gurugram, Haryana - 122009',
      latitude: 28.4595,
      longitude: 77.0984,
    ),
    MockPlace(
      name: 'Global Foyer Mall',
      description:
          'Global Foyer Mall, Golf Course Road, Sector 43, Gurugram - 122002',
      latitude: 28.4619,
      longitude: 77.0970,
    ),
    MockPlace(
      name: 'Cyber Hub',
      description: 'DLF Cyber City, Phase 3, Sector 24, Gurugram - 122002',
      latitude: 28.4950,
      longitude: 77.0878,
    ),
    MockPlace(
      name: 'Sector 15 Noida',
      description: 'Block B, Sector 15, Noida, Uttar Pradesh - 201301',
      latitude: 28.5830,
      longitude: 77.3120,
    ),
    MockPlace(
      name: 'DLF Phase 5 Club',
      description: 'Club Drive, DLF Phase 5, Sector 53, Gurugram - 122011',
      latitude: 28.4485,
      longitude: 77.0991,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setFallbackLocation(
          'Location services are disabled. Using default location.',
        );
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setFallbackLocation(
            'Location permissions are denied. Using default location.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setFallbackLocation('Location permissions are permanently denied.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );

      setState(() {
        _currentLatLng = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
        // Mock current location text
        _selectedPlaceName = 'Current Location';
        _selectedPlaceAddress =
            '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)} (Approximate GPS address)';
      });

      _animateToLatLng(_currentLatLng);
    } catch (e) {
      _setFallbackLocation('Error fetching location: $e. Using default.');
    }
  }

  void _setFallbackLocation(String message) {
    debugPrint(message);
    setState(() {
      _isLoadingLocation = false;
    });
    // Center map to Wellington Estate Gurugram coordinates
    _currentLatLng = const LatLng(28.4595, 77.0984);
    _selectedPlaceName = 'Wellington Estate';
    _selectedPlaceAddress =
        'W3-092, Wellington Estate, DLF Phase 5, Gurugram, Haryana - 122009';
    _animateToLatLng(_currentLatLng);
  }

  void _animateToLatLng(LatLng target) {
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: 15.5),
        ),
      );
    }
  }

  void _handleSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    _searchCancelToken?.cancel();
    _searchCancelToken = CancelToken();

    setState(() {
      _isSearching = true;
    });

    try {
      final response = await _dio.get(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json',
        queryParameters: {
          'input': query,
          'key': 'AIzaSyCyWXFiBQAQ6qBpb3Mq_YKta4Y_dI5c4X0',
        },
        cancelToken: _searchCancelToken,
      );

      if (response.data != null && response.data['status'] == 'OK') {
        final predictions = response.data['predictions'] as List;
        final results = predictions.map((pred) {
          final name =
              pred['structured_formatting']?['main_text'] as String? ??
              pred['description'] as String;
          final description = pred['description'] as String;
          final placeId = pred['place_id'] as String;

          return MockPlace(
            name: name,
            description: description,
            latitude: 0,
            longitude: 0,
            placeId: placeId,
          );
        }).toList();

        if (mounted) {
          setState(() {
            _searchResults = results;
          });
        }
        return;
      }
    } catch (e) {
      debugPrint('Error searching places: $e');
    }

    // Fallback to local mock places if API fails or returns no results
    final localResults = _mockPlaces.where((place) {
      final nameMatches = place.name.toLowerCase().contains(
        query.toLowerCase(),
      );
      final descMatches = place.description.toLowerCase().contains(
        query.toLowerCase(),
      );
      return nameMatches || descMatches;
    }).toList();

    if (mounted) {
      setState(() {
        _searchResults = localResults;
      });
    }
  }

  void _selectSearchResult(MockPlace place) async {
    LatLng targetLatLng = LatLng(place.latitude, place.longitude);

    if (place.placeId != null && place.latitude == 0 && place.longitude == 0) {
      try {
        final response = await _dio.get(
          'https://maps.googleapis.com/maps/api/place/details/json',
          queryParameters: {
            'place_id': place.placeId,
            'fields': 'geometry',
            'key': 'AIzaSyCyWXFiBQAQ6qBpb3Mq_YKta4Y_dI5c4X0',
          },
        );

        if (response.data != null && response.data['status'] == 'OK') {
          final location = response.data['result']?['geometry']?['location'];
          if (location != null) {
            final lat = location['lat'] as double;
            final lng = location['lng'] as double;
            targetLatLng = LatLng(lat, lng);
          }
        }
      } catch (e) {
        debugPrint('Error getting place details: $e');
      }
    }

    setState(() {
      _currentLatLng = targetLatLng;
      _selectedPlaceName = place.name;
      _selectedPlaceAddress = place.description;
      _searchResults = [];
      _isSearching = false;
      _searchController.text = place.name;
    });

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    _animateToLatLng(targetLatLng);
  }

  void _onCameraMove(CameraPosition position) {
    // Keep track of the center coordinate
    _currentLatLng = position.target;
  }

  void _onCameraIdle() async {
    // Trigger reverse geocoding API call
    try {
      final response = await _dio.get(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {
          'latlng': '${_currentLatLng.latitude},${_currentLatLng.longitude}',
          'key': 'AIzaSyCyWXFiBQAQ6qBpb3Mq_YKta4Y_dI5c4X0',
        },
      );

      if (response.data != null && response.data['status'] == 'OK') {
        final results = response.data['results'] as List;
        if (results.isNotEmpty) {
          final firstResult = results.first;
          final formattedAddress = firstResult['formatted_address'] as String;

          // Get a cleaner title for the location if possible (e.g. sublocality, neighborhood, etc.)
          String name = 'Pinned Location';
          final addressComponents = firstResult['address_components'] as List?;
          if (addressComponents != null) {
            for (final comp in addressComponents) {
              final types = comp['types'] as List?;
              if (types != null &&
                  (types.contains('sublocality') ||
                      types.contains('neighborhood') ||
                      types.contains('point_of_interest') ||
                      types.contains('route'))) {
                name = comp['long_name'] as String;
                break;
              }
            }
          }

          if (mounted) {
            setState(() {
              _selectedPlaceName = name;
              _selectedPlaceAddress = formattedAddress;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
    }

    // Fallback if API fails: closest mock place or coordinate string
    MockPlace? closestPlace;
    double minDistance = double.maxFinite;

    for (final place in _mockPlaces) {
      final dist = Geolocator.distanceBetween(
        _currentLatLng.latitude,
        _currentLatLng.longitude,
        place.latitude,
        place.longitude,
      );
      if (dist < minDistance && dist < 1000) {
        minDistance = dist;
        closestPlace = place;
      }
    }

    if (mounted) {
      setState(() {
        if (closestPlace != null) {
          _selectedPlaceName = closestPlace.name;
          _selectedPlaceAddress = closestPlace.description;
        } else {
          _selectedPlaceName = 'Pinned Location';
          _selectedPlaceAddress =
              'Lat: ${_currentLatLng.latitude.toStringAsFixed(5)}, Lng: ${_currentLatLng.longitude.toStringAsFixed(5)}, Near Sector 21B';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Stack(
        children: [
          // 1. Google Map View
          _isLoadingLocation
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.secondryColor,
                    ),
                  ),
                )
              : GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentLatLng,
                    zoom: 15.5,
                  ),
                  style: _darkMapStyle,
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onCameraMove: _onCameraMove,
                  onCameraIdle: _onCameraIdle,
                ),

          // 2. Custom Central Pin Indicator Overlay
          if (!_isLoadingLocation)
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 35), // Pin base offset
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tooltip Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.secondryColor,
                          width: 1,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'Move pin to set your exact location',
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                    // Small Arrow indicator
                    CustomPaint(
                      size: const Size(10, 6),
                      painter: ArrowPainter(
                        color: AppColors.primaryColor,
                        borderColor: AppColors.secondryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Outer pulsing ring around the central point
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.secondryColor.withValues(
                              alpha: 0.15,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.secondryColor.withValues(
                              alpha: 0.35,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        // Inner solid center dot / pointer pin
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: AppColors.secondryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            margin: const EdgeInsets.all(3.5),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // 3. Top Floating Search Bar & Back Button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Back Button
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.cardBg,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColors.textLight,
                            size: 18,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Search field
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.cardBg,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05),
                              width: 1.0,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _handleSearch,
                            style: GoogleFonts.manrope(
                              color: AppColors.textLight,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search ',
                              hintStyle: GoogleFonts.manrope(
                                color: AppColors.textGray,
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textGray,
                                size: 20,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: AppColors.textGray,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        _handleSearch('');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Search Suggestions List
                  if (_isSearching && _searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8, left: 56),
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final place = _searchResults[index];
                          return ListTile(
                            leading: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.secondryColor,
                              size: 20,
                            ),
                            title: Text(
                              place.name,
                              style: GoogleFonts.manrope(
                                color: AppColors.textLight,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              place.description,
                              style: GoogleFonts.manrope(
                                color: AppColors.textGray,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectSearchResult(place),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 4. Bottom Info Card & Re-Center button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Floating Re-Center Button
                Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 16),
                  child: FloatingActionButton(
                    onPressed: _determinePosition,
                    backgroundColor: AppColors.cardBg,
                    mini: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.white10),
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: AppColors.secondryColor,
                      size: 20,
                    ),
                  ),
                ),

                // Bottom address sheet card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    border: Border(
                      top: BorderSide(color: Colors.white10, width: 1),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Confirm your location',
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textGray,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Pin Indicator Box
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.secondryColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.secondryColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedPlaceName,
                                    style: GoogleFonts.manrope(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _selectedPlaceAddress,
                                    style: GoogleFonts.manrope(
                                      fontSize: 13,
                                      color: AppColors.textGray,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Action Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () async {
                              final navigator = Navigator.of(context);
                              // Navigate to Third Screen (Address details)
                              final result =
                                  await Navigator.push<Map<String, dynamic>>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AddressDetailsScreen(
                                            initialAddress:
                                                _selectedPlaceAddress,
                                            latitude: _currentLatLng.latitude,
                                            longitude: _currentLatLng.longitude,
                                          ),
                                    ),
                                  );

                              if (result != null && mounted) {
                                // Return the result back to LocationsScreen
                                navigator.pop(result);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondryColor,
                              foregroundColor: AppColors.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Confirm and add details',
                              style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Arrow Painter to draw bottom notch of the central pin tooltip
class ArrowPainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  ArrowPainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
    // Draw only sides for the notch border
    final borderPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
