import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

import '../main.dart';
import '../models.dart';
import '../data/program.dart';
import '../services/speech_service.dart';

class TimerScreen extends StatefulWidget {
  final TimerConfig? config;
  final bool embedded;
  const TimerScreen({super.key, this.config, this.embedded = false});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  late int rounds;
  late int work;
  late int rest;
  late int prep;
  late bool combos;
  late int comboLevel;

  Timer? _timer;
  int _secondsLeft = 0;
  int _currentRound = 1;
  bool _isWork = true;
  bool _isPrep = true;
  bool _isRunning = false;
  bool _isPaused = false;
  String _currentCombo = '';

  @override
  void initState() {
    super.initState();
    final c = widget.config ?? const TimerConfig(rounds: 3, work: 180, rest: 60, prep: 10);
    rounds = c.rounds;
    work = c.work;
    rest = c.rest;
    prep = c.prep;
    combos = c.combos;
    comboLevel = c.comboLevel;
    _reset();
  }

  @override
  void dispose() {
    _timer?.cancel();
    SpeechService.instance.stop();
    super.dispose();
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _isPrep = prep > 0;
      _secondsLeft = _isPrep ? prep : work;
      _currentRound = 1;
      _currentCombo = '';
    });
  }

  void _start() {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    if (_isPrep && prep > 0) {
      SpeechService.instance.speak('استعد');
    } else {
      SpeechService.instance.speak('الجولة $_currentRound. ابدأ');
      _pickCombo();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
        if (!_isPrep && _isWork && combos && _secondsLeft % 15 == 0) {
          _pickCombo();
        }
      } else {
        _nextPhase();
      }
    });
  }

  void _pickCombo() {
    if (!combos) return;
    final list = combosForLevel(comboLevel);
    if (list.isEmpty) return;
    list.shuffle();
    setState(() => _currentCombo = list.first);
    SpeechService.instance.speak(_currentCombo.replaceAll('-', ' و '));
  }

  Future<void> _vibrate() async {
    try {
      if (await Vibration.hasVibrator() == true) {
        Vibration.vibrate(duration: 500);
      }
    } catch (_) {
      HapticFeedback.heavyImpact();
    }
  }

  void _nextPhase() {
    _vibrate();
    if (_isPrep) {
      setState(() {
        _isPrep = false;
        _isWork = true;
        _secondsLeft = work;
      });
      SpeechService.instance.speak('الجولة $_currentRound. ابدأ');
      _pickCombo();
      return;
    }

    if (_isWork) {
      if (_currentRound >= rounds) {
        _timer?.cancel();
        setState(() {
          _isRunning = false;
          _isWork = false;
        });
        SpeechService.instance.speak('انتهى التمرين. عاش!');
        _showFinishedDialog();
        return;
      }
      setState(() {
        _isWork = false;
        _secondsLeft = rest;
        _currentCombo = '';
      });
      SpeechService.instance.speak('استراحة');
    } else {
      setState(() {
        _currentRound++;
        _isWork = true;
        _secondsLeft = work;
      });
      SpeechService.instance.speak('الجولة $_currentRound. ابدأ');
      _pickCombo();
    }
  }

  void _pause() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = true;
    });
  }

  void _showFinishedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('عاش! 🏆'),
        content: const Text('خلصت الجولات بنجاح. استمر في البطل!'),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('تمام')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSec = _isPrep ? prep : (_isWork ? work : rest);
    final progress = totalSec == 0 ? 0.0 : 1.0 - (_secondsLeft / totalSec);

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (!widget.embedded) ...[
          Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () => Navigator.pop(context)),
              const Expanded(child: Text('تايمر الجولات', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 10),
        ],

        // ===== شاشة العرض الرئيسية للتايمر =====
        AppCard(
          color: _isPrep
              ? const Color(0xFF2E2410)
              : (_isWork ? const Color(0xFF2A1416) : const Color(0xFF14241A)),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                _isPrep ? 'تجهيز' : (_isWork ? 'جولة $_currentRound / $rounds' : 'استراحة'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isPrep ? const Color(0xFFFFB300) : (_isWork ? kRed : const Color(0xFF43A047)),
                ),
              ),
              const SizedBox(height: 20),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor: Colors.white12,
                      color: _isPrep ? const Color(0xFFFFB300) : (_isWork ? kRed : const Color(0xFF43A047)),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(fmtTime(_secondsLeft), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
                      Text(_isPrep ? 'ابدأ الاستعداد' : (_isWork ? 'وقت القتال' : 'الراحة'),
                          style: const TextStyle(color: Colors.white60, fontSize: 14)),
                    ],
                  ),
                ],
              ),
              if (combos && _isWork && !_isPrep && _currentCombo.isNotEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text('كومبو مقترح:', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(_currentCombo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFFB300))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isRunning)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: kRed, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12)),
                      onPressed: _start,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(_isPaused ? 'استئناف' : 'ابدأ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    )
                  else
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12)),
                      onPressed: _pause,
                      icon: const Icon(Icons.pause),
                      label: const Text('إيقاف مؤقت', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ===== الإعدادات =====
        const SectionTitle('إعدادات التايمر'),
        AppCard(
          child: Column(
            children: [
              _slider('عدد الجولات', rounds.toDouble(), 1, 10, 1, (v) {
                setState(() { rounds = v.toInt(); if (!_isRunning) _reset(); });
              }, '${rounds} جولات'),
              _slider('وقت الجولة', work.toDouble(), 30, 600, 30, (v) {
                setState(() { work = v.toInt(); if (!_isRunning) _reset(); });
              }, fmtTime(work)),
              _slider('وقت الراحة', rest.toDouble(), 10, 120, 10, (v) {
                setState(() { rest = v.toInt(); if (!_isRunning) _reset(); });
              }, fmtTime(rest)),
              _slider('التجهيز الأولي', prep.toDouble(), 0, 30, 5, (v) {
                setState(() { prep = v.toInt(); if (!_isRunning) _reset(); });
              }, '${prep}ث'),
              const Divider(height: 24),
              SwitchListTile(
                title: const Text('مدرب الكومبوهات الصوتي والحركي', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('يعرض وينطق كومبوهات عشوائية أثناء الجولة'),
                value: combos,
                onChanged: (v) => setState(() => combos = v),
              ),
              if (combos) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('مستوى الكومبوهات:'),
                    const Spacer(),
                    ChoiceChip(label: const Text('مبتدئ'), selected: comboLevel == 0, onSelected: (_) => setState(() => comboLevel = 0)),
                    const SizedBox(width: 6),
                    ChoiceChip(label: const Text('متوسط'), selected: comboLevel == 1, onSelected: (_) => setState(() => comboLevel = 1)),
                    const SizedBox(width: 6),
                    ChoiceChip(label: const Text('متقدم'), selected: comboLevel == 2, onSelected: (_) => setState(() => comboLevel = 2)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return SafeArea(child: content);
    }
    return Scaffold(body: content);
  }

  Widget _slider(String title, double val, double min, double max, double div, ValueChanged<double> onChanged, String display) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text(display, style: const TextStyle(color: kRed, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: val,
          min: min,
          max: max,
          divisions: ((max - min) ~/ div),
          activeColor: kRed,
          onChanged: _isRunning ? null : onChanged,
        ),
      ],
    );
  }
}
