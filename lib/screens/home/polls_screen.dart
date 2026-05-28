import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/poll_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/poll_model.dart';
import 'add_poll_screen.dart';
import '../../widgets/fade_in_item.dart';
import '../../widgets/instagram_refresh_indicator.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/glow_button.dart';
import '../../widgets/animated_card.dart';
import '../../widgets/animated_progress_bar.dart';
import '../../core/theme.dart';

class PollsScreen extends StatefulWidget {
  const PollsScreen({super.key});

  @override
  State<PollsScreen> createState() => _PollsScreenState();
}

class _PollsScreenState extends State<PollsScreen> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final pollService = PollService();
    final authService = Provider.of<AuthProvider>(context);
    final user = authService.currentUser;
    final isAdmin = user?.role == 'admin';

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: GlowButton(
                label: 'Новый опрос',
                icon: Icons.add_rounded,
                gradient: AppTheme.mintGradient,
                glowColor: AppTheme.accentMint,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddPollScreen()),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: StreamBuilder<List<PollModel>>(
          stream: pollService.getPolls(houseId: isAdmin ? null : user?.houseId),
          builder: (context, snapshot) {
            Widget content;
            if (snapshot.connectionState == ConnectionState.waiting) {
              content = const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: AppTheme.accentMint)),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              content = SliverFillRemaining(
                child: _buildEmpty(),
              );
            } else {
              final pollList = snapshot.data!;
              content = SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final poll = pollList[index];
                      return FadeInItem(
                        index: index,
                        child: PollCard(
                          poll: poll,
                          userId: user?.id ?? '',
                          isAdmin: isAdmin,
                          pollService: pollService,
                        ),
                      );
                    },
                    childCount: pollList.length,
                  ),
                ),
              );
            }

            return InstagramRefreshIndicator(
              isRefreshing: _isRefreshing,
              onRefresh: _handleRefresh,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Text('Голосования',
                          style: Theme.of(context).textTheme.displayMedium),
                    ),
                  ),
                  content,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.accentMint.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.how_to_vote_rounded, size: 52, color: AppTheme.accentMint),
          ),
          const SizedBox(height: 16),
          const Text('Голосований пока нет',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          const Text('Следите за обновлениями',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

// ── Poll Card ─────────────────────────────────────────────────────────────────

class PollCard extends StatefulWidget {
  final PollModel poll;
  final String userId;
  final bool isAdmin;
  final PollService pollService;

  const PollCard({
    super.key,
    required this.poll,
    required this.userId,
    required this.isAdmin,
    required this.pollService,
  });

  @override
  State<PollCard> createState() => _PollCardState();
}

class _PollCardState extends State<PollCard> {
  bool _isProcessing = false;

  // Иконка/цвет по теме опроса
  _PollTheme get _pollTheme {
    final t = widget.poll.title.toLowerCase();
    if (t.contains('паркинг') || t.contains('парк')) {
      return _PollTheme(Icons.local_parking_rounded, AppTheme.accentBlue, AppTheme.blueGradient);
    }
    if (t.contains('камер') || t.contains('безопасн')) {
      return _PollTheme(Icons.videocam_rounded, AppTheme.primaryPurple, AppTheme.primaryGradient);
    }
    if (t.contains('ремонт') || t.contains('строит')) {
      return _PollTheme(Icons.construction_rounded, AppTheme.accentOrange, AppTheme.orangeGradient);
    }
    if (t.contains('зелен') || t.contains('двор') || t.contains('клумб')) {
      return _PollTheme(Icons.local_florist_rounded, AppTheme.accentMint, AppTheme.mintGradient);
    }
    return _PollTheme(Icons.how_to_vote_rounded, AppTheme.primaryPurple, AppTheme.primaryGradient);
  }

  // Дни до окончания
  int _daysLeft() {
    final deadline = widget.poll.createdAt.add(const Duration(days: 7));
    return deadline.difference(DateTime.now()).inDays.clamp(0, 7);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удаление'),
        content: const Text('Удалить голосование?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () { widget.pollService.deletePoll(widget.poll.id); Navigator.pop(ctx); },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final poll = widget.poll;
    final theme = _pollTheme;
    final hasVoted = poll.votedUsers.contains(widget.userId);
    final totalVotes = poll.votedUsers.length;
    final daysLeft = _daysLeft();
    final timerProgress = 1.0 - (daysLeft / 7.0);

    return AnimatedCard(
      margin: const EdgeInsets.only(bottom: 20),
      child: GlassContainer(
        padding: EdgeInsets.zero,
        borderRadius: AppTheme.radiusXl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header с обложкой ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: theme.gradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusXl),
                  topRight: Radius.circular(AppTheme.radiusXl),
                ),
              ),
              child: Row(
                children: [
                  // Иконка темы
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(theme.icon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  // Заголовок
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(poll.title,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, height: 1.3),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(DateFormat('dd.MM.yyyy').format(poll.createdAt),
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                      ],
                    ),
                  ),
                  // Таймер
                  Column(
                    children: [
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: Stack(
                          children: [
                            CircularProgressIndicator(
                              value: timerProgress,
                              backgroundColor: Colors.white.withOpacity(0.25),
                              color: daysLeft <= 1 ? Colors.redAccent : Colors.white,
                              strokeWidth: 3,
                            ),
                            Center(
                              child: Text(
                                '$daysLeft',
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('дн.',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  if (widget.isAdmin)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.white70, size: 20),
                      onPressed: () => _confirmDelete(context),
                    ),
                ],
              ),
            ),

            // ── Контент ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Описание
                  Text(poll.description,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5)),
                  const SizedBox(height: 16),

                  // Варианты ответа
                  ...poll.options.map((option) {
                    final count = poll.results[option] ?? 0;
                    final percent = totalVotes == 0 ? 0.0 : count / totalVotes;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(option,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: theme.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                ),
                                child: Text(
                                  '${(percent * 100).toStringAsFixed(0)}% ($count)',
                                  style: TextStyle(color: theme.color, fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AnimatedProgressBar(
                            percentage: percent,
                            height: 10,
                            backgroundColor: Colors.grey.withOpacity(0.12),
                            progressColor: theme.color,
                          ),
                          // Кнопка голосования
                          if (!hasVoted)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: GestureDetector(
                                onTap: _isProcessing ? null : () async {
                                  setState(() => _isProcessing = true);
                                  try {
                                    await widget.pollService.vote(poll.id, option, widget.userId);
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(e.toString())));
                                    }
                                  } finally {
                                    if (mounted) setState(() => _isProcessing = false);
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: theme.color.withOpacity(0.4)),
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                    color: theme.color.withOpacity(0.06),
                                  ),
                                  child: Center(
                                    child: _isProcessing
                                        ? SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                                color: theme.color, strokeWidth: 2))
                                        : Text('Проголосовать за «$option»',
                                            style: TextStyle(color: theme.color, fontWeight: FontWeight.w700, fontSize: 13)),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),

                  // Статус голосования
                  if (hasVoted)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.accentMint.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(color: AppTheme.accentMint.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded, color: AppTheme.accentMint, size: 18),
                          SizedBox(width: 8),
                          Text('Ваш голос учтён',
                              style: TextStyle(color: AppTheme.accentMint, fontWeight: FontWeight.w700, fontSize: 14)),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Футер
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.people_rounded, size: 16, color: theme.color),
                        const SizedBox(width: 8),
                        Text(
                          '$totalVotes проголосовало',
                          style: TextStyle(color: theme.color, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: theme.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            '${(totalVotes / 240 * 100).clamp(0, 100).toStringAsFixed(0)}% дома',
                            style: TextStyle(color: theme.color, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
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
}

class _PollTheme {
  final IconData icon;
  final Color color;
  final LinearGradient gradient;
  const _PollTheme(this.icon, this.color, this.gradient);
}
