import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/news_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/news_model.dart';
import 'add_news_screen.dart';
import 'add_request_screen.dart';
import '../../widgets/fade_in_item.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/glow_button.dart';
import '../../widgets/animated_card.dart';
import '../../core/theme.dart';

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  @override
  Widget build(BuildContext context) {
    final newsService = NewsService();
    final authService = Provider.of<AuthProvider>(context);
    final user = authService.currentUser;
    final isAdmin = user?.role == 'admin';

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 100.0),
              child: GlowButton(
                label: 'Новость',
                icon: Icons.add,
                gradient: AppTheme.primaryGradient,
                glowColor: AppTheme.primaryPurple,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddNewsScreen()),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: StreamBuilder<List<NewsModel>>(
        stream: newsService.getNews(houseId: isAdmin ? null : user?.houseId),
        builder: (context, snapshot) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              // ── Hero Header ──────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: _HeroHeader(user: user, newsCount: snapshot.data?.length ?? 0),
              ),

              // ── Быстрые действия ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: _QuickActions(isAdmin: isAdmin),
              ),

              // ── Виджет статуса дома ──────────────────────────────────────────
              const SliverToBoxAdapter(child: _HouseStatusWidget()),

              // ── Заголовок ленты ──────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Последние новости',
                          style: Theme.of(context).textTheme.titleLarge),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Все →',
                            style: TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Новости ──────────────────────────────────────────────────────
              if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData)
                SliverToBoxAdapter(child: _buildSkeletonList())
              else if (!snapshot.hasData || snapshot.data!.isEmpty)
                const SliverToBoxAdapter(child: _EmptyNews())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final news = snapshot.data![index];
                        return FadeInItem(
                          index: index,
                          child: _NewsCard(
                            news: news,
                            isAdmin: isAdmin,
                            newsService: newsService,
                          ),
                        );
                      },
                      childCount: snapshot.data!.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkeletonList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(3, (i) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
        )),
      ),
    );
  }
}

