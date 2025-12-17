import 'package:flutter/material.dart';
import 'package:habit_traker/pages/data/mock_data.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B72E4),
        title: const Text(
          'Жовтень 2025', 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)
        ),
        centerTitle: true,
        elevation: 0,
        // PopupMenuButton прибрано
      ),
      body: Column(
        children: [
          // Синя плашка зверху (декоративна)
          Container(
            height: 10,
            color: const Color(0xFF6B72E4),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Статистика (Серії)
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('12', 'Поточна серія', const Color(0xFFFF6B4A), Icons.local_fire_department)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatCard('18', 'Найкраща серія', const Color(0xFFFFD541), Icons.emoji_events)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Календар GridView
                  _buildCalendarGrid(),

                  const SizedBox(height: 24),
                  
                  // Легенда (Ідеальний, Частково, Пропущено, Сьогодні)
                  _buildLegend(),

                  const SizedBox(height: 24),

                  // Картка "Сьогодні" (Статична, без кліків)
                  _buildDailySummaryCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Icon(icon, color: Colors.black26, size: 24),
          ),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekDays.map((d) => Text(d, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))).toList(),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: MockData.calendarDays.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final dayData = MockData.calendarDays[index];
            return _buildDayCell(dayData);
          },
        ),
      ],
    );
  }

  Widget _buildDayCell(DayData dayData) {
    Color bgColor;
    Color textColor = Colors.white;

    // Визначаємо колір фону
    switch (dayData.status) {
      case DayStatus.perfect:
        bgColor = const Color(0xFF5CB85C); // Зелений
        break;
      case DayStatus.partial:
        bgColor = const Color(0xFFFFB74D); // Помаранчевий
        break;
      case DayStatus.missed:
        bgColor = const Color(0xFFEF5350); // Червоний
        break;
      case DayStatus.none:
      default:
        bgColor = Colors.transparent;
        textColor = dayData.isFaded ? Colors.grey[300]! : Colors.grey[600]!;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        // Синя рамка для вибраного дня
        border: dayData.isSelected 
          ? Border.all(color: const Color(0xFF6B72E4), width: 2) 
          : null,
      ),
      alignment: Alignment.center,
      child: Text(
        dayData.day.toString(),
        style: TextStyle(
          color: textColor, 
          fontWeight: FontWeight.bold
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _legendItem(const Color(0xFF5CB85C), 'Ідеальний день'),
          _legendItem(const Color(0xFFFFB74D), 'Частково виконано'),
          _legendItem(const Color(0xFFEF5350), 'Пропущено'),
          _legendItemWithBorder('Сьогодні'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87)),
      ],
    );
  }
  
  // Окремий віджет легенди для "Сьогодні" (з рамкою)
  Widget _legendItemWithBorder(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12, 
          height: 12, 
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF6B72E4), width: 2),
            shape: BoxShape.circle
          )
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87)),
      ],
    );
  }

  Widget _buildDailySummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey,
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('3 жовтня (сьогодні)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _habitChip('Вода', true),
              _habitChip('Зарядка', true),
              _habitChip('Читання', true),
              _habitChip('Медитація', false), // false зробить її помаранчевою
            ],
          ),
          const SizedBox(height: 12),
          const Text('75% виконано', style: TextStyle(color: Color(0xFF6B72E4), fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _habitChip(String label, bool isCompleted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFF5CB85C) : const Color(0xFFFFB74D), // Зелений або помаранчевий
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if(isCompleted) ...[
            const Icon(Icons.check, color: Colors.white, size: 14), 
            const SizedBox(width: 4)
          ] else ...[
             // Для медитації на фото іконка інша (лотос), але ми використаємо дефолтну або порожню
             const Icon(Icons.self_improvement, color: Colors.white, size: 14),
             const SizedBox(width: 4)
          ],
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}


