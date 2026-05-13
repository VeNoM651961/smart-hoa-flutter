import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../../models/request_model.dart';
import '../../models/comment_model.dart';
import '../../models/request_log_model.dart';
import '../../services/request_service.dart';
import '../../services/request_log_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/status_badge.dart';

import '../../core/theme.dart';
import 'package:intl/intl.dart';

class RequestDetailsScreen extends StatefulWidget {
  final RequestModel request;
  final bool isAdmin;

  const RequestDetailsScreen({super.key, required this.request, required this.isAdmin});

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen>
    with SingleTickerProviderStateMixin {
  final _commentController = TextEditingController();
  final _requestService = RequestService();
  final _logService = RequestLogService();
  bool _isSending = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    if (_commentController.text.trim().isEmpty) return;
    setState(() => _isSending = true);
    try {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      final comment = CommentModel(
        id: '',
        requestId: widget.request.id,
        text: _commentController.text.trim(),
        userId: user?.id ?? '',
        userName: user?.fullName ?? 'Пользователь',
        createdAt: DateTime.now(),
      );
      await _requestService.addComment(widget.request.id, comment);
      _commentController.clear();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            // ── Hero AppBar ──────────────────────────────────────────────────
            _buildHeroAppBar(context),

            // ── Tabs ─────────────────────────────────────────────────────────
            _buildTabBar(),

            // ── Контент ──────────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDiscussionTab(),
                  _buildHistoryTab(),
                ],
              ),
            ),

            // ── Ввод комментария ─────────────────────────────────────────────
            if (_tabController.index == 0) _buildCommentInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroAppBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Назад
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text('Заявка',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  StatusBadge(status: widget.request.status),
                ],
              ),
            ),

            // Заголовок
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                widget.request.title,
                style: const TextStyle(
                    color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3),
              ),
            ),

            // Мета
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  _MetaChip(
                      icon: Icons.location_on_rounded,
                      label: 'Кв. ${widget.request.apartmentNumber}'),
                  const SizedBox(width: 8),
                  _MetaChip(
                      icon: Icons.person_rounded,
                      label: widget.request.residentName),
                  const SizedBox(width: 8),
                  _MetaChip(
                      icon: Icons.access_time_rounded,
                      label: DateFormat('dd.MM.yyyy').format(widget.request.createdAt)),
                ],
              ),
            ),

            // Описание
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                widget.request.description,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.85), fontSize: 14, height: 1.5),
              ),
            ),

            // Фото (если есть)
            if (widget.request.imageUrl != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  child: Image.network(
                    widget.request.imageUrl!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: Colors.white.withOpacity(0.85),
          child: TabBar(
            controller: _tabController,
            indicator: const UnderlineTabIndicator(
              borderSide: BorderSide(color: AppTheme.primaryPurple, width: 3),
            ),
            labelColor: AppTheme.primaryPurple,
            unselectedLabelColor: AppTheme.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            tabs: const [
              Tab(icon: Icon(Icons.chat_bubble_outline_rounded, size: 18), text: 'Обсуждение'),
              Tab(icon: Icon(Icons.timeline_rounded, size: 18), text: 'Таймлайн'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiscussionTab() {
    return StreamBuilder<List<CommentModel>>(
      stream: _requestService.getComments(widget.request.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryPurple));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chat_bubble_outline_rounded,
                      size: 40, color: AppTheme.primaryPurple),
                ),
                const SizedBox(height: 12),
                const Text('Пока нет комментариев',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                const Text('Напишите первым!',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
              ],
            ),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final comment = snapshot.data![index];
            final isMe = comment.userId ==
                Provider.of<AuthProvider>(context, listen: false).currentUser?.id;
            return _CommentBubble(comment: comment, isMe: isMe);
          },
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return StreamBuilder<List<RequestLogModel>>(
      stream: _logService.getLogsForRequest(widget.request.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryPurple));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('История действий пуста', style: TextStyle(color: AppTheme.textSecondary)),
          );
        }

        final logs = snapshot.data!;
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: logs.length,
          itemBuilder: (context, index) =>
              _TimelineItem(log: logs[index], isLast: index == logs.length - 1),
        );
      },
    );
  }

  Widget _buildCommentInput() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _commentController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendComment(),
                      decoration: const InputDecoration(
                        hintText: 'Написать сообщение...',
                        hintStyle: TextStyle(color: AppTheme.textMuted),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendComment,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppTheme.purpleGlow,
                    ),
                    child: _isSending
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            ),
                          )
                        : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Комментарий-пузырь ────────────────────────────────────────────────────────

class _CommentBubble extends StatelessWidget {
  final CommentModel comment;
  final bool isMe;

  const _CommentBubble({required this.comment, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  comment.userName.isNotEmpty ? comment.userName[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isMe ? AppTheme.primaryGradient : null,
                color: isMe ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Text(comment.userName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.primaryPurple)),
                  if (!isMe) const SizedBox(height: 4),
                  Text(
                    comment.text,
                    style: TextStyle(
                        fontSize: 14,
                        color: isMe ? Colors.white : AppTheme.textPrimary,
                        height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(comment.createdAt),
                    style: TextStyle(
                        fontSize: 10,
                        color: isMe ? Colors.white.withOpacity(0.7) : AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ── Timeline элемент ──────────────────────────────────────────────────────────

class _TimelineItem extends StatelessWidget {
  final RequestLogModel log;
  final bool isLast;

  const _TimelineItem({required this.log, required this.isLast});

  _LogConfig get _config {
    switch (log.action) {
      case 'created':
        return _LogConfig(Icons.add_circle_rounded, AppTheme.accentBlue, 'Заявка создана', AppTheme.blueGradient);
      case 'status_changed':
        return _LogConfig(Icons.sync_rounded, AppTheme.accentOrange, 'Статус изменён', AppTheme.orangeGradient);
      case 'comment_added':
        return _LogConfig(Icons.chat_rounded, AppTheme.accentMint, 'Добавлен комментарий', AppTheme.mintGradient);
      default:
        return _LogConfig(Icons.info_rounded, AppTheme.textSecondary, 'Действие', const LinearGradient(colors: [Colors.grey, Colors.grey]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _config;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Линия таймлайна ──────────────────────────────────────────────
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: cfg.gradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: cfg.color.withOpacity(0.3), blurRadius: 12),
                    ],
                  ),
                  child: Icon(cfg.icon, size: 18, color: Colors.white),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [cfg.color.withOpacity(0.4), Colors.transparent],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // ── Контент ──────────────────────────────────────────────────────
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: cfg.color.withOpacity(0.15)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(log.description,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.textPrimary)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Icon(Icons.person_outline_rounded, size: 12, color: AppTheme.textMuted),
                        const SizedBox(width: 4),
                        Text(log.userName, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ]),
                      Text(
                        DateFormat('dd.MM.yyyy HH:mm').format(log.createdAt),
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogConfig {
  final IconData icon;
  final Color color;
  final String label;
  final LinearGradient gradient;
  const _LogConfig(this.icon, this.color, this.label, this.gradient);
}

// ── Мета-чип ─────────────────────────────────────────────────────────────────

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.white.withOpacity(0.8)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11)),
        ],
      ),
    );
  }
}
