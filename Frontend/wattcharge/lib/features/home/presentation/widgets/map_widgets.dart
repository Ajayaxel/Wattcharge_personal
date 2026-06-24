import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wattcharge/features/home/presentation/pages/station_details_screen.dart';

class MapWidgtes extends StatefulWidget {
  const MapWidgtes({super.key});

  @override
  State<MapWidgtes> createState() => _MapWidgtesState();
}

class _MapWidgtesState extends State<MapWidgtes> {
  LatLng _mapCenter = const LatLng(28.4595, 77.0984); // Default to Wellington Estate
  BitmapDescriptor? _customIcon;
  bool _locationPermissionGranted = false;
  GoogleMapController? _mapController;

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

  @override
  void initState() {
    super.initState();
    _createCustomMarkerIcon();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      if (mounted) {
        setState(() {
          _locationPermissionGranted = true;
        });
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );

      final currentLatLng = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _mapCenter = currentLatLng;
        });
      }

      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: currentLatLng, zoom: 14.5),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error getting user location for home map: $e');
    }
  }

  Future<void> _createCustomMarkerIcon() async {
    final size = 120; // Width & height of the icon
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);

    // Draw base shadow circle
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 2, shadowPaint);

    // Draw teal solid circle matching Color(0xFF38C9AD)
    final Paint paintCircle = Paint()..color = const Color(0xFF38C9AD);
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 6, paintCircle);

    // Draw thin white border outline
    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 6, borderPaint);

    // Draw charging icon
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(Icons.ev_station_rounded.codePoint),
      style: TextStyle(
        fontSize: size * 0.55,
        fontFamily: Icons.ev_station_rounded.fontFamily,
        color: Colors.white,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );

    final img = await pictureRecorder.endRecording().toImage(size, size);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);

    if (data != null && mounted) {
      setState(() {
        // ignore: deprecated_member_use
        _customIcon = BitmapDescriptor.fromBytes(data.buffer.asUint8List());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Generate mock charging station markers clustered around the user's location
    final Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('station_1'),
        position: LatLng(_mapCenter.latitude + 0.004, _mapCenter.longitude + 0.005),
        infoWindow: const InfoWindow(title: 'Wellington Charging Hub'),
        icon: _customIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        onTap: _navigateToDetails,
      ),
      Marker(
        markerId: const MarkerId('station_2'),
        position: LatLng(_mapCenter.latitude + 0.007, _mapCenter.longitude - 0.006),
        infoWindow: const InfoWindow(title: 'Global Foyer Supercharger'),
        icon: _customIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        onTap: _navigateToDetails,
      ),
      Marker(
        markerId: const MarkerId('station_3'),
        position: LatLng(_mapCenter.latitude - 0.006, _mapCenter.longitude + 0.007),
        infoWindow: const InfoWindow(title: 'DLF Phase 5 Charging Point'),
        icon: _customIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        onTap: _navigateToDetails,
      ),
      Marker(
        markerId: const MarkerId('station_4'),
        position: LatLng(_mapCenter.latitude - 0.004, _mapCenter.longitude - 0.005),
        infoWindow: const InfoWindow(title: 'Cyber City Charger'),
        icon: _customIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        onTap: _navigateToDetails,
      ),
    };

    return Container(
      height: 400,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white10,
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _mapCenter,
            zoom: 14.5,
          ),
          style: _darkMapStyle,
          markers: markers,
          myLocationEnabled: _locationPermissionGranted,
          myLocationButtonEnabled: false,
          zoomGesturesEnabled: false,
          scrollGesturesEnabled: false,
          tiltGesturesEnabled: false,
          rotateGesturesEnabled: false,
          zoomControlsEnabled: false,
          onMapCreated: (controller) {
            _mapController = controller;
          },
          onTap: (_) => _navigateToDetails(),
        ),
      ),
    );
  }

  void _navigateToDetails() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const StationDetailsScreen(),
      ),
    );
  }
}
