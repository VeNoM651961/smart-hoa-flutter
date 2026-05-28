import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:smart_hoa/main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
    _navigateToHome();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _navigateToHome() async {
    // Ждем 3 секунды
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    
    // Переходим к проверке авторизации с плавным эффектом
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AuthWrapper(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF8E2DE2), // AppTheme.primaryPurple
              Color(0xFF4A00E0), // AppTheme.primaryBlue
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // Background concentric lines
            Positioned(
              bottom: -150,
              right: -150,
              child: Container(
                width: 600,
                height: 600,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              right: -50,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
                ),
              ),
            ),
            
            // Skyline Pattern Placeholder at the bottom
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: 0.1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (index) {
                      final heights = [80.0, 120.0, 150.0, 100.0, 130.0, 90.0, 110.0];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Icon(
                          Icons.location_city_rounded,
                          size: heights[index % heights.length],
                          color: Colors.white,
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return FadeTransition(
                            opacity: _fadeAnimation,
                            child: ScaleTransition(
                              scale: _scaleAnimation,
                              child: child,
                            ),
                          );
                        },
                        child: _buildCentralIconGroup(),
                      ),
                    ),
                  ),
                  
                  // Text Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      children: [
                        const Text(
                          'Умное ОСИ',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Программный комплекс для взаимодействия\nжителей и управляющих организаций',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 60),
                      ],
                    ),
                  ),
                  
                  const Text(
                    'v1.0.0',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCentralIconGroup() {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Orbital swooshes / orbits
          Transform.rotate(
            angle: math.pi / 6,
            child: Container(
              width: 280,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: -math.pi / 6,
            child: Container(
              width: 280,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
            ),
          ),

          // Main Center Icon Container
          _buildGlassContainer(
            width: 140,
            height: 140,
            borderRadius: BorderRadius.circular(40),
            child: const Center(
              child: Icon(
                Icons.apartment_rounded,
                size: 72,
                color: Colors.white,
              ),
            ),
          ),

          // Orbiting Icons
          Positioned(
            top: 25,
            left: 25,
            child: _buildGlassContainer(
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.sms_rounded, color: Colors.white, size: 32),
            ),
          ),
          Positioned(
            top: 25,
            right: 25,
            child: _buildGlassContainer(
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.build_rounded, color: Colors.white, size: 32),
            ),
          ),
          Positioned(
            bottom: 35,
            left: 15,
            child: _buildGlassContainer(
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 32),
            ),
          ),
          Positioned(
            bottom: 35,
            right: 15,
            child: _buildGlassContainer(
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.article_rounded, color: Colors.white, size: 32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassContainer({
    required double width,
    required double height,
    required BorderRadius borderRadius,
    required Widget child,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.4),
            Colors.white.withOpacity(0.1),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: child,
        ),
      ),
    );
  }
}
