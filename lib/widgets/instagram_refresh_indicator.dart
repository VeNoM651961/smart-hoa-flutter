import 'package:flutter/material.dart';

class InstagramRefreshIndicator extends StatelessWidget {
  final bool isRefreshing;
  final Future<void> Function() onRefresh;
  final Widget child;

  const InstagramRefreshIndicator({
    super.key,
    required this.isRefreshing,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          color: Colors.blue.shade800, // Сделаем его видимым, но небольшим
          backgroundColor: Colors.white,
          displacement: 40,
          strokeWidth: 2,
          onRefresh: onRefresh,
          notificationPredicate: (notification) {
            // Только для основного скролла и только сверху
            return notification.depth == 0;
          },
          child: child,
        ),
        // Кастомный индикатор загрузки "как в Instagram"
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          top: isRefreshing ? 20 : -100,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Обновление...',
                    style: TextStyle(
                      color: Colors.blue.shade800,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
