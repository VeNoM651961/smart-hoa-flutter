import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme.dart';
import '../../models/request_model.dart';
import '../../services/request_service.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/glow_button.dart';
import 'request_details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final RequestService _requestService = RequestService();
  final double _imageWidth = 1000;
  final double _imageHeight = 1000;

  void _showRequestInfo(RequestModel request) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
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
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Кв. \${request.apartmentNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryPurple),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    request.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    request.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
                        final isAdmin = user?.role == 'admin';
                        Navigator.pop(context); // закрыть bottom sheet
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestDetailsScreen(
                              request: request,
                              isAdmin: isAdmin,
                            ),
                          ),
                        );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Column(
          children: [
            // Заголовок
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                bottom: 20,
                left: 24,
                right: 24,
              ),
              child: const Row(
                children: [
                  Icon(Icons.map_outlined, color: Colors.white, size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Карта ЖК',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            // Карта с маркерами
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                child: Container(
                  color: Colors.white.withOpacity(0.9),
                  child: StreamBuilder<List<RequestModel>>(
                    // Берем только заявки для default_house (хотя у нас теперь только он)
                    stream: _requestService.getAllRequests(houseId: 'default_house'),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final requests = snapshot.data ?? [];
                      // Фильтруем те, у которых есть координаты mapX и mapY, и статус не 'done' (чтобы не загромождать)
                      final activeRequestsWithLocation = requests.where(
                        (r) => r.mapX != null && r.mapY != null && r.status != 'done'
                      ).toList();

                      return InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 4.0,
                        child: Center(
                          child: Stack(
                            children: [
                              // План ЖК
                              Image.asset(
                                'assets/images/map_plan.png', // Локальный генплан
                                width: _imageWidth,
                                height: _imageHeight,
                                fit: BoxFit.contain,
                              ),
                              
                              // Маркеры заявок
                              ...activeRequestsWithLocation.map((req) {
                                return Positioned(
                                  left: req.mapX! * _imageWidth - 20, // -20 для центровки 
                                  top: req.mapY! * _imageHeight - 40, // -40 чтоб низ указывал на точку
                                  child: GestureDetector(
                                    onTap: () => _showRequestInfo(req),
                                    child: Icon(
                                      Icons.location_on,
                                      color: _getStatusColor(req.status),
                                      size: 40,
                                      shadows: const [
                                        Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3)),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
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
