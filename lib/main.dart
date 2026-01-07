import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Import all pages
import 'pages/splash_page.dart';
import 'pages/welcome_page.dart';
import 'pages/user_type_page.dart';
import 'pages/sign_in_page.dart';
import 'pages/sign_up_page.dart';
import 'pages/client_main_page.dart';
import 'pages/provider_main_page.dart';
import 'pages/browse_services_page.dart';
import 'pages/my_bookings_page.dart';
import 'pages/booking_history_page.dart';
import 'pages/add_service_page.dart';
import 'pages/create_booking_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Configure Firebase Auth settings for emulator/development
    await FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );
    
    debugPrint('✅ Firebase initialized successfully');
  } catch (e) {
    debugPrint('❌ Firebase initialization error: $e');
  }
  runApp(const GlowApp());
}

class GlowApp extends StatelessWidget {
  const GlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue.shade900,
        ),
        fontFamily: 'Poppins',
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => SplashPage(),
        '/welcome': (context) => WelcomePage(),
        '/user-type': (context) => UserTypePage(),
        '/sign-in': (context) => SignInPage(),
        '/sign-up': (context) => SignUpPage(),
        '/client-dashboard': (context) => ClientMainPage(),
        '/provider-dashboard': (context) => ProviderMainPage(),
        '/browse-services': (context) => BrowseServicesPage(),
        '/my-bookings': (context) => MyBookingsPage(),
        '/booking-history': (context) => BookingHistoryPage(),
        '/add-service': (context) => AddServicePage(),
        '/create-booking': (context) => CreateBookingPage(),
      },
    );
  }
}
