import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../storage.dart';
import '../data/knowledge.dart';
import '../data/program.dart';
import '../services/settings_service.dart';

const Map<String, IconData> _articleIcons = {
  'start': Icons.flag,
  'rules': Icons.gavel,
  'gear': Icons.shopping_bag,
  'strength': Icons.fitness_center,
  'cardio': Icons.directions_run,
  'mobility': Icons.self_improvement,
  'nutrition': Icons.restaurant,
  'recovery': Icons.bedtime,
  'injuries': Icons.healing,
  'sparring': Icons.people,
  'mindset': Icons.psychology,
  'gym': Icons.store,
  'glossary': Icons.translate,
};

void openArticle(BuildContext context, String id) {
  final a = articles.firstWhere((x) => x.id == id, orElse: () => articles.first);
  Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: a)));
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: SettingsService.instance,
        builder: (context, _) {
          final settings = SettingsService.instance;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              const Text('المعرفة والتقدم', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SectionTitle('الإعدادات'),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: SwitchListTile(
                  title: const Text('الوضع الداكن', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('تغيير مظهر التطبيق إلى داكن أو فاتح'),
                  secondary: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: kRed.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.dark_mode, color: kRed),
                  ),
                  value: settings.isDark,
                  onChanged: (v) => settings.setDark(v),
                ),
              ),
              const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: SwitchListTile(
                  title: const Text('صوت نطق الحركات', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('نطق الحركات والتعليمات صوتياً أثناء التدريب'),
                  secondary: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: kRed.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.volume_up, color: kRed),
                  ),
                  value: settings.speechEnabled,
                  onChanged: (v) => settings.setSpeechEnabled(v),
                ),
              ),
              const SectionTitle('تقدمك'),
              _row(context, Icons.history, 'سجل التمارين', 'كل تمرين عملته وملاحظاتك',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LogScreen()))),
              _row(context, Icons.format_list_numbered, 'مكتبة الكومبوهات', 'كل الكومبوهات بالمستويات وشرح الأرقام',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CombosScreen()))),
              const SectionTitle('دليل المقاتل'),
              for (final a in articles)
                _row(context, _articleIcons[a.id] ?? Icons.article, a.title, a.subtitle, () => openArticle(context, a.id)),
              const SectionTitle('البيانات'),
              _row(context, Icons.delete_forever, 'مسح كل التقدم', 'يبدأ البرنامج من الأول', () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('متأكد؟'),
                    content: const Text('هيتمسح سجل التمارين والتقدم والحركات المحفوظة. مش هينفع ترجعهم.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لأ')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('امسح')),
                    ],
                  ),
                );
                if (ok == true) Store.instance.resetAll();
              }),
              const SizedBox(height: 20),
              const Center(
                child: Text('مدرب MMA • الإصدار 1.0 • يعمل بدون إنترنت',
                    style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: kRed.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: kRed),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ArticleScreen extends StatelessWidget {
  final Article article;
  const ArticleScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(article.subtitle, style: const TextStyle(color: Colors.white60, fontSize: 15)),
          for (final s in article.sections) ...[
            if (s.heading.isNotEmpty) SectionTitle(s.heading) else const SizedBox(height: 14),
            AppCard(child: BulletList(s.points)),
          ],
        ],
      ),
    );
  }
}

class CombosScreen extends StatelessWidget {
  const CombosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مكتبة الكومبوهات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const AppCard(
            color: Color(0xFF2A1416),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('معنى الأرقام', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                SizedBox(height: 8),
                Text('1 = جاب\n2 = كروس\n3 = خطاف أمامي\n4 = خطاف خلفي\n5 = أبركت أمامي\n6 = أبركت خلفي',
                    style: TextStyle(height: 1.7, fontSize: 15, color: Colors.white70)),
                SizedBox(height: 8),
                Text('الأرقام الفردية باليد الأمامية، والزوجية باليد الخلفية.',
                    style: TextStyle(color: Colors.white60)),
              ],
            ),
          ),
          for (var i = 0; i < combos.length; i++) ...[
            SectionTitle('مستوى ${comboLevelNames[i]}'),
            AppCard(child: BulletList(combos[i], color: levelColor(comboLevelNames[i]))),
          ],
          const SizedBox(height: 12),
          const Text(
            'جرّبهم في التايمر: فعّل "مدرب الكومبوهات" واختار المستوى، والكومبو هيظهرلك على الشاشة وانت بتتمرن.',
            style: TextStyle(color: Colors.white60, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('سجل التمارين')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Row(
                children: [
                  _mini('${store.log.length}', 'تمرين'),
                  const SizedBox(width: 8),
                  _mini('${store.totalMinutes}', 'دقيقة'),
                  const SizedBox(width: 8),
                  _mini('${store.thisWeekCount}', 'آخر 7 أيام'),
                  const SizedBox(width: 8),
                  _mini('${store.programDone}/${totalWeeks * daysPerWeek}', 'البرنامج'),
                ],
              ),
              const SizedBox(height: 16),
              if (store.log.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(
                    child: Text('لسه مفيش تمارين.\nابدأ أول تمرين من الصفحة الرئيسية 💪',
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, height: 1.7)),
                  ),
                ),
              for (var i = 0; i < store.log.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, color: Color(0xFF43A047)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(store.log[i].title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('${store.log[i].date} • ${store.log[i].minutes} دقيقة',
                                  style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
                              if (store.log[i].note.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(store.log[i].note, style: const TextStyle(color: Colors.white70, height: 1.5)),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white38),
                          onPressed: () => store.deleteLog(i),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _mini(String v, String l) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            Text(v, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(l, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
