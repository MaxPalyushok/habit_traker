import 'package:flutter/material.dart';

enum DayStatus { perfect, partial, missed, none }

class DayData {
  final int day;
  final DayStatus status;
  final bool isSelected;
  final bool isFaded;

  DayData({
    required this.day,
    required this.status,
    this.isSelected = false,
    this.isFaded = false,
  });
}

class Friend {
  final String name;
  final int streakDays;
  final List<String> habits;

  Friend({
    required this.name, 
    required this.streakDays, 
    required this.habits
  });
}

class RankingItem {
  final int rank;
  final String name;
  final int percentage;
  final bool isMe;

  RankingItem({
    required this.rank, 
    required this.name, 
    required this.percentage, 
    this.isMe = false
  });
}

class Suggestion {
  final String name;
  final int mutualFriends;

  Suggestion({required this.name, required this.mutualFriends});
}


class ChartData {
  final String day;
  final double percent;
  final String label;

  ChartData(this.day, this.percent, this.label);
}

class HabitStat {
  final String title;
  final String progress;
  final double percent;
  final bool isCompleted;

  HabitStat({
    required this.title,
    required this.progress,
    required this.percent,
    this.isCompleted = false,
  });
}

class DetailStat {
  final String value = '';
  final String title = '';
}

class ComparisonItem {
  final String title;
  final String value;
  final bool isPositive;

  ComparisonItem({required this.title, required this.value, required this.isPositive});
}

class Achievement {
  final String title;
  final IconData icon;
  final bool isUnlocked;

  Achievement({required this.title, required this.icon, this.isUnlocked = false});
}

class ProfileStatItem {
  final String label;
  final String value;
  
  ProfileStatItem({required this.label, required this.value});
}

class SettingOption {
  final String title;
  final IconData icon;

  SettingOption({required this.title, required this.icon});
}

class MockData {
  
  static List<DayData> calendarDays = [
    DayData(day: 30, status: DayStatus.none, isFaded: true),
    DayData(day: 1, status: DayStatus.perfect),
    DayData(day: 2, status: DayStatus.perfect),
    DayData(day: 3, status: DayStatus.partial, isSelected: true),
    DayData(day: 4, status: DayStatus.none),
    DayData(day: 5, status: DayStatus.none),
    DayData(day: 6, status: DayStatus.none),
    DayData(day: 7, status: DayStatus.none),
    DayData(day: 8, status: DayStatus.perfect),
    DayData(day: 9, status: DayStatus.perfect),
    DayData(day: 10, status: DayStatus.perfect),
    DayData(day: 11, status: DayStatus.perfect),
    DayData(day: 12, status: DayStatus.partial),
    DayData(day: 13, status: DayStatus.perfect),
    DayData(day: 14, status: DayStatus.perfect),
    DayData(day: 15, status: DayStatus.perfect),
    DayData(day: 16, status: DayStatus.perfect),
    DayData(day: 17, status: DayStatus.missed),
    DayData(day: 18, status: DayStatus.perfect),
    DayData(day: 19, status: DayStatus.perfect),
    DayData(day: 20, status: DayStatus.perfect),
    DayData(day: 21, status: DayStatus.perfect),
    DayData(day: 22, status: DayStatus.perfect),
    DayData(day: 23, status: DayStatus.perfect),
    DayData(day: 24, status: DayStatus.perfect),
    DayData(day: 25, status: DayStatus.perfect),
    DayData(day: 26, status: DayStatus.perfect),
    DayData(day: 27, status: DayStatus.perfect),
    DayData(day: 28, status: DayStatus.perfect),
    DayData(day: 29, status: DayStatus.perfect),
    DayData(day: 30, status: DayStatus.perfect),
    DayData(day: 31, status: DayStatus.none),
    DayData(day: 1, status: DayStatus.none, isFaded: true),
    DayData(day: 2, status: DayStatus.none, isFaded: true),
    DayData(day: 3, status: DayStatus.none, isFaded: true),
  ];

