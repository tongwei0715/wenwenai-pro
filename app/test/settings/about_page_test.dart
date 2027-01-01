import 'dart:async';

import 'package:dsh_app/l10n/l10n.dart';
import 'package:dsh_app/state/easter_egg_state.dart';
import 'package:dsh_app/state/star_prompt.dart';
import 'package:dsh_app/state/update_state.dart';
import 'package:dsh_app/ui/settings/about_page.dart';
import 'package:dsh_app/ui/settings/settings_widgets.dart';
import 'package:dsh_app/ui/settings/stargazer_plaque.dart' show WhaleIslandSettingsBanner;
import 'package:dsh_app/ui/star/star_prompt_dialog.dart';
import 'package:dsh_app/ui/theme/theme.dart';
import 'package:dsh_app/ui/whale_island/whale_island_stage_sheet.dart';
import 'package:dsh_app/update/version.dart';
import 'package:dsh_app/whale_island/whale_island_client.dart';
import 'package:dsh_app/whale_island/whale_island_dna.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _FixedUpdate extends AppUpdateController {
  @override
  AppUpdateState build() => const AppUpdateState(current: AppVersion(1, 0, 2, build: 42));
}

class _StarStore implements StarPromptStore {
  final writes = <StarPromptRecord>[];

  @override
  Future<StarPromptRecord?> read() async => const StarPromptRecord();

  @override
  Future<void> write(StarPromptRecord record) async => writes.add(record);
}

void main() {
  late List<Uri> opened;
  late _StarStore store;
  late Future<bool> Function(Uri) opener;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    opened = [];
    store = _StarStore();
    opener = (uri) async {
      opened.add(uri);
      return true;
    };
  });

  tearDown(() => AppLocale.use(AppLocale.zhCN));

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = AppLocale.zhCN,
    Brightness brightness = Brightness.light,
    double scale = 1,
  }) async {
    AppLocale.use(locale);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appUpdateProvider.overrideWith(_FixedUpdate.new),
          starLinkOpenerProvider.overrideWithValue((uri) => opener(uri)),
          starPromptStoreProvider.overrideWithValue(store),
          starPromptGateProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: withTestFonts(buildLightTheme()),
          darkTheme: withTestFonts(buildDarkTheme()),
          themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
          locale: locale,
          supportedLocales: AppLocale.supported,
          localizationsDelegates: L10n.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const AboutPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final locale in AppLocale.supported) {
    for (final brightness in Brightness.values) {
      testWidgets('WenWenAi Pro AboutPage fits 360dp at 1.3x in $locale $brightness', (tester) async {
        await pump(tester, locale: locale, brightness: brightness, scale: 1.3);
        expect(find.text('1.0.2 (42)'), findsOneWidget);
        expect(find.text('https://wenwenai.cn'), findsOneWidget);
        final row = find.byKey(const ValueKey('about-official-website'));
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(tester.widget<SettingsTile>(row).onTap, isNotNull);
        final l10n = lookupL10n(locale);
        final disclaimer = find.text(l10n.stateAppDisclaimer);
        await tester.ensureVisible(disclaimer);
        await tester.pumpAndSettle();
        expect(disclaimer.hitTestable(), findsOneWidget);
        expect(find.textContaining('DeepSeek'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('project links use Pro README license and contributors URL', (tester) async {
    const repo = 'https://github.com/tongwei0715/wenwenai-pro';
    for (final (locale, target) in [
      (AppLocale.zhCN, 'README.md'),
      (AppLocale.en, 'README.en.md'),
      (AppLocale.ja, 'README.en.md'),
    ]) {
      await pump(tester, locale: locale);
      final lic = find.byKey(const ValueKey('about-project-license'));
      await tester.ensureVisible(lic);
      await tester.tap(lic);
      await tester.pumpAndSettle();
      expect(opened.removeLast(), Uri.parse('$repo/blob/main/$target'));
      final contrib = find.byKey(const ValueKey('about-contributors'));
      await tester.ensureVisible(contrib);
      await tester.tap(contrib);
      await tester.pumpAndSettle();
      expect(opened.removeLast(), Uri.parse('$repo/graphs/contributors'));
    }
    expect(opened, isEmpty);
    expect(store.writes, isEmpty);
  });

  testWidgets('tapping official website opens wenwenai.cn or falls back to clipboard', (tester) async {
    String? copied;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('about-official-website')));
    await tester.pumpAndSettle();
    expect(opened.map((u) => u.toString()), ['https://wenwenai.cn']);

    opener = (_) async => false;
    await tester.tap(find.byKey(const ValueKey('about-official-website')));
    await tester.pumpAndSettle();
    expect(copied, 'https://wenwenai.cn');
  });

  testWidgets('WhaleIslandSettingsBanner renders unlit and lit states and opens 360° stage', (tester) async {
    AppLocale.use(AppLocale.zhCN);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        whaleIslandStageBuilderProvider.overrideWithValue((_, _, events) => _ReadyFakeStage(events: events)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: withTestFonts(buildLightTheme()),
          locale: AppLocale.zhCN,
          supportedLocales: AppLocale.supported,
          localizationsDelegates: L10n.localizationsDelegates,
          home: const Scaffold(body: SingleChildScrollView(child: WhaleIslandSettingsBanner())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-whale-island-banner')), findsOneWidget);
    expect(find.text('鲸屿 · 专属 3D 小屋'), findsOneWidget);
    expect(find.text('点 Star 领取'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-whale-island-banner')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('whale-island-stage-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('whale-island-stage-close')));
    await tester.pumpAndSettle();

    container.read(easterEggProvider.notifier).recordWhaleIslandClaim(
      const WhaleIslandClaimResult(
        serialNo: 42,
        githubId: 4242,
        handle: 'flyingfish_dev',
        dna: WhaleIslandDna.defaultPreview,
        dnaHash: 'hash_42',
        claimedAt: '2026-12-01T08:00:00Z',
        totalClaimed: 42,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NO. 00042'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StarPromptDialog embeds Whale Island preview card and opens 360° stage on tap', (tester) async {
    AppLocale.use(AppLocale.zhCN);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);

    StarPromptChoice? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          whaleIslandStageBuilderProvider.overrideWithValue((_, _, events) => _ReadyFakeStage(events: events)),
        ],
        child: MaterialApp(
          theme: withTestFonts(buildLightTheme()),
          locale: AppLocale.zhCN,
          supportedLocales: AppLocale.supported,
          localizationsDelegates: L10n.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async {
                    result = await showDialog<StarPromptChoice>(
                      context: context,
                      builder: (_) => const StarPromptDialog(hours: 0),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('star-whale-island-preview')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-whale-island-preview-btn')), findsOneWidget);
    expect(find.text('点亮 Star，领走你的全球唯一 3D 小屋'), findsOneWidget);
    expect(find.text('先逛 3D 小屋'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('star-whale-island-preview')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('whale-island-stage-sheet')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('whale-island-stage-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('star-go')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('star-go')));
    await tester.pumpAndSettle();
    expect(result, StarPromptChoice.star);
    expect(tester.takeException(), isNull);
  });
}

class _ReadyFakeStage extends StatefulWidget {
  const _ReadyFakeStage({required this.events});

  final WhaleIslandStageEvents events;

  @override
  State<_ReadyFakeStage> createState() => _ReadyFakeStageState();
}

class _ReadyFakeStageState extends State<_ReadyFakeStage> {
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(widget.events.onReady);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
