import 'package:flutter_test/flutter_test.dart';

import 'package:age_calculator/main.dart';

void main() {
  test('computes exact age', () {
    final result = computeAge(DateTime(2000, 1, 15), DateTime(2024, 2, 20));
    expect(result.years, 24);
    expect(result.months, 1);
    expect(result.days, 5);
    expect(result.totalDays, 8802);
  });

  test('handles month-end borrowing', () {
    final result = computeAge(DateTime(2024, 1, 31), DateTime(2024, 3, 1));
    expect(result.years, 0);
    expect(result.months, 1);
    expect(result.days, 1);
  });

  testWidgets('shows prompt before a date is picked', (tester) async {
    await tester.pumpWidget(const AgeCalculatorApp());
    expect(find.text('Age Calculator'), findsOneWidget);
    expect(find.text('Select your birth date'), findsOneWidget);
    expect(find.text('Know your exact age'), findsOneWidget);
  });
}
