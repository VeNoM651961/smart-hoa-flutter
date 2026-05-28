import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_hoa/providers/auth_provider.dart';
import '../../core/theme.dart';
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _entranceController = TextEditingController();
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _apartmentController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _register() async {
    final password = _passwordController.text.trim();
    
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите ваше ФИО')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль слишком короткий (минимум 6 символов)')),
      );
      return;
    }
    
    if (!password.contains(RegExp(r'[0-9]')) || !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль слишком легкий. Добавьте цифры и спецсимволы (например &\$*)')),
      );
      return;
    }

    final authService = Provider.of<AuthProvider>(context, listen: false);
    final error = await authService.register(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      fullName: _nameController.text.trim(),
      apartmentNumber: _apartmentController.text.trim(),
      entrance: _entranceController.text.trim().isNotEmpty ? _entranceController.text.trim() : null,
      houseId: 'default_house', // Жестко задан для одного ЖК
      isAdmin: _isAdmin,
    );

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } else if (mounted) {
       Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthProvider>(context).isLoading;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
        title: const Text('Регистрация'),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ФИО
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'ФИО', prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 16),

              // Подъезд и Квартира в одной строке
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _entranceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Подъезд',
                        prefixIcon: Icon(Icons.door_sliding_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _apartmentController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Квартира',
                        prefixIcon: Icon(Icons.door_front_door_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Электронная почта', prefixIcon: Icon(Icons.email_outlined)),
              ),
              const SizedBox(height: 16),

              // Пароль
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Пароль', prefixIcon: Icon(Icons.lock_outline)),
              ),
              const SizedBox(height: 16),

              // Админ-переключатель
              SwitchListTile(
                title: const Text("Регистрировать как Председателя ОСИ?"),
                value: _isAdmin,
                onChanged: (val) {
                  setState(() {
                    _isAdmin = val;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Кнопка регистрации
              ElevatedButton(
                onPressed: isLoading ? null : _register,
                child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Зарегистрироваться'),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
