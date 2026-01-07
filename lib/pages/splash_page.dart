import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:math' as math;
import 'dart:async';
import '../firebase_options.dart';
import '../controllers/notification_controller.dart';

class SplashPage extends StatefulWidget {
  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _logoScaleController;
  late AnimationController _textFadeController;
  late AnimationController _dotController;
  late Animation<double> _logoScale;
  late Animation<double> _textFade;
  bool _firebaseReady = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize Firebase in background
    _initializeFirebase();
    
    // Logo scale animation
    _logoScaleController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _logoScaleController, curve: Curves.elasticOut),
    );
    
    // Text fade animation
    _textFadeController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textFadeController, curve: Curves.easeIn),
    );
    
    // Dot animation
    _dotController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    )..repeat();
    
    // Start animations sequence
    _logoScaleController.forward().then((_) {
      _textFadeController.forward();
    });
    
    // Navigate after minimum 2.5 seconds AND Firebase is ready
    Future.delayed(Duration(milliseconds: 2500), () {
      _navigateWhenReady();
    });
  }

  Future<void> _initializeFirebase() async {
    try {
      // Firebase is already initialized in main.dart
      // Just start the notification checker
      _startNotificationChecker();
    } catch (e) {
      debugPrint('⚠️ Initialization note: $e');
    }
    
    // Mark as ready
    if (mounted) {
      setState(() {
        _firebaseReady = true;
      });
    }
    _navigateWhenReady();
  }

  void _startNotificationChecker() {
    final notificationController = NotificationController();
    notificationController.checkUpcomingBookings();
    Timer.periodic(const Duration(minutes: 10), (timer) {
      notificationController.checkUpcomingBookings();
    });
  }

  void _navigateWhenReady() {
    if (!mounted) return;
    if (_firebaseReady && _logoScaleController.isCompleted) {
      Navigator.pushReplacementNamed(
        context,
        '/welcome',
        arguments: 'fade',
      );
    }
  }

  @override
  void dispose() {
    _logoScaleController.dispose();
    _textFadeController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a3e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
              Color(0xFF533483),
            ],
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo
              ScaleTransition(
                scale: _logoScale,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF533483).withOpacity(0.6),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: Image.asset(
                      'pictures/logo.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: 50),

              // App Name with fade animation
              FadeTransition(
                opacity: _textFade,
                child: Text(
                  'Your Beauty Destination',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.5,
                  ),
                ),
              ),

              SizedBox(height: 80),

              // Loading indicator with animated dots
              FadeTransition(
                opacity: _textFade,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < 3; i++)
                      AnimatedBuilder(
                        animation: _dotController,
                        builder: (context, child) {
                          final delay = i * 0.2;
                          final animated = (_dotController.value - delay).clamp(0.0, 1.0);
                          final opacity = (math.sin(animated * math.pi) * 0.6 + 0.4).clamp(0.0, 1.0);
                          
                          return Opacity(
                            opacity: opacity,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

