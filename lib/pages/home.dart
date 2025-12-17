import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:habit_traker/models/habit_model.dart';
import 'package:habit_traker/pages/add_habit_page.dart';
import 'package:habit_traker/services/firestore_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Функція для форматування дати у шапці
  String getFormattedDate(DateTime date) {
    const List<String> months = [
      'січня', 'лютого', 'березня', 'квітня', 'травня', 'червня',
      'липня', 'серпня', 'вересня', 'жовтня', 'листопада', 'грудня'
    ];
    const List<String> weekdays = [
      'Понеділок', 'Вівторок', 'Середа', 'Четвер', 'П\'ятниця', 'Субота', 'Неділя'
    ];

    String weekday = weekdays[date.weekday - 1];
    String day = date.day.toString();
    String month = months[date.month - 1];
    String year = date.year.toString();

    return '$weekday, $day $month $year';
  }

  // Перехід на екран створення (без параметрів)
  void _addNewHabit() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddHabitPage()),
    );
  }

  // Зміна статусу виконання (записується в базу)
  void _toggleHabit(Habit habit) {
    if (habit.id != null) {
      _firestoreService.toggleHabitCompletion(habit.id!, habit.isCompleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String currentDate = getFormattedDate(DateTime.now());
    final Color primaryColor = const Color(0xFF6B72E4);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false, 
        title: Column(
          children: [
            const Text(
              'Сьогодні',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              currentDate,
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 80,
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Кнопка додавання
            ElevatedButton.icon(
              onPressed: _addNewHabit,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Додати нову звичку'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            
            // Список звичок з бази даних (StreamBuilder)
            Expanded(
              child: StreamBuilder<List<Habit>>(
                stream: _firestoreService.getUserHabits(_userId),
                builder: (context, snapshot) {
                  // Стан завантаження
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  // Стан помилки
                  if (snapshot.hasError) {
                    return Center(child: Text('Помилка: ${snapshot.error}'));
                  }

                  final habits = snapshot.data ?? [];

                  // Якщо список порожній
                  if (habits.isEmpty) {
                    return const Center(
                      child: Text(
                        'У вас ще немає звичок.\nСтворіть першу!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    );
                  }

                  // Побудова списку
                  return ListView.builder(
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      
                      return GestureDetector(
                        // Коротке натискання -> Відмітити виконання
                        onTap: () => _toggleHabit(habit),
                        
                        // Довге натискання -> Редагувати
                        onLongPress: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddHabitPage(habitToEdit: habit),
                            ),
                          );
                        },

                        child: HabitCard(
                          title: habit.title,
                          subtitle: habit.subtitle,
                          points: habit.points,
                          isCompleted: habit.isCompleted,
                          icon: habit.icon, // Геттер з моделі
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Віджет картки звички
class HabitCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int points;
  final bool isCompleted;
  final IconData icon;

  const HabitCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.points,
    required this.isCompleted,
    this.icon = Icons.task_alt,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: isCompleted ? const Color(0xFF5CB85C) : Colors.grey[100],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Іконка
            Icon(
              isCompleted ? Icons.check_circle : icon,
              color: isCompleted ? Colors.white : Colors.black54,
              size: 28,
            ),
            const SizedBox(width: 16),
            
            // Текст (Назва та Опис)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                      decorationColor: Colors.white,
                      color: isCompleted ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: isCompleted ? Colors.white.withOpacity(0.9) : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            
            // Бали (Вогник)
            Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: isCompleted ? Colors.white : Colors.black,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  points.toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isCompleted ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

