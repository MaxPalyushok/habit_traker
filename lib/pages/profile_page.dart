import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:habit_traker/pages/login.dart';
import 'package:habit_traker/pages/edit_profile_page.dart';
import 'package:habit_traker/pages/data/mock_data.dart';
import 'package:habit_traker/pages/providers/user_provider.dart'; // Переконайтеся, що шлях правильний

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Слухаємо зміни стану
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context, userProvider),
            
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Досягнення', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B72E4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('12/20', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildAchievementsGrid(),
                  const SizedBox(height: 24),
                  const Text('Швидка статистика', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < MockData.quickStats.length; i++)
                          Column(
                            children: [
                              _buildStatItem(MockData.quickStats[i]),
                              if (i != MockData.quickStats.length - 1)
                                Divider(height: 1, color: Colors.grey.shade100),
                            ],
                          )
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Налаштування', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < MockData.settingsOptions.length; i++)
                          Column(
                            children: [
                              _buildSettingItem(context, MockData.settingsOptions[i]),
                              if (i != MockData.settingsOptions.length - 1)
                                Divider(height: 1, color: Colors.grey.shade100),
                            ],
                          )
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF5350),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Вийти з акаунту', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(child: Text('Версія 1.2.3', style: TextStyle(color: Colors.grey, fontSize: 12))),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProvider userProvider) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF6B72E4),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20, 
        bottom: 30, 
        left: 24, 
        right: 24
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Профіль', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFF535AC8),
            backgroundImage: userProvider.photoUrl != null && userProvider.photoUrl!.isNotEmpty 
                ? NetworkImage(userProvider.photoUrl!) 
                : null,
            child: (userProvider.photoUrl == null || userProvider.photoUrl!.isEmpty) 
                ? const Icon(Icons.person, size: 40, color: Colors.white) 
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            userProvider.displayName.isNotEmpty ? userProvider.displayName : "Користувач", 
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)
          ),
          const SizedBox(height: 4),
          // ТУТ ВИПРАВЛЕНО: Використовуємо реальний емейл з Provider
          Text(
            userProvider.email.isNotEmpty ? userProvider.email : "Завантаження пошти...", 
            style: const TextStyle(fontSize: 14, color: Colors.white70)
          ),
          const SizedBox(height: 8),
          const Text('З нами з березня 2025', style: TextStyle(fontSize: 12, color: Colors.white54)),
        ],
      ),
    );
  }

  // ... решта методів (_buildStatsRow, _buildAchievementsGrid і т.д.) залишаються без змін як у вашому файлі ...
  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildHeaderStat('127', 'Днів разом'),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          _buildHeaderStat('18', 'Найкраща серія'),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          _buildHeaderStat('4', 'Активні звички'),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String value, String label) => Column(
    children: [
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF6B72E4))),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
    ],
  );

  Widget _buildAchievementsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85,
      ),
      itemCount: MockData.achievements.length,
      itemBuilder: (context, index) {
        final item = MockData.achievements[index];
        return Container(
          decoration: BoxDecoration(
            color: item.isUnlocked ? const Color(0xFFFFD541) : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 28, color: Colors.black87),
              const SizedBox(height: 8),
              Text(item.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(ProfileStatItem item) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(item.label, style: const TextStyle(color: Colors.black87, fontSize: 14)),
        Text(item.value, style: const TextStyle(color: Color(0xFF6B72E4), fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget _buildSettingItem(BuildContext context, SettingOption item) => ListTile(
    leading: Icon(item.icon, color: const Color(0xFF6B72E4), size: 20),
    title: Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
    minLeadingWidth: 20,
    onTap: () {
      if (item.title == 'Редагувати профіль') {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
      }
    },
  );
}

