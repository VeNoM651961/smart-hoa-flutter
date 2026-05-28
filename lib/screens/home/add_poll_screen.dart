import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/poll_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/poll_model.dart';
import '../../core/theme.dart';

class AddPollScreen extends StatefulWidget {
  const AddPollScreen({super.key});

  @override
  State<AddPollScreen> createState() => _AddPollScreenState();
}

class _AddPollScreenState extends State<AddPollScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  final _pollService = PollService();
  bool _isLoading = false;
  bool _allowMultiple = false;
  int _currentStep = 0;

  // Категории опросов
  final List<_PollCategory> _categories = [
    _PollCategory('Благоустройство', Icons.park_rounded, AppTheme.accentMint),
    _PollCategory('Безопасность', Icons.shield_rounded, AppTheme.accentBlue),
    _PollCategory('Услуги дома', Icons.home_repair_service_rounded, AppTheme.accentOrange),
    _PollCategory('Мероприятия', Icons.event_rounded, AppTheme.primaryPurple),
    _PollCategory('Финансы', Icons.account_balance_wallet_rounded, AppTheme.accentPink),
    _PollCategory('Другое', Icons.more_horiz_rounded, AppTheme.textSecondary),
  ];
  int _selectedCategory = 0;

  void _addOption() {
    setState(() => _optionControllers.add(TextEditingController()));
  }

  void _removeOption(int index) {
    if (_optionControllers.length > 2) {
      setState(() => _optionControllers.removeAt(index));
    }
  }

  Future<void> _submitPoll() async {
    final title = _titleController.text.trim();
    final desc = _descriptionController.text.trim();
    final options = _optionControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    final uniqueOptions = options.toSet().toList();

    if (title.isEmpty || uniqueOptions.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните заголовок и минимум 2 уникальных варианта ответа')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      final results = {for (var option in uniqueOptions) option: 0};

      final poll = PollModel(
        id: '',
        title: title,
        description: desc,
        createdAt: DateTime.now(),
        options: uniqueOptions,
        results: results,
        votedUsers: [],
        houseId: user?.houseId,
      );

      await _pollService.createPoll(poll);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Опрос успешно создан')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (var c in _optionControllers) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Создание опроса',
            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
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
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── Stepper indicator ─────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: _buildStepper(),
              ),
              // ── Content ──────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: _currentStep == 0 ? _buildStep1() : _buildStep2(),
                ),
              ),
              // ── Bottom button ────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: GestureDetector(
                  onTap: _isLoading ? null : () {
                    if (_currentStep == 0) {
                      if (_titleController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Введите заголовок опроса')));
                        return;
                      }
                      setState(() => _currentStep = 1);
                    } else {
                      _submitPoll();
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPurple.withOpacity(0.3),
                          blurRadius: 16, offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(height: 22, width: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(
                              _currentStep == 0 ? 'Далее' : 'Опубликовать опрос',
                              style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper() {
    return Row(
      children: [
        _stepCircle(0, 'Основная\nинформация'),
        Expanded(child: Container(height: 2,
          color: _currentStep >= 1 ? AppTheme.primaryPurple : Colors.grey.withOpacity(0.3))),
        _stepCircle(1, 'Вопросы'),
        Expanded(child: Container(height: 2,
          color: Colors.grey.withOpacity(0.3))),
        _stepCircle(2, 'Настройки\nи публикация'),
      ],
    );
  }

  Widget _stepCircle(int step, String label) {
    final isActive = _currentStep == step;
    final isCompleted = _currentStep > step;
    return GestureDetector(
      onTap: step < _currentStep ? () => setState(() => _currentStep = step) : null,
      child: Column(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: (isActive || isCompleted) ? AppTheme.primaryGradient : null,
              color: (!isActive && !isCompleted) ? Colors.grey.withOpacity(0.2) : null,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : Text('${step + 1}',
                      style: TextStyle(
                        color: isActive ? Colors.white : AppTheme.textMuted,
                        fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? AppTheme.primaryPurple : AppTheme.textMuted,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }

  // ── Step 1: Основная информация ─────────────────────────────────
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.poll_rounded, color: AppTheme.primaryPurple, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Новый опрос', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    SizedBox(height: 2),
                    Text('Создайте опрос для жителей вашего дома',
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Заголовок опроса
        _label('Заголовок опроса', required: true),
        const SizedBox(height: 8),
        _cardField(
          child: TextField(
            controller: _titleController,
            maxLength: 80,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Введите заголовок опроса',
              hintStyle: TextStyle(color: AppTheme.textMuted.withOpacity(0.6)),
              border: InputBorder.none, counterText: '', contentPadding: EdgeInsets.zero,
            ),
          ),
          trailing: Text('${_titleController.text.length}/80',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ),
        const SizedBox(height: 20),

        // Описание
        _label('Описание', subtitle: '(необязательно)'),
        const SizedBox(height: 8),
        _cardField(
          child: TextField(
            controller: _descriptionController,
            maxLines: 3, maxLength: 300,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.5),
            decoration: InputDecoration(
              hintText: 'Опишите цель опроса и дополнительную\nинформацию для участников',
              hintStyle: TextStyle(color: AppTheme.textMuted.withOpacity(0.6)),
              border: InputBorder.none, counterText: '', contentPadding: EdgeInsets.zero,
            ),
          ),
          trailing: Text('${_descriptionController.text.length}/300',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ),
        const SizedBox(height: 20),

        // Категория
        _label('Категория'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10, runSpacing: 10,
          children: List.generate(_categories.length, (i) {
            final cat = _categories[i];
            final isSelected = _selectedCategory == i;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: (MediaQuery.of(context).size.width - 52) / 3,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? cat.color.withOpacity(0.12) : Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? cat.color : Colors.white,
                    width: isSelected ? 2 : 1.5),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Column(
                  children: [
                    Icon(cat.icon, color: isSelected ? cat.color : AppTheme.textMuted, size: 26),
                    const SizedBox(height: 6),
                    Text(cat.label, textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? cat.color : AppTheme.textSecondary)),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── Step 2: Вопросы ─────────────────────────────────────────────
  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Вопросы опроса',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        const Text('Добавьте вопросы и варианты ответов',
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        const SizedBox(height: 16),

        // Варианты ответа
        ...List.generate(_optionControllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _optionControllers[index],
                      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Вариант ${index + 1}',
                        hintStyle: TextStyle(color: AppTheme.textMuted.withOpacity(0.6)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  if (_optionControllers.length > 2)
                    GestureDetector(
                      onTap: () => _removeOption(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.close, size: 18, color: AppTheme.textMuted.withOpacity(0.6)),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),

        // Добавить вариант
        GestureDetector(
          onTap: _addOption,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Text('+ ', style: TextStyle(color: AppTheme.primaryPurple, fontSize: 18, fontWeight: FontWeight.w600)),
                Text('Добавить вариант ответа',
                  style: TextStyle(color: AppTheme.primaryPurple, fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Разрешить несколько ответов
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Разрешить несколько ответов',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: _allowMultiple,
                  onChanged: (val) => setState(() => _allowMultiple = val),
                  activeColor: AppTheme.primaryPurple,
                  activeTrackColor: AppTheme.primaryPurple.withOpacity(0.3),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _label(String text, {bool required = false, String? subtitle}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, fontFamily: 'Inter'),
        children: [
          TextSpan(text: text),
          if (required) const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
          if (subtitle != null) TextSpan(text: ' $subtitle',
            style: TextStyle(fontWeight: FontWeight.w400, color: AppTheme.textMuted, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _cardField({required Widget child, Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: trailing != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [child, Align(alignment: Alignment.centerRight, child: trailing)],
            )
          : child,
    );
  }
}

class _PollCategory {
  final String label;
  final IconData icon;
  final Color color;
  const _PollCategory(this.label, this.icon, this.color);
}
