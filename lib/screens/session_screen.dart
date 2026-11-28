import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../storage.dart';
import '../data/program.dart';
import '../data/techniques.dart';
import 'timer_screen.dart';
import 'techniques_screen.dart';

class SessionScreen extends StatefulWidget {
  final int week;
  final int day;
  const SessionScreen({super.key, required this.week, required this.day});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late Session session;
  final Set<int> doneBlocks = {};

  @override
  void initState() {
    super.initState();
    session = buildSession(widget.week, widget.day);
  }

  /// يبحث عن الحركات المذكورة في نص البلوك لعرض روابط سريعة لها.
  List<Technique> _related(Block b) {
    final text = b.items.join(' ');
    final out = <Technique>[];
    for (final t in techniques) {
      final core = t.name.split('(').first.trim();
      if (core.length >= 3 && text.contains(core) && !out.contains(t)) out.add(t);
    }
    return out;
  }

  Future<void> _finish() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خلصت التمرين؟ 💪'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'ملاحظات (اختياري): إيه اللي كان صعب؟ إيه اللي اتحسن؟',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لسه')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('سجّل')),
        ],
      ),
    );
    if (ok == true) {
      Store.instance.completeSession(session.key, '${session.title}: ${session.focus}', session.minutes, controller.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('عاش! اتسجل التمرين ✓')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = Store.instance.isDone(session.key);
    return Scaffold(
      appBar: AppBar(title: Text(session.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Text(session.focus, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Pill(phaseNames[phaseOf(session.week)]),
              Pill('حوالي ${session.minutes} دقيقة', color: const Color(0xFFFFB300)),
              if (done) const Pill('مكتمل ✓', color: Color(0xFF43A047)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: session.blocks.isEmpty ? 0 : doneBlocks.length / session.blocks.length,
            backgroundColor: Colors.white12,
            color: kRed,
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < session.blocks.length; i++) _blockCard(i, session.blocks[i]),
          const SizedBox(height: 8),
          const AppCard(
            color: Color(0xFF221A10),
            child: Text(
              'لو حسيت بألم حاد أو دوخة، وقف فورًا. التكنيك الصحيح أهم من السرعة والعدد.',
              style: TextStyle(height: 1.6),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            height: 54,
            child: done
                ? OutlinedButton.icon(
                    onPressed: () {
                      Store.instance.uncomplete(session.key);
                      setState(() {});
                    },
                    icon: const Icon(Icons.undo),
                    label: const Text('إلغاء علامة الاكتمال'),
                  )
                : FilledButton.icon(
                    onPressed: _finish,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('خلصت التمرين', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _blockCard(int i, Block b) {
    final checked = doneBlocks.contains(i);
    final related = _related(b);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        color: checked ? const Color(0xFF15241A) : kCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => setState(() => checked ? doneBlocks.remove(i) : doneBlocks.add(i)),
                  child: Icon(checked ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: checked ? const Color(0xFF43A047) : Colors.white38, size: 28),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(b.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Text('${b.minutes} د', style: const TextStyle(color: Colors.white60)),
              ],
            ),
            const SizedBox(height: 8),
            BulletList(b.items),
            if (related.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in related)
                    ActionChip(
                      avatar: const Icon(Icons.menu_book, size: 16),
                      label: Text(t.name, style: const TextStyle(fontSize: 12)),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => TechniqueDetailScreen(technique: t)),
                      ),
                    ),
                ],
              ),
            ],
            if (b.timer != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TimerScreen(config: b.timer)),
                  );
                  if (mounted) setState(() => doneBlocks.add(i));
                },
                icon: const Icon(Icons.timer),
                label: Text('تايمر: ${b.timer!.rounds} × ${fmtTime(b.timer!.work)} • راحة ${fmtTime(b.timer!.rest)}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
