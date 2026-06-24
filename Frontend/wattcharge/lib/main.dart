import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wattcharge/core/api/api_client.dart';
import 'package:wattcharge/core/api/dio_service.dart';
import 'package:wattcharge/core/constants/app_colors.dart';
import 'package:wattcharge/core/widgets/custom_loading_indicator.dart';
import 'package:wattcharge/features/auth/data/repositories/auth_repository.dart';
import 'package:wattcharge/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wattcharge/features/auth/presentation/screens/login_screen.dart';
import 'package:wattcharge/features/home/presentation/pages/main_navigation_screen.dart';
import 'package:wattcharge/features/profile/data/repositories/location_repository.dart';
import 'package:wattcharge/features/profile/presentation/bloc/location_bloc.dart';
import 'package:wattcharge/features/vehicle/presentation/pages/vehicle_screen.dart';
import 'package:wattcharge/features/vehicle/repo/vehicle_repository.dart';

void main() {
  // Ensure framework services are active prior to calling async preferences
  WidgetsFlutterBinding.ensureInitialized();

  // Instantiate singletons
  final dioService = DioService();
  final apiClient = ApiClient(dioService);
  final authRepository = AuthRepository(apiClient, dioService);
  final locationRepository = LocationRepository(apiClient);
  final vehicleRepository = VehicleRepository(apiClient);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DioService>.value(value: dioService),
        RepositoryProvider<ApiClient>.value(value: apiClient),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<LocationRepository>.value(value: locationRepository),
        RepositoryProvider<VehicleRepository>.value(value: vehicleRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(authRepository)..add(AuthCheckStatus()),
          ),
          BlocProvider<LocationBloc>(
            create: (context) => LocationBloc(locationRepository),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wattcharge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.primaryColor,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff38C9AD),
          brightness: Brightness.dark,
        ),
        fontFamily: GoogleFonts.manrope().fontFamily,
        useMaterial3: true,
      ),
      home: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          // Display splash indicator while recovering session token on start
          if (state is AuthInitial) {
            return const Scaffold(
              backgroundColor: Color.fromARGB(250, 0, 0, 0),
              body: Center(child: CustomLoadingIndicator()),
            );
          }

          if (state is AuthAuthenticated) {
            return const MainNavigationScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
