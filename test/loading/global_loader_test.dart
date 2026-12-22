import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/component/loading/global_loader.dart';
import 'package:travel_seluna_app/core/network/api_activity.dart';
import 'package:travel_seluna_app/core/theme/app_theme.dart';

void main() {
  testWidgets('loader shows while a slow request runs, then goes away', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const GlobalLoader(child: Scaffold()),
      ),
    );
    final request = Completer<void>();
    final done = ApiActivity.track(() => request.future);
    final spinner = find.byType(CircularProgressIndicator);

    await tester.pump(const Duration(milliseconds: 100));
    expect(spinner, findsNothing);
    await tester.pump(GlobalLoader.delay);
    expect(spinner, findsOneWidget);

    request.complete();
    await done;
    await tester.pump();
    expect(spinner, findsNothing);
  });

  test('a failed request still ends the loader', () async {
    await expectLater(
      ApiActivity.track<void>(() async => throw Exception('no')),
      throwsException,
    );
    expect(ApiActivity.pending.value, 0);
  });

  test('background requests stay quiet', () {
    expect(ApiActivity.isQuiet('POST', '/message'), isTrue);
    expect(ApiActivity.isQuiet('GET', '/trip', {'page': 2}), isTrue);
    expect(ApiActivity.isQuiet('GET', '/trip', {'page': 1}), isFalse);
    expect(ApiActivity.isQuiet('PATCH', '/user/profile'), isFalse);
  });
}
