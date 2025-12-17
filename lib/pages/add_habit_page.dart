import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:habit_traker/models/habit_model.dart';
import 'package:habit_traker/pages/providers/habits_provider.dart';

class AddHabitPage extends StatefulWidget {
  final Habit? habitToEdit; // Якщо null - створюємо нову, якщо є об'єкт - редагуємо

  const AddHabitPage({super.key, this.habitToEdit});

  @override
  State<AddHabitPage> createState() => _AddHabitPageState();
}

class _AddHabitPageState extends State<AddHabitPage> {
  // Контролери
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _goalController = TextEditingController();

  // Стан UI
  int _selectedIconIndex = 0;
  String _frequency = 'Щодня';
  bool _reminderEnabled = true;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);

  // Список іконок (повинен співпадати з тим, що ви використовуєте в інших місцях)
  final List<IconData> _icons = [
    Icons.water_drop,
    Icons.directions_run,
    Icons.menu_book,
    Icons.self_improvement,
    Icons.location_on,
    Icons.call,
    Icons.track_changes,
    Icons.fitness_center,
    Icons.eco,
    Icons.star,
    Icons.music_note,
    Icons.psychology,
  ];

  final List<String> _weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
  final List<bool> _selectedWeekDays = List.generate(7, (index) => true);

  @override
  void initState() {
    super.initState();
    // Якщо ми в режимі РЕДАГУВАННЯ - заповнюємо поля даними
    if (widget.habitToEdit != null) {
      final h = widget.habitToEdit!;
      _nameController.text = h.title;
      _descController.text = h.subtitle; // Використовуємо subtitle як опис
      // Спробуємо знайти індекс іконки
      try {
        final index = _icons.indexWhere((icon) => icon.codePoint == h.iconCode);
        _selectedIconIndex = index != -1 ? index : 0;
      } catch (_) {
        _selectedIconIndex = 0;
      }
      
      // Примітка: Інші поля (частота, час) можна також заповнити, 
      // якщо ви розширите модель Habit для їх зберігання.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _saveHabit() async {
    // 1. Валідація
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введіть назву звички')),
      );
      return;
    }

    // 2. Отримання поточного користувача
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Користувач не авторизований')),
      );
      return;
    }

    // 3. Підготовка даних
    // Якщо ми редагуємо, то subtitle беремо з полів, якщо ні - формуємо дефолтний
    String subtitleText = _descController.text;
    if (subtitleText.isEmpty && widget.habitToEdit == null) {
       subtitleText = _goalController.text.isNotEmpty 
          ? _goalController.text 
          : 'Нагадування о ${_selectedTime.format(context)}';
    }

    final habitData = Habit(
      id: widget.habitToEdit?.id, // Важливо: передаємо ID, якщо це редагування
      userId: user.uid,
      title: _nameController.text,
      subtitle: subtitleText,
      points: 10,
      isCompleted: widget.habitToEdit?.isCompleted ?? false,
      iconCode: _icons[_selectedIconIndex].codePoint,
      createdAt: widget.habitToEdit?.createdAt ?? DateTime.now(), // Зберігаємо дату створення
    );

    // 4. Виклик Провайдера
    final provider = Provider.of<HabitsProvider>(context, listen: false);
    bool success;

    if (widget.habitToEdit == null) {
      // Створення
      success = await provider.createHabit(habitData);
    } else {
      // Редагування
      success = await provider.editHabit(habitData);
    }

    // 5. Обробка результату
    if (!mounted) return;

    if (success) {
      Navigator.pop(context); // Успіх - закриваємо екран
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Помилка: ${provider.errorMessage}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6B72E4);
    // Слухаємо стан завантаження
    final isLoading = context.watch<HabitsProvider>().isLoading;
    final isEditing = widget.habitToEdit != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Редагувати звичку' : 'Додати звичку',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel("Назва звички"),
                _buildTextField(_nameController, "Наприклад: Випити 2л води"),
                const SizedBox(height: 16),

                _buildLabel("Опис (необов'язково)"),
                _buildTextField(_descController, "Додатковий опис вашої звички...", maxLines: 3),
                const SizedBox(height: 24),

                _buildLabel("Оберіть іконку"),
                _buildIconSelector(primaryColor),
                const SizedBox(height: 24),

                const Text("Налаштування частоти", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                _buildLabel("Як часто?"),
                _buildFrequencySelector(primaryColor),
                const SizedBox(height: 16),

                _buildLabel("Дні тижня"),
                _buildWeekDaysSelector(),
                const SizedBox(height: 24),

                _buildLabel("Час нагадування"),
                _buildReminderSwitch(),
                if (_reminderEnabled) _buildTimePicker(),
                const SizedBox(height: 24),

                _buildLabel("Ціль (необов'язково)"),
                _buildTextField(_goalController, "Наприклад: 30 днів поспіль"),
                const SizedBox(height: 32),

                // Блок попереднього перегляду
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Попередній перегляд", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                               Icon(_icons[_selectedIconIndex], size: 28, color: Colors.black),
                               const SizedBox(width: 16),
                               Expanded(
                                 child: Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                     Text(_nameController.text.isEmpty ? "Назва звички" : _nameController.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                     const SizedBox(height: 4),
                                     Text(
                                       _descController.text.isEmpty 
                                         ? (_goalController.text.isEmpty ? "Опис..." : _goalController.text) 
                                         : _descController.text, 
                                       style: const TextStyle(color: Colors.grey, fontSize: 14)
                                     ),
                                   ],
                                 ),
                               )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Кнопки
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isLoading ? null : () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text("Скасувати", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _saveHabit, // Викликаємо saveHabit
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          isEditing ? "Зберегти зміни" : "Створити звичку",
                          style: const TextStyle(fontWeight: FontWeight.bold)
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          
          // Індикатор завантаження на весь екран
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  // --- UI Components ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6B72E4))),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildIconSelector(Color primaryColor) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(_icons.length, (index) {
        final isSelected = _selectedIconIndex == index;
        return GestureDetector(
          onTap: () => setState(() => _selectedIconIndex = index),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? primaryColor : Colors.grey.shade300),
            ),
            child: Icon(
              _icons[index],
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFrequencySelector(Color primaryColor) {
    return Row(
      children: ['Щодня', 'Щотижня', 'Вибірково'].map((freq) {
        final isSelected = _frequency == freq;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ElevatedButton(
              onPressed: () => setState(() => _frequency = freq),
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? primaryColor : Colors.white,
                foregroundColor: isSelected ? Colors.white : Colors.black,
                elevation: 0,
                side: BorderSide(color: isSelected ? primaryColor : Colors.grey.shade300),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(freq, style: const TextStyle(fontSize: 12)),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeekDaysSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_weekDays.length, (index) {
        final isSelected = _selectedWeekDays[index];
        return GestureDetector(
          onTap: () => setState(() => _selectedWeekDays[index] = !isSelected),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF5CB85C) : const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _weekDays[index],
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.green.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildReminderSwitch() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Увімкнути нагадування", style: TextStyle(color: Colors.grey)),
        Switch(
          value: _reminderEnabled,
          onChanged: (v) => setState(() => _reminderEnabled = v),
        ),
      ],
    );
  }

  Widget _buildTimePicker() {
    return GestureDetector(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: _selectedTime,
        );
        if (picked != null && picked != _selectedTime) {
          setState(() {
            _selectedTime = picked;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedTime.format(context),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Icon(Icons.access_time, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}

