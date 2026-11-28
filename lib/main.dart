import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'storage.dart';
import 'services/settings_service.dart';
import 'screens/home_screen.dart';
import 'screens/program_screen.dart';
import 'screens/techniques_screen.dart';
import 'screens/timer_screen.dart';
import 'screens/more_screen.dart';

const Color kRed = Color(0xFFE53935);
const Color kDarkBg = Color(0xFF0E0E11);
const Color kDarkCard = Color(0xFF1A1A20);

const Color kLightBg = Color(0xFFF5F5F7);
const Color kLightCard = Color(0xFFFFFFFF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Store.instance.load();
  await SettingsService.instance.init();
  runApp(const MmaApp());
}

class MmaApp extends StatelessWidget {
  const MmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsService.instance,
      builder: (context, _) {
        final isDark = SettingsService.instance.isDark;
        final scheme = ColorScheme.fromSeed(
          seedColor: kRed,
          brightness: isDark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: kRed,
          secondary: const Color(0xFFFFB300),
          surface: isDark ? kDarkCard : kLightCard,
        );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'مدرب MMA',
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: scheme,
            scaffoldBackgroundColor: isDark ? kDarkBg : kLightBg,
            appBarTheme: AppBarTheme(
              backgroundColor: isDark ? kDarkBg : kLightBg,
              elevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              iconTheme: IconThemeData(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: isDark ? const Color(0xFF15151A) : Colors.white,
            ),
          ),
          home: const Shell(),
        );
      },
    );
  }
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: currentTab,
      builder: (context, index, _) {
        return Scaffold(
          body: IndexedStack(
            index: index,
            children: const [
              HomeScreen(),
              ProgramScreen(),
              TechniquesScreen(),
              TimerScreen(embedded: true),
              MoreScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => currentTab.value = i,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'البرنامج'),
              NavigationDestination(icon: Icon(Icons.sports_mma_outlined), selectedIcon: Icon(Icons.sports_mma), label: 'الحركات'),
              NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'التايمر'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'المزيد'),
            ],
          ),
        );
      },
    );
  }
}

// ======= عناصر مشتركة =======

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = SettingsService.instance.isDark;
    return Material(
      color: color ?? (isDark ? kDarkCard : kLightCard),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, {super.key, this.color = kRed});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

Color levelColor(String level) {
  if (level == 'مبتدئ') return const Color(0xFF43A047);
  if (level == 'متوسط') return const Color(0xFFFFB300);
  return kRed;
}

class BulletList extends StatelessWidget {
  final List<String> items;
  final bool numbered;
  final Color color;
  const BulletList(this.items, {super.key, this.numbered = false, this.color = kRed});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                numbered
                    ? Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                        child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                      ),
                const SizedBox(width: 10),
                Expanded(child: Text(items[i], style: const TextStyle(fontSize: 15.5, height: 1.6))),
              ],
            ),
          ),
      ],
    );
  }
}

String fmtTime(int seconds) {
  final m = (seconds ~/ 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
