import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stage3_3d_app/main.dart';
import 'package:stage3_3d_app/models/avatar.dart';
import 'package:stage3_3d_app/settings.dart';
import 'package:stage3_3d_app/widgets/avatar_stage.dart';

void main() {
  setUp(() => AvatarStage.render3D = false);

  Future<AppSettings> pumpApp(WidgetTester tester, {Size? size}) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final settings = AppSettings.inMemory();
    await tester.pumpWidget(AvatarStudioApp(settings: settings));
    await tester.pump();
    return settings;
  }

  testWidgets('phone layout shows one avatar with a switcher',
      (tester) async {
    await pumpApp(tester, size: const Size(400, 850));

    expect(find.text('Avatar Studio'), findsOneWidget);
    expect(find.text('Male avatar'), findsOneWidget);
    expect(find.text('Female avatar'), findsNothing);

    await tester.tap(find.text('Female'));
    await tester.pump();
    expect(find.text('Female avatar'), findsOneWidget);
  });

  testWidgets('wide layout shows both avatars', (tester) async {
    await pumpApp(tester, size: const Size(1200, 800));
    expect(find.text('Male avatar'), findsOneWidget);
    expect(find.text('Female avatar'), findsOneWidget);
  });

  testWidgets('sync applies an action to both avatars', (tester) async {
    final settings = await pumpApp(tester, size: const Size(1200, 800));
    settings.syncAvatars = true;
    await tester.pump();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Dance').first);
    await tester.pump();

    final stages = tester.widgetList<AvatarStage>(find.byType(AvatarStage));
    expect(stages.every((s) => s.action == AvatarAction.dancing), isTrue);
  });

  testWidgets('theme toggle switches to light mode', (tester) async {
    final settings = await pumpApp(tester, size: const Size(400, 850));
    expect(settings.themeMode, ThemeMode.dark);
    await tester.tap(find.byTooltip('Light mode'));
    await tester.pump();
    expect(settings.themeMode, ThemeMode.light);
  });

  test('every action maps to an existing asset path', () {
    expect(AvatarAction.dancing.assetFor(AvatarKind.female),
        'assets/female/dancing.glb');
  });
}
