import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youwell/app/youwell_app.dart';
import 'package:youwell/application/wellness_controller.dart';
import 'package:youwell/core/config/app_mode.dart';

void main() {
  test('Every build runs the phone app; only a web preview is framed', () {
    expect(resolveAppSurface(isWeb: false), AppSurface.mobile);
    expect(resolveAppSurface(isWeb: false, preview: true), AppSurface.mobile);
    expect(resolveAppSurface(isWeb: true), AppSurface.mobile);
    expect(
      resolveAppSurface(isWeb: true, preview: true),
      AppSurface.mobilePreview,
    );
  });

  test('Preview storage cannot open the participant snapshot', () {
    expect(
      storageKeyForSurface('youwell.local.v3', AppSurface.mobile),
      'youwell.local.v3',
    );
    expect(
      storageKeyForSurface('youwell.local.v3', AppSurface.mobilePreview),
      isNot('youwell.local.v3'),
    );
  });

  for (final url in ['/?code=abc', '/admin', '/overview']) {
    testWidgets('Opening $url shows the app without a back button', (
      tester,
    ) async {
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      tester.platformDispatcher.defaultRouteNameTestValue = url;
      final controller = WellnessController();
      await tester.pumpWidget(
        YouWellApp(controller: controller, surface: AppSurface.mobile),
      );
      await tester.pumpAndSettle();
      // No profile yet: the first onboarding step, as on a plain launch.
      expect(find.byType(BackButton), findsNothing);
      expect(controller.profile, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    });
  }

  test(
    'Storage failure notifies the UI and clears after a successful retry',
    () async {
      var fail = true, notifications = 0;
      final controller = WellnessController(
        persist: (_) async {
          if (fail) throw StateError('storage unavailable');
        },
      )..addListener(() => notifications++);
      await controller.setThemePreference('dark');
      expect(controller.storageError, isNotNull);
      expect(notifications, 2);
      fail = false;
      await controller.setThemePreference('light');
      expect(controller.storageError, isNull);
      expect(notifications, 4);
      controller.dispose();
    },
  );

  test(
    'Pending storage failure never notifies a disposed controller',
    () async {
      final pending = Completer<void>();
      final controller = WellnessController(persist: (_) => pending.future);
      final saving = controller.setThemePreference('dark');
      await Future<void>.delayed(Duration.zero);
      controller.dispose();
      pending.completeError(StateError('storage unavailable'));
      await saving;
    },
  );
}
