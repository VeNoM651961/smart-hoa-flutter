import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/request_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/request_model.dart';
import 'add_request_screen.dart';
import 'request_details_screen.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/glow_button.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/animated_card.dart';
import '../../widgets/skeleton_loader.dart';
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
  late final RequestService _requestService;
  String _activeFilter = 'all';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const _filters = [
    _Filter('all',         'Все',       null),
    _Filter('new',         'Новые',     AppTheme.statusNew),
    _Filter('in_progress', 'В работе',  AppTheme.statusInProgress),
    _Filter('done',        'Выполнено', AppTheme.statusDone),
    _Filter('rejected',    'Отклонено', AppTheme.statusRejected),
  ];

  @override
  void initState() {
    super.initState();
    _requestService = RequestService();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _isRefreshing = false);
  }

  List<RequestModel> _applyFilter(List<RequestModel> all) {
    var result = all;
    if (_activeFilter != 'all') {
      result = result.where((r) {
        if (_activeFilter == 'done') return r.status == 'done' || r.status == 'Решено';
        if (_activeFilter == 'in_progress') return r.status == 'in_progress' || r.status == 'В работе';
        if (_activeFilter == 'new') return r.status == 'new' || r.status == 'Новая';
        if (_activeFilter == 'rejected') return r.status == 'rejected' || r.status == 'Отклонено';
        return true;
      }).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((r) =>
          r.title.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.apartmentNumber.toLowerCase().contains(q)).toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final isAdmin = user?.role == 'admin';

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: !isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: GlowButton(
                label: 'Новая заявка',
                icon: Icons.add_rounded,
                gradient: AppTheme.primaryGradient,
                glowColor: AppTheme.primaryPurple,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddRequestScreen()),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SafeArea(
        child: StreamBuilder<List<RequestModel>>(
          stream: isAdmin
              ? _requestService.getAllRequests(houseId: user?.houseId)
              : _requestService.getMyRequests(user?.id ?? ''),
          builder: (context, snapshot) {
            Widget listContent;
            if (snapshot.hasError) {
              listContent = SliverFillRemaining(child: Center(child: Text('Ошибка: ${snapshot.error}')));
            } else if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              listContent = SliverToBoxAdapter(child: _buildSkeletons());
            } else {
              final filtered = _applyFilter(snapshot.data ?? []);
              if (filtered.isEmpty) {
                listContent = SliverFillRemaining(child: _buildEmpty());
              } else {
                listContent = SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 130),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => FadeInItem(
                        index: index,
                        child: _RequestCard(
                          request: filtered[index],
                          isAdmin: isAdmin,
                          user: user,
                          requestService: _requestService,
                        ),
                      ),
                      childCount: filtered.length,
                    ),
                  ),
                );
              }
            }

            return InstagramRefreshIndicator(
              isRefreshing: _isRefreshing,
              onRefresh: _handleRefresh,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                          child: Text(isAdmin ? 'Все заявки' : 'Мои заявки',
                              style: Theme.of(context).textTheme.displayMedium),
                        ),
                        _buildSearchBar(),
                        const SizedBox(height: 12),
                        _buildFilterChips(),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  listContent,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        borderRadius: AppTheme.radiusMd,
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Поиск заявок...',
            hintStyle: const TextStyle(color: AppTheme.textMuted),
            border: InputBorder.none,
            icon: const Icon(Icons.search_rounded, color: AppTheme.textMuted),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    })
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = _filters[i];
          final isActive = _activeFilter == f.key;
          final color = f.color ?? AppTheme.primaryPurple;
          return GestureDetector(
            onTap: () => setState(() => _activeFilter = f.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: isActive
                    ? LinearGradient(colors: [color, color.withOpacity(0.7)])
                    : null,
                color: isActive ? null : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                border: Border.all(
                    color: isActive ? Colors.transparent : color.withOpacity(0.3),
                    width: 1.5),
                boxShadow: isActive
                    ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]
                    : null,
              ),
              child: Text(
                f.label,
                style: TextStyle(
                    color: isActive ? Colors.white : color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSkeletons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: List.generate(3, (_) => const RequestCardSkeleton())),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.build_circle_rounded, size: 48, color: AppTheme.accentOrange),
          ),
          const SizedBox(height: 16),
          const Text('Заявок не найдено',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          const Text('Попробуйте изменить фильтр',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

class _Filter {
  final String key, label;
  final Color? color;
  const _Filter(this.key, this.label, this.color);
}

// ── Карточка заявки ──────────────────────────────────────────────────────────

class _RequestCard extends StatelessWidget {
  final RequestModel request;
  final bool isAdmin;
  final dynamic user;
  final RequestService requestService;

  const _RequestCard({
    required this.request,
    required this.isAdmin,
    required this.user,
    required this.requestService,
  });

  Color get _statusColor {
    switch (request.status.toLowerCase()) {
      case 'in_progress':
      case 'в работе':
        return AppTheme.statusInProgress;
      case 'done':
      case 'решено':
        return AppTheme.statusDone;
      case 'rejected':
      case 'отклонено':
        return AppTheme.statusRejected;
      default:
        return AppTheme.statusNew;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин. назад';
    if (diff.inHours < 24) return '${diff.inHours} ч. назад';
    if (diff.inDays < 7) return '${diff.inDays} д. назад';
    return DateFormat('dd.MM.yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      margin: const EdgeInsets.only(bottom: 16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RequestDetailsScreen(request: request, isAdmin: isAdmin),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.88),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: AppTheme.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // ── Цветная полоска ──────────────────────────────────────────
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_statusColor, _statusColor.withOpacity(0.5)],
                    ),
                  ),
                ),

                // ── Контент ──────────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Заголовок + статус
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                request.title,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(status: request.status, compact: true),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Описание
                        Text(
                          request.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                        ),

                        // Фото-превью
                        if (request.imageUrl != null) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            child: Image.network(
                              request.imageUrl!,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // Мета-информация
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, size: 12, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Кв. ${request.apartmentNumber} · ${request.residentName}',
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(_timeAgo(request.createdAt),
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                          ],
                        ),

                        const SizedBox(height: 10),
                        const Divider(color: Color(0x1A000000), height: 1),
                        const SizedBox(height: 10),

                        // Реакции + действия
                        Row(
                          children: [
                            _ReactionChip(icon: '👍', label: 'Подтверждаю', color: AppTheme.accentBlue),
                            const SizedBox(width: 8),
                            _ReactionChip(icon: '⚠️', label: 'Срочно', color: AppTheme.accentOrange),
                            const SizedBox(width: 8),
                            _ReactionChip(icon: '💬', label: 'Чат', color: AppTheme.primaryPurple),
                            const Spacer(),
                            if (isAdmin)
                              PopupMenuButton<String>(
                                onSelected: (newStatus) {
                                  requestService.updateRequestStatus(
                                    request.id, newStatus,
                                    oldStatus: request.status,
                                    userId: user?.id,
                                    userName: user?.fullName,
                                  );
                                },
                                icon: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryPurple.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.more_horiz_rounded,
                                      color: AppTheme.primaryPurple, size: 16),
                                ),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'new', child: Text('🔵 Новая')),
                                  const PopupMenuItem(value: 'in_progress', child: Text('🟡 В работе')),
                                  const PopupMenuItem(value: 'done', child: Text('🟢 Выполнено')),
                                  const PopupMenuItem(value: 'rejected', child: Text('🔴 Отклонено')),
                                ],
                              ),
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
}

class _ReactionChip extends StatefulWidget {
  final String icon, label;
  final Color color;
  const _ReactionChip({required this.icon, required this.label, required this.color});

  @override
  State<_ReactionChip> createState() => _ReactionChipState();
}

class _ReactionChipState extends State<_ReactionChip> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _active = !_active),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _active ? widget.color.withOpacity(0.15) : Colors.grey.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: _active ? widget.color.withOpacity(0.4) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.icon, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
