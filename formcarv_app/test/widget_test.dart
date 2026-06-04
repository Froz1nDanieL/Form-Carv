// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/models/exercise.dart';
import 'package:formcarv_app/models/workout.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

class FakeFormCarvApi extends FormCarvApi {
  @override
  Future<String> health() async => 'FormCarv Server Running';

  @override
  Future<List<Exercise>> getExercises({
    String? keyword,
    String? category,
  }) async {
    return const [];
  }

  @override
  Future<List<WorkoutResponse>> getWorkouts() async {
    return const [];
  }
}

void main() {
  testWidgets('FormCarv shell renders bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(FormCarvApp(api: FakeFormCarvApi()));

    expect(find.text('FormCarv 肌刻'), findsOneWidget);
    expect(find.text('动作'), findsOneWidget);
    expect(find.text('训练'), findsOneWidget);
    expect(find.text('历史'), findsOneWidget);
  });
}
