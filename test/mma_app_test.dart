import 'package:flutter_test/flutter_test.dart';
import 'package:mma_coach/data/techniques.dart';
import 'package:mma_coach/widgets/exercise_illustration.dart';

void main() {
  test('Techniques list is not empty', () {
    expect(techniques.isNotEmpty, true);
  });

  testWidgets('ExerciseIllustration renders correctly without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData(),
          child: ExerciseIllustration(techniqueId: 'stance'),
        ),
      ),
    );

    expect(find.byType(ExerciseIllustration), findsOneWidget);
  });
}
