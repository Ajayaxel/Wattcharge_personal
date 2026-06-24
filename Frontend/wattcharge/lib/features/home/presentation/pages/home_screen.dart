import 'package:flutter/material.dart';
import 'package:wattcharge/features/home/presentation/widgets/header_widgets.dart';
import 'package:wattcharge/features/home/presentation/widgets/my_car_info.dart';
import 'package:wattcharge/features/home/presentation/widgets/tech_row.dart';
import 'package:wattcharge/features/home/presentation/widgets/map_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderWidgets(),
                SizedBox(height: 15),
                MyCarInfo(),
                SizedBox(height: 15),
                TechRow(),
                SizedBox(height: 15),
                MapWidgtes(),
                SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
