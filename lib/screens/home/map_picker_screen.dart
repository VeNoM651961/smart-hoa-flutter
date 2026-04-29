import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/glass_container.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  Offset? _selectedPosition;
  
  // Размеры оригинального изображения (примерные, позже заменим на реальный план)
  final double _imageWidth = 1000;
  final double _imageHeight = 1000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Укажите место проблемы'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_selectedPosition != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context, _selectedPosition);
              },
              child: const Text('Готово', style: TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GlassContainer(
                padding: const EdgeInsets.all(12),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.primaryPurple),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Приблизьте карту и нажмите на место, где находится проблема.',
                        style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: GestureDetector(
                      onTapUp: (TapUpDetails details) {
                        setState(() {
                          // Сохраняем относительные координаты (от 0.0 до 1.0)
                          _selectedPosition = Offset(
                            details.localPosition.dx / _imageWidth,
                            details.localPosition.dy / _imageHeight,
                          );
                        });
                      },
                      child: Stack(
                        children: [
                          // План ЖК (заглушка)
                          Image.asset(
                            'assets/images/map_plan.png', // Локальный генплан
                            width: _imageWidth,
                            height: _imageHeight,
                            fit: BoxFit.contain,
                          ),
                          
                          // Маркер
                          if (_selectedPosition != null)
                            Positioned(
                              left: _selectedPosition!.dx * _imageWidth - 24, // -24 чтобы отцентрировать иконку (размер 48)
                              top: _selectedPosition!.dy * _imageHeight - 48, // -48 чтобы низ пина указывал на точку
                              child: const Icon(
                                Icons.location_on,
                                color: AppTheme.accentRed,
                                size: 48,
                                shadows: [
                                  Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedPosition != null ? FloatingActionButton.extended(
        onPressed: () {
          Navigator.pop(context, _selectedPosition);
        },
        backgroundColor: AppTheme.primaryPurple,
        icon: const Icon(Icons.check, color: Colors.white),
        label: const Text('Подтвердить', style: TextStyle(color: Colors.white)),
      ) : null,
    );
  }
}
