import 'package:dsh_app/l10n/l10n.dart';
import 'package:dsh_app/state/compose_inbox.dart';
import 'package:dsh_app/state/ui_mode_state.dart';
import 'package:dsh_app/ui/theme/theme.dart';
import 'package:dsh_app/ui/wenwen/wenwen_treasure_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedUiMode extends UiModeController {
  _FixedUiMode(this._mode);
  final UiMode _mode;

  @override
  UiModeState build() => UiModeState(mode: _mode, loaded: true);
}

void main() {
  Future<ProviderContainer> pumpLaunch(WidgetTester tester, {UiMode mode = UiMode.native}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wenwenWorkflowsProvider.overrideWith((ref) async => builtInWenWenWorkflows),
          uiModeProvider.overrideWith(() => _FixedUiMode(mode)),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          theme: buildLightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const WenWenTreasureBoxPage()),
                  ),
                  child: const Text('打开百宝箱'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开百宝箱'));
    await tester.pumpAndSettle();
    expect(find.byType(WenWenTreasureBoxPage), findsOneWidget);

    await tester.tap(find.text(builtInWenWenWorkflows.first.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('交由问问Ai 办理'));
    await tester.pumpAndSettle();

    return ProviderScope.containerOf(tester.element(find.text('打开百宝箱')));
  }

  testWidgets('native mode pops back to chat home and pushes compose inbox', (tester) async {
    final container = await pumpLaunch(tester);
    expect(find.byType(WenWenTreasureBoxPage), findsNothing);
    expect(find.text('打开百宝箱'), findsOneWidget);
    final pending = container.read(composeInboxProvider);
    expect(pending, hasLength(1));
    expect(pending.first.text, isNotEmpty);
  });

  testWidgets('web mode pops back to home and dispatches to webOpenProvider', (tester) async {
    final container = await pumpLaunch(tester, mode: UiMode.web);
    expect(find.byType(WenWenTreasureBoxPage), findsNothing);
    expect(find.text('打开百宝箱'), findsOneWidget);
    final request = container.read(webOpenProvider);
    expect(request, isNotNull);
    expect(request!.target.newSession, isTrue);
    expect(request.compose!.text, isNotEmpty);
    expect(container.read(composeInboxProvider), isEmpty);
  });
}
