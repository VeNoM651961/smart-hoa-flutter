import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart' as yandex;
import '../../core/theme.dart';
import '../../widgets/glass_container.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  bool _useGoogleMaps = true;
  
  // Астана
  final double centerLat = 51.1282;
  final double centerLng = 71.4304;

  Offset? _selectedLocation; // We will use Offset for x/y compatibility
  
  GoogleMapController? _googleController;
  yandex.YandexMapController? _yandexController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Укажите место', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(color: Colors.transparent),
          ),
        ),
        actions: [
          if (_selectedLocation != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context, _selectedLocation);
              },
              child: const Text('Готово', style: TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kToolbarHeight + 16, left: 16, right: 16, bottom: 8),
              child: GlassContainer(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: AppTheme.primaryPurple),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text('Двигайте карту, чтобы навести прицел на нужное место.',
                            style: TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Toggle
                    Container(
                      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _useGoogleMaps = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  color: _useGoogleMaps ? AppTheme.primaryPurple : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text('Google', 
                                    style: TextStyle(fontWeight: FontWeight.bold, color: _useGoogleMaps ? Colors.white : AppTheme.textSecondary)),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _useGoogleMaps = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  color: !_useGoogleMaps ? AppTheme.primaryPurple : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text('Yandex', 
                                    style: TextStyle(fontWeight: FontWeight.bold, color: !_useGoogleMaps ? Colors.white : AppTheme.textSecondary)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                child: Stack(
                  children: [
                    if (_useGoogleMaps)
                      GoogleMap(
                        initialCameraPosition: CameraPosition(target: LatLng(centerLat, centerLng), zoom: 18, tilt: 45),
                        buildingsEnabled: true,
                        mapToolbarEnabled: false,
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: true,
                        onMapCreated: (controller) => _googleController = controller,
                        onCameraMove: (position) {
                          setState(() {
                            // Convert lat/lng to Offset for compatibility with old RequestModel mapX/mapY
                            _selectedLocation = Offset(position.target.latitude, position.target.longitude);
                          });
                        },
                      )
                    else
                      yandex.YandexMap(
                        nightModeEnabled: false,
                        onMapCreated: (controller) {
                          _yandexController = controller;
                          controller.moveCamera(
                            yandex.CameraUpdate.newCameraPosition(
                              yandex.CameraPosition(target: yandex.Point(latitude: centerLat, longitude: centerLng), zoom: 18, tilt: 45)
                            )
                          );
                          setState(() {
                            _selectedLocation = Offset(centerLat, centerLng);
                          });
                        },
                        onCameraPositionChanged: (cameraPosition, reason, finished) {
                          setState(() {
                            _selectedLocation = Offset(cameraPosition.target.latitude, cameraPosition.target.longitude);
                          });
                        },
                      ),
                    
                    // Центральный прицел
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 36), // Сдвиг вверх на половину иконки
                        child: Icon(Icons.location_on, color: AppTheme.accentRed, size: 48,
                          shadows: [Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedLocation != null ? FloatingActionButton.extended(
        onPressed: () {
          Navigator.pop(context, _selectedLocation);
        },
        backgroundColor: AppTheme.primaryPurple,
        icon: const Icon(Icons.check, color: Colors.white),
        label: const Text('Подтвердить', style: TextStyle(color: Colors.white)),
      ) : null,
    );
  }
}
