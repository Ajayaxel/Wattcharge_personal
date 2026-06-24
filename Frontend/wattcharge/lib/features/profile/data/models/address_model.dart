import 'package:flutter/material.dart';

class AddressItem {
  final String id;
  final String title;
  final String address;
  final String phone;
  final IconData icon;
  final String receiver;
  final String? landmark;
  final double latitude;
  final double longitude;
  final String? parkingFloor;
  final String? parkingNumber;

  AddressItem({
    required this.id,
    required this.title,
    required this.address,
    required this.phone,
    required this.icon,
    required this.receiver,
    required this.latitude,
    required this.longitude,
    this.landmark,
    this.parkingFloor,
    this.parkingNumber,
  });

  factory AddressItem.fromJson(Map<String, dynamic> json) {
    final title = json['title'] as String? ?? '';
    
    // Determine the icon based on type/title
    IconData icon = Icons.location_on_rounded;
    if (title.toLowerCase() == 'home') {
      icon = Icons.home_rounded;
    } else if (title.toLowerCase() == 'office') {
      icon = Icons.work_rounded;
    } else if (title.toLowerCase().contains('friend')) {
      icon = Icons.person_rounded;
    }

    return AddressItem(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      title: title,
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      icon: icon,
      receiver: json['receiver'] as String? ?? '',
      landmark: json['landmark'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      parkingFloor: json['parkingFloor'] as String?,
      parkingNumber: json['parkingNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'address': address,
      'phone': phone,
      'receiver': receiver,
      'landmark': landmark,
      'latitude': latitude,
      'longitude': longitude,
      'parkingFloor': parkingFloor,
      'parkingNumber': parkingNumber,
    };
  }
}
