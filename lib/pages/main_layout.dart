import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:habit_traker/pages/friends_page.dart';
import 'package:habit_traker/pages/profile_page.dart';
import 'package:habit_traker/pages/statistics_page.dart';
import 'package:habit_traker/pages/providers/user_provider.dart'; 
import 'home.dart';
import 'calendar_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomePage(), 
    const CalendarPage(),
    const FriendsPage(),
    const StatisticsPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    // Завантажуємо дані при старті
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUserData();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF6B72E4),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Сьогодні'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Календар'),
          BottomNavigationBarItem(icon: Icon(Icons.people_alt), label: 'Друзі'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Статистика'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профіль'),
        ],
      ),
    );
  }
}


