import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../models.dart';
import '../storage.dart';
import '../data/techniques.dart';
import '../widgets/exercise_illustration.dart';

class TechniquesScreen extends StatefulWidget {
  const TechniquesScreen({super.key});

  @override
  State<TechniquesScreen> createState() => _TechniquesScreenState();
}

class _TechniquesScreenState extends State<TechniquesScreen> {
  String cat = 'all';
  String query = '';
  String level = 'all';

  List<Technique> get filtered {
    final store = Store.instance;
    return techniques.where((t) {
      if (cat == 'fav' && !store.favorites.contains(t.id)) return false;
      if (cat != 'all' && cat != 'fav' && t.category != cat) return false;
      if (level != 'all' && t.level != level) return false;
      if (query.isNotEmpty) {
        final q = query.toLowerCase();
        if (!t.name.contains(query) && !t.enName.toLowerCase().contains(q) && !t.summary.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  String catName(String id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return SafeArea(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final list = filtered;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('مكتبة الحركات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                    ),
                    Text('${store.learned.length}/${techniques.length} ✓', style: const TextStyle(color: Colors.white60)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (v) => setState(() => query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن حركة...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: kCard,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    _chip('all', 'الكل'),
                    _chip('fav', '⭐ المفضلة'),
                    for (final c in categories) _chip(c.id, c.name),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  children: [
                    _levelChip('all', 'كل المستويات'),
                    _levelChip('مبتدئ', 'مبتدئ'),
                    _levelChip('متوسط', 'متوسط'),
                    _levelChip('متقدم', 'متقدم'),
                  ],
                ),
              ),
              if (cat != 'all' && cat != 'fav')
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Text(
                    categories.firstWhere((c) => c.id == cat).desc,
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('مفيش حركات هنا', style: TextStyle(color: Colors.white54)))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final t = list[i];
                          final learned = store.learned.contains(t.id);
                          return AppCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => TechniqueDetailScreen(technique: t)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: learned ? const Color(0xFF43A047) : levelColor(t.level).withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(learned ? Icons.check : Icons.sports_mma,
                                      color: learned ? Colors.white : levelColor(t.level)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(catName(t.category), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                if (store.favorites.contains(t.id))
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 6),
                                    child: Icon(Icons.star, color: Color(0xFFFFB300), size: 18),
                                  ),
                                Pill(t.level, color: levelColor(t.level)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String id, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: cat == id,
        onSelected: (_) => setState(() => cat = id),
      ),
    );
  }

  Widget _levelChip(String id, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: level == id,
        onSelected: (_) => setState(() => level = id),
      ),
    );
  }
}

class TechniqueDetailScreen extends StatelessWidget {
  final Technique technique;
  const TechniqueDetailScreen({super.key, required this.technique});

  @override
  Widget build(BuildContext context) {
    final t = technique;
    final store = Store.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final learned = store.learned.contains(t.id);
        final fav = store.favorites.contains(t.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(t.name),
            actions: [
              IconButton(
                onPressed: () => store.toggleFavorite(t.id),
                icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? const Color(0xFFFFB300) : null),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: [
              Wrap(spacing: 8, runSpacing: 6, children: [
                Pill(t.level, color: levelColor(t.level)),
                Pill(categories.firstWhere((c) => c.id == t.category).name, color: Colors.white70),
              ]),
              const SizedBox(height: 14),
              // صورة توضيحية احترافية متحركة/مرسومة للتمرين
              ExerciseIllustration(techniqueId: t.id),
              const SizedBox(height: 14),
              AppCard(child: Text(t.summary, style: const TextStyle(fontSize: 16.5, height: 1.7))),
              const SectionTitle('الخطوات'),
              AppCard(child: BulletList(t.steps, numbered: true)),
              const SectionTitle('أخطاء شائعة ❌'),
              AppCard(child: BulletList(t.mistakes, color: const Color(0xFFFF7043))),
              const SectionTitle('تمارين للإتقان 🔁'),
              AppCard(child: BulletList(t.drills, color: const Color(0xFF43A047))),
              if (t.safety.isNotEmpty) ...[
                const SectionTitle('السلامة ⚠️'),
                AppCard(
                  color: const Color(0xFF2A2010),
                  child: Text(t.safety, style: const TextStyle(height: 1.7)),
                ),
              ],
              const SectionTitle('عاوز تشوفها فيديو؟'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('انسخ الاسم ده وابحث بيه في يوتيوب:', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text('${t.enName} technique',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: '${t.enName} technique'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('اتنسخ ✓')),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                height: 54,
                child: learned
                    ? OutlinedButton.icon(
                        onPressed: () => store.toggleLearned(t.id),
                        icon: const Icon(Icons.check_circle, color: Color(0xFF43A047)),
                        label: const Text('اتعلمتها ✓ (اضغط للإلغاء)'),
                      )
                    : FilledButton.icon(
                        onPressed: () => store.toggleLearned(t.id),
                        icon: const Icon(Icons.check),
                        label: const Text('علّم إني اتعلمتها', style: TextStyle(fontSize: 17)),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

