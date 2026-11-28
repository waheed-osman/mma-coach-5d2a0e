import 'package:flutter/material.dart';

import '../main.dart';
import '../storage.dart';
import '../data/program.dart';
import '../data/techniques.dart';
import 'session_screen.dart';
import 'more_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return SafeArea(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final next = store.nextSession;
          final finished = next[0] == 0;
          final session = finished ? buildSession(1, 1) : buildSession(next[0], next[1]);
          final progress = store.programDone / (totalWeeks * daysPerWeek);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.sports_mma, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('مدرب MMA', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                        Text('من الصفر للاحتراف', style: TextStyle(color: Colors.white60)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ===== تمرين اليوم =====
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB71C1C), Color(0xFF3E0E0E)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: finished
                    ? const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('🏆 خلصت البرنامج كله!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text('ابدأ المرحلة 3 من جديد بشدة أعلى، أو اتمرن في جيم وكمّل بالسبارينج والتايمر.',
                              style: TextStyle(height: 1.6)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('تمرين اليوم', style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 4),
                          Text(session.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(session.focus, style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('${phaseNames[phaseOf(session.week)]} • حوالي ${session.minutes} دقيقة',
                              style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFFB71C1C),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => SessionScreen(week: session.week, day: session.day)),
                              ),
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('ابدأ التمرين', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),

              // ===== الإحصائيات =====
              Row(
                children: [
                  _stat('🔥', '${store.streak}', 'أيام متتالية'),
                  const SizedBox(width: 10),
                  _stat('💪', '${store.log.length}', 'تمرين'),
                  const SizedBox(width: 10),
                  _stat('⏱', '${store.totalMinutes}', 'دقيقة'),
                ],
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('تقدم البرنامج', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text('${store.programDone} / ${totalWeeks * daysPerWeek}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: Colors.white12,
                        color: kRed,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('الحركات اللي اتعلمتها: ${store.learned.length} من ${techniques.length}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),

              const SectionTitle('وصول سريع'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: [
                  _tile(Icons.timer, 'تايمر الجولات', () => currentTab.value = 3),
                  _tile(Icons.sports_mma, 'مكتبة الحركات', () => currentTab.value = 2),
                  _tile(Icons.flag, 'ابدأ هنا', () => openArticle(context, 'start')),
                  _tile(Icons.restaurant, 'التغذية', () => openArticle(context, 'nutrition')),
                  _tile(Icons.healing, 'الإصابات', () => openArticle(context, 'injuries')),
                  _tile(Icons.history, 'سجل التمارين', () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const LogScreen()))),
                ],
              ),
              const SizedBox(height: 16),
              const AppCard(
                color: Color(0xFF221A10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('💡', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'الاستمرار أهم من الشدة. 4 تمارين متوسطة كل أسبوع أحسن من تمرين واحد يكسّرك.',
                        style: TextStyle(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kRed, size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
