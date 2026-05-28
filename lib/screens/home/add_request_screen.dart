import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/request_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/request_model.dart';
import 'map_picker_screen.dart';
import '../../core/theme.dart';

class AddRequestScreen extends StatefulWidget {
  const AddRequestScreen({super.key});

  @override
  State<AddRequestScreen> createState() => _AddRequestScreenState();
}

class _AddRequestScreenState extends State<AddRequestScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requestService = RequestService();
  bool _isLoading = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  Offset? _selectedLocation;
  int _selectedCategory = 0;

  final List<_RequestCategory> _categories = [
    _RequestCategory('Сантехника', Icons.plumbing_rounded, AppTheme.accentBlue),
    _RequestCategory('Электрика', Icons.electrical_services_rounded, AppTheme.accentOrange),
    _RequestCategory('Уборка', Icons.cleaning_services_rounded, AppTheme.accentMint),
    _RequestCategory('Лифт', Icons.elevator_rounded, AppTheme.primaryPurple),
    _RequestCategory('Благоустройство', Icons.park_rounded, AppTheme.accentMint),
    _RequestCategory('Другое', Icons.more_horiz_rounded, AppTheme.textSecondary),
  ];

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка выбора фото: $e')));
      }
    }
  }

  Future<void> _submitRequest() async {
    if (_titleController.text.trim().isEmpty || _descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля')),
      );
      return;
    }

    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пожалуйста, укажите место проблемы на карте')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      String requestId = _requestService.getNewRequestId();
      String? imageUrl;

      if (_imageFile != null) {
        imageUrl = await _requestService.uploadRequestImage(_imageFile!, requestId);
      }

      final request = RequestModel(
        id: requestId, 
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: 'new',
        createdAt: DateTime.now(),
        residentId: user?.id ?? '',
        residentName: user?.fullName ?? 'Неизвестно',
        apartmentNumber: user?.apartmentNumber ?? '',
        imageUrl: imageUrl,
        houseId: user?.houseId ?? 'default_house',
        mapX: _selectedLocation?.dx,
        mapY: _selectedLocation?.dy,
      );

      await _requestService.createRequest(request, docId: requestId, userName: user?.fullName);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заявка успешно создана')),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Новая заявка',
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
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header card ──────────────────────────────────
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Что случилось?',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                            const SizedBox(height: 4),
                            Text('Опишите проблему, чтобы мы могли\nбыстрее решить её',
                              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.accentMint.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.assignment_rounded, color: AppTheme.accentMint, size: 32),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Категория заявки ────────────────────────────
                _label('Категория заявки'),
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
                const SizedBox(height: 20),

                // ── Тема ────────────────────────────────────────
                _label('Краткое описание'),
                const SizedBox(height: 8),
                _cardField(
                  child: TextField(
                    controller: _titleController,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Например: Протечка трубы в подвале',
                      hintStyle: TextStyle(color: AppTheme.textMuted.withOpacity(0.6)),
                      border: InputBorder.none, contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Описание ────────────────────────────────────
                _label('Описание'),
                const SizedBox(height: 8),
                _cardField(
                  child: TextField(
                    controller: _descriptionController,
                    maxLines: 4, minLines: 3,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.5),
                    decoration: InputDecoration(
                      hintText: 'Подробно опишите проблему...',
                      hintStyle: TextStyle(color: AppTheme.textMuted.withOpacity(0.6)),
                      border: InputBorder.none, contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Фото ────────────────────────────────────────
                if (_imageFile != null) ...[
                  Stack(
                    children: [
                      Container(
                        width: double.infinity, height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(_imageFile!, fit: BoxFit.cover),
                        ),
                      ),
                      Positioned(
                        top: 8, right: 8,
                        child: GestureDetector(
                          onTap: () => setState(() => _imageFile = null),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                            child: const Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.15), width: 1.5),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_rounded, color: AppTheme.accentMint, size: 20),
                          const SizedBox(width: 8),
                          const Text('Прикрепить фото',
                            style: TextStyle(color: AppTheme.accentMint, fontWeight: FontWeight.w600, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // ── Адрес ───────────────────────────────────────
                _label('Адрес'),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push<Offset>(
                      context, MaterialPageRoute(builder: (_) => const MapPickerScreen()));
                    if (result != null) setState(() => _selectedLocation = result);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: _selectedLocation != null
                          ? AppTheme.accentMint.withOpacity(0.08)
                          : Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedLocation != null
                            ? AppTheme.accentMint.withOpacity(0.3)
                            : Colors.white, width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedLocation != null ? Icons.location_on : Icons.location_on_outlined,
                          color: _selectedLocation != null ? AppTheme.accentMint : AppTheme.textMuted, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _selectedLocation != null ? 'Место указано на карте' : 'Выберите адрес',
                            style: TextStyle(
                              color: _selectedLocation != null ? AppTheme.accentMint : AppTheme.textSecondary,
                              fontSize: 14, fontWeight: FontWeight.w500)),
                        ),
                        Icon(Icons.chevron_right_rounded,
                          color: _selectedLocation != null ? AppTheme.accentMint : AppTheme.textMuted, size: 22),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Контакт для связи ───────────────────────────
                _label('Контакт для связи'),
                const SizedBox(height: 8),
                _cardField(
                  child: Row(
                    children: [
                      const Icon(Icons.phone_outlined, color: AppTheme.textMuted, size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          user?.fullName ?? '+7 (XXX) XXX-XX-XX',
                          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 22),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ── Кнопка отправки ─────────────────────────────
                GestureDetector(
                  onTap: _isLoading ? null : _submitRequest,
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
                          : const Text('Отправить заявку',
                              style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary));
  }

  Widget _cardField({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class _RequestCategory {
  final String label;
  final IconData icon;
  final Color color;
  const _RequestCategory(this.label, this.icon, this.color);
}
