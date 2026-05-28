import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart' as yandex;
import '../../providers/auth_provider.dart';
import '../../core/theme.dart';
import '../../models/request_model.dart';
import '../../services/request_service.dart';
import 'request_details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final RequestService _requestService = RequestService();
  bool _useGoogleMaps = true; // true = Google, false = Yandex

  // Координаты центра (Астана)
  final double centerLat = 51.1282;
  final double centerLng = 71.4304;

  double _getLat(RequestModel req) {
    if (req.mapX == null) return centerLat;
    if (req.mapX! > 1.0) return req.mapX!;
    // Конвертация старых относительных маркеров (0..1) в GPS вокруг центра
    return centerLat - (req.mapY! - 0.5) * 0.005; // Y отвечает за широту
  }

  double _getLng(RequestModel req) {
    if (req.mapY == null) return centerLng;
    if (req.mapY! > 1.0) return req.mapY!;
    // Конвертация старых относительных маркеров
    return centerLng + (req.mapX! - 0.5) * 0.005; // X отвечает за долготу
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new': return AppTheme.accentRed;
      case 'in_progress': return Colors.orange;
      case 'done': return AppTheme.successGreen;
      default: return Colors.grey;
    }
  }

  String _translateStatus(String status) {
    switch (status) {
      case 'new': return 'Новая';
      case 'in_progress': return 'В работе';
      case 'done': return 'Решена';
      default: return status;
    }
  }

  void _showRequestInfo(RequestModel request) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4, margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(request.status).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _translateStatus(request.status),
                          style: TextStyle(
                            color: _getStatusColor(request.status),
                            fontWeight: FontWeight.bold, fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text('Кв. ${request.apartmentNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryPurple)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(request.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Text(request.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.textSecondary)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
                        final isAdmin = user?.role == 'admin';
                        Navigator.pop(context);
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => RequestDetailsScreen(request: request, isAdmin: isAdmin),
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Подробнее', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: Column(
          children: [
            // Заголовок
            Container(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, bottom: 20, left: 24, right: 24),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.map_outlined, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Text('Карта ЖК', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Переключатель карт
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _useGoogleMaps = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _useGoogleMaps ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text('Google Maps', 
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    color: _useGoogleMaps ? AppTheme.primaryPurple : Colors.white
                                  )),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _useGoogleMaps = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: !_useGoogleMaps ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text('Yandex', 
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    color: !_useGoogleMaps ? AppTheme.primaryPurple : Colors.white
                                  )),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!_useGoogleMaps)
                    const Text('Для Yandex нужен реальный API ключ (сейчас стоит заглушка, карта может не загрузиться)', 
                      style: TextStyle(color: Colors.amberAccent, fontSize: 11), textAlign: TextAlign.center),
                ],
              ),
            ),
            
            // Карта
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                child: Container(
                  color: Colors.white,
                  child: StreamBuilder<List<RequestModel>>(
                    stream: _requestService.getAllRequests(houseId: 'default_house'),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final requests = snapshot.data ?? [];
                      final activeRequests = requests.where((r) => r.mapX != null && r.mapY != null && r.status != 'done').toList();

                      if (_useGoogleMaps) {
                        // GOOGLE MAPS
                        Set<Marker> markers = activeRequests.map((req) {
                          return Marker(
                            markerId: MarkerId(req.id),
                            position: LatLng(_getLat(req), _getLng(req)),
                            onTap: () => _showRequestInfo(req),
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                              req.status == 'new' ? BitmapDescriptor.hueRed : BitmapDescriptor.hueOrange
                            ),
                          );
                        }).toSet();

                        return GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(centerLat, centerLng),
                            zoom: 17.5,
                            tilt: 60.0, // Для 3D перспективы!
                          ),
                          markers: markers,
                          buildingsEnabled: true,
                          mapToolbarEnabled: false,
                          myLocationButtonEnabled: true,
                          compassEnabled: true,
                          zoomControlsEnabled: false,
                        );
                      } else {
                        // YANDEX MAPS
                        List<yandex.MapObject> mapObjects = activeRequests.map((req) {
                          return yandex.CircleMapObject(
                            mapId: yandex.MapObjectId(req.id),
                            circle: yandex.Circle(
                              center: yandex.Point(latitude: _getLat(req), longitude: _getLng(req)),
                              radius: 8.0,
                            ),
                            strokeColor: Colors.white,
                            strokeWidth: 2,
                            fillColor: _getStatusColor(req.status),
                            onTap: (yandex.MapObject object, yandex.Point point) {
                              _showRequestInfo(req);
                            },
                          );
                        }).toList();

                        return yandex.YandexMap(
                          mapObjects: mapObjects,
                          nightModeEnabled: false,
                          onMapCreated: (yandex.YandexMapController controller) {
                            controller.moveCamera(
                              yandex.CameraUpdate.newCameraPosition(
                                yandex.CameraPosition(
                                  target: yandex.Point(latitude: centerLat, longitude: centerLng),
                                  zoom: 17.5,
                                  azimuth: 0,
                                  tilt: 60.0, // 3D наклон
                                )
                              )
                            );
                          },
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
