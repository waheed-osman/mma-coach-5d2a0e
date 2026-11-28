class Technique {
  final String id;
  final String name;
  final String enName;
  final String category;
  final String level;
  final String summary;
  final List<String> steps;
  final List<String> mistakes;
  final List<String> drills;
  final String safety;

  const Technique({
    required this.id,
    required this.name,
    required this.enName,
    required this.category,
    required this.level,
    required this.summary,
    required this.steps,
    required this.mistakes,
    required this.drills,
    this.safety = '',
  });
}

class TechCategory {
  final String id;
  final String name;
  final String desc;
  const TechCategory(this.id, this.name, this.desc);
}

class TimerConfig {
  final String title;
  final int rounds;
  final int work;
  final int rest;
  final int prep;
  final bool combos;
  final int comboLevel;

  const TimerConfig({
    this.title = 'تايمر',
    this.rounds = 3,
    this.work = 180,
    this.rest = 60,
    this.prep = 10,
    this.combos = false,
    this.comboLevel = 0,
  });

  TimerConfig copyWith({
    String? title,
    int? rounds,
    int? work,
    int? rest,
    int? prep,
    bool? combos,
    int? comboLevel,
  }) {
    return TimerConfig(
      title: title ?? this.title,
      rounds: rounds ?? this.rounds,
      work: work ?? this.work,
      rest: rest ?? this.rest,
      prep: prep ?? this.prep,
      combos: combos ?? this.combos,
      comboLevel: comboLevel ?? this.comboLevel,
    );
  }

  int get totalSeconds => prep + rounds * work + (rounds - 1) * rest;
}

class Block {
  final String title;
  final int minutes;
  final List<String> items;
  final TimerConfig? timer;
  const Block(this.title, this.minutes, this.items, [this.timer]);
}

class Session {
  final int week;
  final int day;
  final String title;
  final String focus;
  final List<Block> blocks;
  const Session(this.week, this.day, this.title, this.focus, this.blocks);

  String get key => 'w${week}d$day';
  int get minutes => blocks.fold(0, (s, b) => s + b.minutes);
}

class ArticleSection {
  final String heading;
  final List<String> points;
  const ArticleSection(this.heading, this.points);
}

class Article {
  final String id;
  final String title;
  final String subtitle;
  final List<ArticleSection> sections;
  const Article(this.id, this.title, this.subtitle, this.sections);
}
