import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/request_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/request_model.dart';
import 'map_picker_screen.dart';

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

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка выбора фото: \$e')));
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

    setState(() {
      _isLoading = true;
    });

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новая заявка'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Краткое описание (Тема)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _descriptionController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  labelText: 'Подробное описание проблемы',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_imageFile != null)
              Stack(
                alignment: Alignment.topRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _imageFile!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        _imageFile = null;
                      });
                    },
                  ),
                ],
              ),
            if (_imageFile == null)
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text('Прикрепить фото'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            const SizedBox(height: 16),
            
            // Кнопка выбора места на карте
            OutlinedButton.icon(
              onPressed: () async {
                final result = await Navigator.push<Offset>(
                  context,
                  MaterialPageRoute(builder: (_) => const MapPickerScreen()),
                );
                if (result != null) {
                  setState(() {
                    _selectedLocation = result;
                  });
                }
              },
              icon: Icon(_selectedLocation != null ? Icons.location_on : Icons.map_outlined, 
                         color: _selectedLocation != null ? Colors.red : Colors.blue.shade800),
              label: Text(_selectedLocation != null ? 'Место указано на карте' : 'Указать на карте (Обязательно)'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(color: _selectedLocation != null ? Colors.green : Colors.blue.shade800),
                foregroundColor: _selectedLocation != null ? Colors.green : Colors.blue.shade800,
              ),
            ),
            
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Создать заявку', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