  static List<Friend> friendsList = [
    Friend(name: 'Анна Іваненко', streakDays: 15, habits: ['Вода', 'Спорт', 'Читання']),
    Friend(name: 'Максим Петренко', streakDays: 8, habits: ['Зарядка', 'Медитація']),
    Friend(name: 'Олена Сидоренко', streakDays: 22, habits: ['Вода', 'Читання', 'Сон']),
    Friend(name: 'Дмитро Коваленко', streakDays: 3, habits: ['Спорт', 'Вода']),
  ];

  static List<RankingItem> weeklyRanking = [
    RankingItem(rank: 1, name: 'Олена', percentage: 98),
    RankingItem(rank: 2, name: 'Ви', percentage: 85, isMe: true),
    RankingItem(rank: 3, name: 'Анна', percentage: 78),
    RankingItem(rank: 4, name: 'Максим', percentage: 65),
  ];

  static Suggestion friendSuggestion = Suggestion(name: 'Ігор Мельник', mutualFriends: 2);

static List<ChartData> weeklyChart = [
    ChartData('Пн', 0.9, '90%'),
    ChartData('Вт', 1.0, '100%'),
    ChartData('Ср', 0.75, '75%'),
    ChartData('Чт', 0.85, '85%'),
    ChartData('Пт', 0.95, '95%'),
    ChartData('Сб', 0.6, '60%'),
    ChartData('Нд', 0.8, '80%'),
  ];

  static List<HabitStat> weeklyHabitsStats = [
    HabitStat(title: 'Випити 2л води', progress: '6/7 днів (95%)', percent: 0.95, isCompleted: true),
    HabitStat(title: 'Ранкова зарядка', progress: '6/7 днів (85%)', percent: 0.85, isCompleted: true),
    HabitStat(title: 'Читання', progress: '7/7 днів (100%)', percent: 1.0, isCompleted: true),
    HabitStat(title: 'Медитація', progress: '4/7 днів (57%)', percent: 0.57, isCompleted: false),
  ];

  static List<ComparisonItem> comparisonList = [
    ComparisonItem(title: 'Загальне виконання', value: '+8%', isPositive: true),
    ComparisonItem(title: 'Кількість звичок', value: '+2', isPositive: true),
    ComparisonItem(title: 'Ідеальні дні', value: '-1', isPositive: false),
  ];

  static List<Achievement> achievements = [
    Achievement(title: 'Перший тиждень', icon: Icons.emoji_events, isUnlocked: true),
    Achievement(title: 'Серія 7 днів', icon: Icons.local_fire_department, isUnlocked: true),
    Achievement(title: 'Водохліб', icon: Icons.water_drop, isUnlocked: true),
    Achievement(title: 'Книголюб', icon: Icons.menu_book, isUnlocked: true),
    Achievement(title: 'Місяць досконалості', icon: Icons.star, isUnlocked: false),
    Achievement(title: '100 днів', icon: Icons.diamond, isUnlocked: false),
  ];

  static List<ProfileStatItem> quickStats = [
    ProfileStatItem(label: 'Загальний прогрес', value: '82%'),
    ProfileStatItem(label: 'Ідеальні дні цього місяця', value: '15'),
    ProfileStatItem(label: 'Поточна серія', value: '12 днів'),
    ProfileStatItem(label: 'Завершених звичок', value: '248'),
    ProfileStatItem(label: 'Середній час виконання', value: '3.2 год'),
  ];

  static List<SettingOption> settingsOptions = [
    SettingOption(title: 'Редагувати профіль', icon: Icons.person),
    SettingOption(title: 'Сповіщення', icon: Icons.notifications),
    SettingOption(title: 'Тема додатку', icon: Icons.color_lens),
    SettingOption(title: 'Допомога', icon: Icons.help_outline),
    SettingOption(title: 'Про додаток', icon: Icons.info_outline),
  ];

}