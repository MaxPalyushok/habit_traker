import 'package:flutter/material.dart';
import 'package:habit_traker/pages/data/mock_data.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Або трохи сірий фон, як на макеті для карток
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B72E4),
        title: const Text(
          'Статистика',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Синій фон трохи заходить на контент (опціонально), 
            // але тут простіше зробити білий фон і відступи
            
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Перемикач Тиждень / Місяць / Рік
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildTab('Тиждень', true),
                        _buildTab('Місяць', false),
                        _buildTab('Рік', false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Навігація по датах
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildArrowButton(Icons.arrow_back),
                      const Text(
                        '23-29 вересня 2025',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      _buildArrowButton(Icons.arrow_forward),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Зелена картка "Загальне виконання"
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5CB85C), // Зелений
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              '85%',
                              style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Загальне виконання',
                              style: TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ],
                        ),
                        const Icon(Icons.bar_chart, color: Colors.white54, size: 40),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Графік "Виконання по днях"
                  const Text('Виконання по днях', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.grey, blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: MockData.weeklyChart.map((data) => _buildBar(data)).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Список "Звички цього тижня"
                  const Text('Звички цього тижня', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...MockData.weeklyHabitsStats.map((habit) => _buildHabitStatCard(habit)),

                  const SizedBox(height: 24),

                  // Сітка "Деталі"
                  const Text('Деталі', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  // Реалізація сітки 2x2
                  Row(
                    children: [
                      Expanded(child: _buildDetailCard('23', 'Виконано звичок', Icons.task_alt)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildDetailCard('5', 'Ідеальні дні', Icons.star)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildDetailCard('12', 'Поточна серія', Icons.local_fire_department)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildDetailCard('3.5', 'Годин/день', Icons.timer)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Порівняння з минулим тижнем
                  const Text('Порівняння з минулим тижнем', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [BoxShadow(color: Colors.grey, blurRadius: 10)],
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < MockData.comparisonList.length; i++)
                          Column(
                            children: [
                              _buildComparisonRow(MockData.comparisonList[i]),
                              if (i != MockData.comparisonList.length - 1)
                                Divider(height: 1, color: Colors.grey.shade100),
                            ],
                          )
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String text, bool isSelected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6B72E4) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildArrowButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: Colors.black54),
    );
  }

  // Віджет одного стовпчика графіка
  Widget _buildBar(ChartData data) {
    return Column(
      children: [
        Container(
          height: 120, // Максимальна висота
          width: 16,
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: data.percent, // Висота залежить від відсотка
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF6B72E4), // Синій колір
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(data.day, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        const SizedBox(height: 4),
        Text(data.label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }

  Widget _buildHabitStatCard(HabitStat habit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.grey, blurRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.black54), 
              const SizedBox(width: 12),
              Expanded(
                child: Text(habit.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Прогрес бар
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: habit.percent,
              backgroundColor: Colors.grey.shade200,
              color: const Color(0xFF5CB85C), // Зелений
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(habit.progress, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildDetailCard(String value, String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.grey, blurRadius: 5)],
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: Colors.black87),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF6B72E4))),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(ComparisonItem item) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: item.isPositive ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: item.isPositive ? Colors.green : Colors.red,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


