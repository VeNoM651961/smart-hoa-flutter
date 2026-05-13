import 'package:flutter/material.dart';
import '../core/theme.dart';

enum RequestStatus { newRequest, inProgress, done, rejected }

class StatusBadge extends StatelessWidget {
  final String status;
  final bool showGlow;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.showGlow = true,
    this.compact = false,
  });

  _StatusConfig _getConfig() {
    switch (status.toLowerCase()) {
      case 'in_progress':
      case 'в работе':
        return _StatusConfig(
          label: 'В работе',
          emoji: '🟡',
          color: AppTheme.statusInProgress,
          icon: Icons.pending_rounded,
        );
      case 'done':
      case 'решено':
        return _StatusConfig(
          label: 'Выполнено',
          emoji: '🟢',
          color: AppTheme.statusDone,
          icon: Icons.check_circle_rounded,
        );
      case 'rejected':
      case 'отклонено':
        return _StatusConfig(
          label: 'Отклонено',
          emoji: '🔴',
          color: AppTheme.statusRejected,
          icon: Icons.cancel_rounded,
        );
      default:
        return _StatusConfig(
          label: 'Новая',
          emoji: '🔵',
          color: AppTheme.statusNew,
          icon: Icons.fiber_new_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _getConfig();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: cfg.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: cfg.color.withOpacity(0.35), width: 1.5),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: cfg.color.withOpacity(0.25),
                  blurRadius: 12,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(cfg.icon, size: compact ? 12 : 14, color: cfg.color),
          const SizedBox(width: 4),
          Text(
            cfg.label,
            style: TextStyle(
              color: cfg.color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusConfig {
  final String label;
  final String emoji;
  final Color color;
  final IconData icon;

  const _StatusConfig({
    required this.label,
    required this.emoji,
    required this.color,
    required this.icon,
  });
}
