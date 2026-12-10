import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/hotel_map_screen.dart';
import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'services/firebase_ai_service.dart';
import 'services/hotel_repository.dart';
import 'services/location_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Allow running when .env is absent (e.g. in tests or CI without key).
  }
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    HotelReservationApp(
      authService: FirebaseAuthService(),
      repository: FirestoreHotelRepository(),
      aiService: FirebaseAiService(),
      locationService: GeolocatorLocationService(),
    ),
  );
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({
    super.key,
    this.authService,
    this.repository,
    this.aiService,
    this.locationService,
    this.home,
  });

  final AuthService? authService;
  final HotelRepository? repository;
  final AiService? aiService;
  final LocationService? locationService;
  final Widget? home;

  static const Color navyPrimary = Color(0xFF1B2A4A);
  static const Color goldAccent = Color(0xFFC89B3C);
  static const Color warmSurface = Color(0xFFF6F4EF);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: navyPrimary,
      primary: navyPrimary,
      secondary: goldAccent,
      surface: warmSurface,
    );

    return MaterialApp(
      title: 'Aurelia Grand — Hotel Reservation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: warmSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: navyPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: navyPrimary.withValues(alpha: 0.10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: navyPrimary.withValues(alpha: 0.08)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFAF9F6),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: navyPrimary.withValues(alpha: 0.25)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: navyPrimary.withValues(alpha: 0.20)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: goldAccent, width: 2),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: navyPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return navyPrimary;
              }
              return Colors.white;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return navyPrimary;
            }),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ),
      home: home ??
          _AuthGate(
            authService: authService!,
            repository: repository!,
            aiService: aiService!,
            locationService: locationService ?? GeolocatorLocationService(),
          ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({
    required this.authService,
    required this.repository,
    required this.aiService,
    required this.locationService,
  });

  final AuthService authService;
  final HotelRepository repository;
  final AiService aiService;
  final LocationService locationService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: authService.authStateChanges,
      initialData: authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) {
          return AuthScreen(authService: authService);
        }
        return HomeShell(
          user: user,
          authService: authService,
          repository: repository,
          aiService: aiService,
          mapTab: HotelMapScreen(
            repository: repository,
            locationService: locationService,
          ),
        );
      },
    );
  }
}
