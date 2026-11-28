import 'package:flutter/material.dart';

import '../main.dart';
import '../storage.dart';
import '../data/program.dart';
import 'session_screen.dart';

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return SafeArea(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final current = store.nextSession[0];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              const Text('برنامج 12 أسبوع', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text('4 أيام تدريب + يوم تعافٍ نشط كل أسبوع. امشِ بالترتيب.',
                  style: TextStyle(color: Colors.white60)),
              for (var p = 0; p < 3; p++) ...[
                const SizedBox(height: 18),
                AppCard(
                  color: const Color(0xFF2A1416),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(phaseNames[p], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kRed)),
                      const SizedBox(height: 6),
                      Text(phaseGoals[p], style: const TextStyle(height: 1.6, color: Colors.white70)),
                    ],
                  ),
                ),
                for (var w = p * 4 + 1; w <= p * 4 + 4; w++) _weekTile(context, store, w, w == current),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _weekTile(BuildContext context, Store store, int week, bool isCurrent) {
    var doneCount = 0;
    for (var d = 1; d <= daysPerWeek; d++) {
      if (store.isDone('w${week}d$d')) doneCount++;
    }
    final allDone = doneCount == daysPerWeek;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: kCard,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          key: PageStorageKey<String>('week$week'),
          initiallyExpanded: isCurrent,
          shape: const Border(),
          collapsedShape: const Border(),
          leading: CircleAvatar(
            backgroundColor: allDone ? const Color(0xFF43A047) : (isCurrent ? kRed : Colors.white12),
            child: allDone
                ? const Icon(Icons.check, color: Colors.white)
                : Text('$week', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          title: Text('الأسبوع $week', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('$doneCount من $daysPerWeek${isCurrent ? ' • الأسبوع الحالي' : ''}'),
          children: [
            for (var d = 1; d <= daysPerWeek; d++) _dayTile(context, store, week, d),
          ],
        ),
      ),
    );
  }

  Widget _dayTile(BuildContext context, Store store, int week, int day) {
    final s = buildSession(week, day);
    final done = store.isDone(s.key);
    return ListTile(
      leading: Icon(done ? Icons.check_circle : (day == 5 ? Icons.self_improvement : Icons.fitness_center),
          color: done ? const Color(0xFF43A047) : Colors.white54),
      title: Text('${dayNames[day - 1]}: ${s.focus}'),
      subtitle: Text('حوالي ${s.minutes} دقيقة'),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SessionScreen(week: week, day: day)),
      ),
    );
  }
}
