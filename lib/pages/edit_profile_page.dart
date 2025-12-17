import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:habit_traker/pages/providers/user_provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  final _timezoneController = TextEditingController(text: 'Київ (UTC+2)');

  bool _pushEnabled = true;
  bool _emailEnabled = false;
  bool _soundEnabled = true;
  bool _darkMode = false;
  bool _analytics = true;
  bool _backup = true;

  @override
  void initState() {
    super.initState();
    // Отримуємо поточні дані з провайдера
    final userProvider = context.read<UserProvider>();
    _nameController = TextEditingController(text: userProvider.displayName);
    _bioController = TextEditingController(text: userProvider.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _timezoneController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    // Оновлюємо дані в провайдері
    context.read<UserProvider>().updateUserData(
      name: _nameController.text,
      bio: _bioController.text,
    );
    Navigator.pop(context);
  }

  Future<void> _pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        await context.read<UserProvider>().updateProfileImage(
              userId,
              File(image.path),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6B72E4);
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          children: [
            Text('Налаштування', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('профілю', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: TextButton(
              onPressed: _saveChanges,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Зберегти', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
        toolbarHeight: 80,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF535AC8),
                    backgroundImage: userProvider.photoUrl != null ? NetworkImage(userProvider.photoUrl!) : null,
                    child: userProvider.isUploading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : (userProvider.photoUrl == null ? const Icon(Icons.person, size: 50, color: Colors.black) : null),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickAndUploadImage,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: primaryColor, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildLabel("Ім'я користувача"),
            _buildTextField(_nameController),
            const SizedBox(height: 16),
            _buildLabel("Біографія (необов'язково)"),
            _buildTextField(_bioController, maxLines: 3),
            const SizedBox(height: 16),
            _buildLabel("Часовий пояс"),
            _buildTextField(_timezoneController),
            const SizedBox(height: 32),
            const Text("Нагадування", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              decoration: _sectionDecoration(),
              child: Column(
                children: [
                  _buildSwitch("Push-нагадування", "Отримувати сповіщення на телефон", _pushEnabled, (v) => setState(() => _pushEnabled = v)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildSwitch("Нагадування по емейлу", "Отримувати щоденні звіти на пошту", _emailEnabled, (v) => setState(() => _emailEnabled = v)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildSwitch("Звуки нагадувань", "Відтворювати звук при нагадуванні", _soundEnabled, (v) => setState(() => _soundEnabled = v)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text("Загальні", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              decoration: _sectionDecoration(),
              child: Column(
                children: [
                  _buildSwitch("Темна тема", "Використовувати темну кольорову схему", _darkMode, (v) => setState(() => _darkMode = v)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildSwitch("Аналітика", "Допомогти покращити додаток", _analytics, (v) => setState(() => _analytics = v)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildSwitch("Автоматичне резервне копіювання", "Зберігати дані в хмарі", _backup, (v) => setState(() => _backup = v)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Небезпечна зона", style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildDangerButton("Скинути всю статистику"),
                  const SizedBox(height: 12),
                  _buildDangerButton("Видалити всі звички"),
                  const SizedBox(height: 12),
                  _buildDangerButton("Видалити акаунт", filled: true),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text("Зберегти зміни", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  BoxDecoration _sectionDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.grey.shade200),
    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
  );

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0, left: 4),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
  );

  Widget _buildTextField(TextEditingController controller, {int maxLines = 1}) => TextField(
    controller: controller,
    maxLines: maxLines,
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6B72E4))),
      filled: true,
      fillColor: Colors.white,
    ),
  );

  Widget _buildSwitch(String title, String subtitle, bool value, Function(bool) onChanged) => SwitchListTile(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
    value: value,
    onChanged: onChanged,
    activeColor: const Color(0xFF4CAF50),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );

  Widget _buildDangerButton(String text, {bool filled = false}) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        backgroundColor: filled ? const Color(0xFFFFCDD2).withOpacity(0.4) : Colors.transparent,
        side: const BorderSide(color: Color(0xFFEF5350)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, style: const TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
    ),
  );
}


