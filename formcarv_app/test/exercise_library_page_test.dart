import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/formcarv.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

void main() {
  testWidgets('exercise library renders taxonomy labels in Chinese', (
    tester,
  ) async {
    late RequestOptions exerciseRequest;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (!options.path.endsWith('/taxonomy')) {
              exerciseRequest = options;
            }
            final data = options.path.endsWith('/taxonomy')
                ? {
                    'bodyParts': [
                      {'code': 'chest', 'nameZh': '胸部'},
                    ],
                    'equipment': [
                      {'code': 'barbell', 'nameZh': '杠铃'},
                    ],
                    'muscles': [
                      {'code': 'pectorals', 'nameZh': '胸肌'},
                      {'code': 'triceps', 'nameZh': '肱三头肌'},
                    ],
                  }
                : [
                    {
                      'id': 1,
                      'sourceId': '0025',
                      'nameZh': '杠铃卧推',
                      'nameEn': 'barbell bench press',
                      'bodyPart': 'chest',
                      'primaryMuscle': 'pectorals',
                      'secondaryMuscles': ['triceps'],
                      'equipment': 'barbell',
                      'instructions': '控制下放。',
                    },
                  ];
            handler.resolve(Response(requestOptions: options, data: data));
          },
        ),
      );

    await tester.pumpWidget(
      MaterialApp(
        home: ExerciseListPage(api: FormCarvApi(dio: dio)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('胸部'), findsOneWidget);
    expect(find.text('胸肌'), findsOneWidget);
    expect(exerciseRequest.queryParameters, {'limit': 30});

    await tester.tap(find.text('杠铃卧推'));
    await tester.pumpAndSettle();

    expect(find.text('杠铃'), findsWidgets);
    expect(find.text('肱三头肌'), findsOneWidget);
  });
}