// ── Hero Header ──────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final dynamic user;
  final int newsCount;

  const _HeroHeader({this.user, required this.newsCount});

  @override
  Widget build(BuildContext context) {
    final name = (user?.fullName ?? 'Житель').split(' ').first;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$name! 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Умное ОСИ · Ваш дом',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Статус-плашки
              Row(
                children: [
                  _StatChip(label: '$newsCount новостей', icon: Icons.newspaper_rounded, color: Colors.white),
                  const SizedBox(width: 10),
                  _StatChip(label: '1 голосование', icon: Icons.how_to_vote_rounded, color: const Color(0xFFBFDBFE)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatChip({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── Быстрые действия ─────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  final bool isAdmin;
  const _QuickActions({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _Action('Заявка', Icons.build_circle_rounded, AppTheme.accentOrange,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRequestScreen()))),
      _Action('Опросы', Icons.how_to_vote_rounded, AppTheme.primaryPurple, () {}),
      _Action('Оплата', Icons.credit_card_rounded, AppTheme.accentMint,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _ComingSoonScreen(title: 'Оплата', icon: Icons.credit_card_rounded)))),
      _Action('Карта', Icons.map_rounded, AppTheme.accentBlue, () {}),
      _Action('Чат', Icons.chat_bubble_rounded, AppTheme.accentPink,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _ComingSoonScreen(title: 'Чат дома', icon: Icons.chat_bubble_rounded)))),
      _Action('Камеры', Icons.videocam_rounded, const Color(0xFF8B5CF6),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _ComingSoonScreen(title: 'Камеры', icon: Icons.videocam_rounded)))),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text('Быстрые действия', style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: actions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final a = actions[i];
              return AnimatedCard(
                onTap: a.onTap,
                child: Container(
                  width: 72,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    boxShadow: AppTheme.softShadow,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: a.color.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(a.icon, color: a.color, size: 20),
                      ),
                      const SizedBox(height: 6),
                      Text(a.label,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _Action {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _Action(this.label, this.icon, this.color, this.onTap);
}

// ── Виджет статуса дома ──────────────────────────────────────────────────────

class _HouseStatusWidget extends StatelessWidget {
  const _HouseStatusWidget();

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatusItem('Лифт',    Icons.elevator_rounded,   AppTheme.accentMint,   'Работает'),
      _StatusItem('Вода',    Icons.water_drop_rounded,  AppTheme.accentBlue,   'Включена'),
      _StatusItem('Уборка',  Icons.cleaning_services_rounded, AppTheme.accentOrange, 'Сегодня'),
      _StatusItem('Камеры',  Icons.videocam_rounded,    AppTheme.primaryPurple, 'Онлайн'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text('Статус дома', style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final it = items[i];
              return Container(
                width: 110,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: it.color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: it.color.withOpacity(0.25), width: 1.5),
                  boxShadow: [BoxShadow(color: it.color.withOpacity(0.1), blurRadius: 12)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(it.icon, color: it.color, size: 16),
                        const SizedBox(width: 6),
                        Text(it.label,
                            style: TextStyle(color: it.color, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: it.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      ),
                      child: Text(it.status,
                          style: TextStyle(color: it.color, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _StatusItem {
  final String label, status;
  final IconData icon;
  final Color color;
  const _StatusItem(this.label, this.icon, this.color, this.status);
}

// ── Карточка новости ─────────────────────────────────────────────────────────

class _NewsCard extends StatelessWidget {
  final NewsModel news;
  final bool isAdmin;
  final NewsService newsService;

  const _NewsCard({required this.news, required this.isAdmin, required this.newsService});

  Color get _categoryColor {
    final t = news.title.toLowerCase();
    if (t.contains('вод') || t.contains('авар')) return AppTheme.accentBlue;
    if (t.contains('отключ')) return AppTheme.accentOrange;
    if (t.contains('соб') || t.contains('жил')) return AppTheme.primaryPurple;
    if (t.contains('убор') || t.contains('доств')) return AppTheme.accentMint;
    return AppTheme.accentPink;
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин. назад';
    if (diff.inHours < 24) return '${diff.inHours} ч. назад';
    return DateFormat('dd.MM.yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        padding: EdgeInsets.zero,
        borderRadius: AppTheme.radiusLg,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Цветная полоска слева
                Container(width: 4, color: _categoryColor),
                // Контент
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Аватар автора
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _categoryColor.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  news.authorName.isNotEmpty ? news.authorName[0].toUpperCase() : 'A',
                                  style: TextStyle(color: _categoryColor, fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(news.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(news.authorName,
                                      style: const TextStyle(
                                          color: AppTheme.textSecondary, fontSize: 12)),
                                ],
                              ),
                            ),
                            if (isAdmin)
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent, size: 20),
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                onPressed: () => _confirmDelete(context),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          news.content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded,
                                size: 12, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Text(_timeAgo(news.createdAt),
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удаление'),
        content: const Text('Удалить эту новость?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () {
              newsService.deleteNews(news.id);
              Navigator.pop(ctx);
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}

class _EmptyNews extends StatelessWidget {
  const _EmptyNews();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.newspaper_rounded,
                size: 48, color: AppTheme.primaryPurple),
          ),
          const SizedBox(height: 16),
          const Text('Новостей пока нет',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          const Text('Следите за обновлениями',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

// ── Coming Soon Screen ────────────────────────────────────────────────────────

class _ComingSoonScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const _ComingSoonScreen({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppTheme.textPrimary),
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: AppTheme.purpleGlow,
                ),
                child: Icon(icon, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 28),
              Text(title,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              const SizedBox(height: 12),
              const Text('Скоро будет доступно',
                  style: TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              const Text('Мы работаем над этой функцией',
                  style: TextStyle(fontSize: 14, color: AppTheme.textMuted)),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_rounded, color: AppTheme.primaryPurple, size: 16),
                    SizedBox(width: 8),
                    Text('Уведомим при запуске',
                        style: TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
