import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/request_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/request_model.dart';
import 'add_request_screen.dart';
import 'request_details_screen.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/animated_press_button.dart';
import '../../core/theme.dart';
import '../../widgets/fade_in_item.dart';
import '../../widgets/instagram_refresh_indicator.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    
    try {
      await Future.delayed(const Duration(milliseconds: 1500));
      
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Список заявок обновлён', textAlign: TextAlign.center),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.grey.shade800,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Не удалось обновить', textAlign: TextAlign.center),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestService = RequestService();
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final isAdmin = user?.role == 'admin';

    return Scaffold(
      backgroundColor: Colors.transparent, // Фон из HomeScreen
      body: StreamBuilder<List<RequestModel>>(
        stream: isAdmin
            ? requestService.getAllRequests(houseId: user?.houseId)
            : requestService.getMyRequests(user?.id ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.build_circle_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('Заявок пока нет', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          final requestList = snapshot.data!;
          return InstagramRefreshIndicator(
            isRefreshing: _isRefreshing,
            onRefresh: _handleRefresh,
            child: ListView.builder(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.only(top: 16, bottom: 100, left: 16, right: 16),
              itemCount: requestList.length,
              itemBuilder: (context, index) {
                final request = requestList[index];
                return FadeInItem(
                  index: index,
                  child: _buildRequestCard(context, request, isAdmin, requestService, user),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: !isAdmin
          ? AnimatedPressButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddRequestScreen()),
                );
              },
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPurple.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text('Новая заявка', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                ],
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildRequestCard(BuildContext context, RequestModel request, bool isAdmin, RequestService requestService, dynamic user) {
    final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(request.createdAt);
    
    Color statusColor;
    String statusText;
    switch (request.status) {
      case 'in_progress':
      case 'В работе':
        statusColor = Colors.orange;
        statusText = 'В работе';
        break;
      case 'done':
      case 'Решено':
        statusColor = Colors.green;
        statusText = 'Решено';
        break;
      default:
        statusColor = Colors.redAccent;
        statusText = 'Новая';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RequestDetailsScreen(request: request, isAdmin: isAdmin)),
        );
      },
      behavior: HitTestBehavior.opaque,
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    request.title,
                    style: AppTheme.lightTheme.textTheme.titleLarge,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              request.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            if (request.imageUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  request.imageUrl!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: AppTheme.textSecondary.withOpacity(0.2)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Кв. ${request.apartmentNumber} (${request.residentName})', 
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(formattedDate, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                ),
                if (isAdmin)
                  PopupMenuButton<String>(
                    onSelected: (newStatus) {
                      requestService.updateRequestStatus(
                        request.id,
                        newStatus,
                        oldStatus: request.status,
                        userId: user?.id,
                        userName: user?.fullName,
                      );
                    },
                    icon: const Icon(Icons.more_vert, color: Colors.blue),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'new', child: Text('Новая')),
                      const PopupMenuItem(value: 'in_progress', child: Text('В работе')),
                      const PopupMenuItem(value: 'done', child: Text('Решено')),
                    ],
                  ),
                ],
              ),
            ],
        ),
      ),
    );
  }
}
