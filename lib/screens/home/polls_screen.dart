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
import '../../widgets/animated_press_button.dart';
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
    
    try {
      await Future.delayed(const Duration(milliseconds: 1500));
      
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Список голосований обновлён', textAlign: TextAlign.center),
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
    final pollService = PollService();
    final authService = Provider.of<AuthProvider>(context);
    final user = authService.currentUser;
    final isAdmin = user?.role == 'admin';

    return Scaffold(
      backgroundColor: Colors.transparent, // Фон из HomeScreen
      body: StreamBuilder<List<PollModel>>(
        stream: pollService.getPolls(houseId: user?.houseId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.how_to_vote_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Голосований пока нет', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          final pollList = snapshot.data!;
          return InstagramRefreshIndicator(
            isRefreshing: _isRefreshing,
            onRefresh: _handleRefresh,
            child: ListView.builder(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.only(top: 16, bottom: 100, left: 16, right: 16),
              itemCount: pollList.length,
              itemBuilder: (context, index) {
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
            ),
          );
        },
      ),
      floatingActionButton: isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: AnimatedPressButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddPollScreen()),
                  );
                },
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.4),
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
                    Text('Новый опрос', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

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

  void _confirmDelete(BuildContext context, String pollId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удаление'),
        content: const Text('Удалить голосование?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () {
              widget.pollService.deletePoll(pollId);
              Navigator.pop(context);
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final poll = widget.poll;
    final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(poll.createdAt);
    final hasVoted = poll.votedUsers.contains(widget.userId);
    final totalVotes = poll.votedUsers.length;

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    poll.title,
                    style: AppTheme.lightTheme.textTheme.titleLarge,
                  ),
                ),
                if (widget.isAdmin)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    onPressed: () => _confirmDelete(context, poll.id),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              poll.description,
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            ...poll.options.map((option) {
              final count = poll.results[option] ?? 0;
              final percent = totalVotes == 0 ? 0.0 : (count / totalVotes);
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(option, style: const TextStyle(fontWeight: FontWeight.w500))),
                        Text('$count (${(percent * 100).toStringAsFixed(1)}%)'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedProgressBar(
                      percentage: percent,
                      height: 12,
                      backgroundColor: Colors.white.withOpacity(0.5),
                      progressColor: AppTheme.primaryPurple,
                    ),
                    if (!hasVoted)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: AnimatedPressButton(
                          onPressed: _isProcessing 
                            ? () {} 
                            : () async {
                                setState(() { _isProcessing = true; });
                                try {
                                  await widget.pollService.vote(poll.id, option, widget.userId);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() { _isProcessing = false; });
                                  }
                                }
                              },
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          child: Center(
                            child: _isProcessing 
                                ? const SizedBox(
                                    height: 16, 
                                    width: 16, 
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryPurple)
                                  ) 
                                : const Text('Голосовать', style: TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 16),
            if (hasVoted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.successGreen, size: 20),
                    SizedBox(width: 8),
                    Text('Ваш голос учтен', style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade300),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Проголосовало: $totalVotes',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Text(
                  formattedDate,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      );
  }
}
