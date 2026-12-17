import 'dart:async';

import 'package:dsh_app/l10n/l10n.dart';
import 'package:dsh_app/runtime/runtime_state.dart';
import 'package:dsh_app/state/connection_state.dart';
import 'package:dsh_app/state/hosts_state.dart';
import 'package:dsh_app/state/star_prompt.dart';
import 'package:dsh_app/state/update_state.dart';
import 'package:dsh_app/ui/fx/metal/metal_badge.dart';
import 'package:dsh_app/ui/settings/about_page.dart';
import 'package:dsh_app/ui/shell/sessions_drawer.dart' show IdentityBar;
import 'package:dsh_app/ui/theme/theme.dart';
import 'package:dsh_app/ui/update/update_sheet.dart';
import 'package:dsh_app/ui/wenwen/wenwen_update_dialog.dart';
import 'package:dsh_app/update/release.dart';
import 'package:dsh_app/update/version.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shell/golden_harness.dart' show FakeConnection, FakeRuntime, runningStatus;
import '../../support/test_fonts.dart';

class _ActiveHost extends ActiveHostController {
  _ActiveHost(this.initial);

  final HostRef initial;

  @override
  HostRef build() => initial;
}

class _TestUpdateController extends AppUpdateController {
  _TestUpdateController(this.initial);

  AppUpdateState initial;
  final calls = <String>[];

  @override
  AppUpdateState build() => initial;

  @override
  Future<void> get ready async {}

  @override
  Future<void> startDownload() async {
    calls.add('startDownload');
    state = state.copyWith(
      task: UpdateTaskPhase.downloading,
      received: 1024,
      total: () => state.asset?.size,
    );
  }

  @override
  Future<void> skipLatest() async {
    calls.add('skipLatest');
    state = state.copyWith(skippedVersion: () => state.latest?.version.toString());
  }
}

ReleaseInfo _sampleRelease({
  String version = '2.1.2',
  String notes = '''### 中文

- **毛玻璃升级卡片**：支持双气泡标与 **四芒星** 流光动态提醒。
- **极速 15 分钟巡检**：参考 [发布说明](https://wenwenai.cn) 获取最新动态。
- **设置小蓝点**：点选 `稍后` 后可在侧边栏设置按钮查看新版本。
- 第四条说明不会挤占前三项亮点。

### English

- **Frosted-glass card**: Clean modal offer with breathing starlight.
- **15-minute OTA polling**: Checks quietly without interrupting your chat.
- **Subtle Settings dot**: Highlights pending versions after tapping Later.
''',
}) => ReleaseInfo(
  version: AppVersion.tryParse(version)!,
  tag: 'v$version',
  notes: notes,
  publishedAt: DateTime.utc(2026, 12, 18),
  apks: {
    ApkFlavor.arm64: ReleaseAsset(
      name: 'dsh-go-$version-arm64.apk',
      url: Uri.parse('https://example.com/dsh-go-$version-arm64.apk'),
      size: 270 * 1024 * 1024,
      sha256: 'a' * 64,
    ),
  },
);

AppUpdateState _offerState({ReleaseInfo? release, String? skipped}) {
  final offer = release ?? _sampleRelease();
  return AppUpdateState(
    loaded: true,
    current: AppVersion.tryParse('2.1.1+1')!,
    flavor: ApkFlavor.arm64,
    check: UpdateCheckPhase.available,
    latest: offer,
    skippedVersion: skipped,
    total: offer.apkFor(ApkFlavor.arm64)?.size,
  );
}

Widget _wrapApp({
  required Widget home,
  List<Override> overrides = const [],
  Locale locale = AppLocale.zhCN,
  Brightness brightness = Brightness.light,
  double scale = 1.0,
  bool disableAnimations = true,
}) {
  return ProviderScope(
    overrides: [
      starPromptGateProvider.overrideWithValue(false),
      ...overrides,
    ],
    child: MaterialApp(
      theme: withTestFonts(buildLightTheme()),
      darkTheme: withTestFonts(buildDarkTheme()),
      themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      locale: locale,
      supportedLocales: AppLocale.supported,
      localizationsDelegates: L10n.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: disableAnimations,
        ),
        child: child!,
      ),
      home: home,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocale.use(AppLocale.zhCN);
  });

  tearDown(() => AppLocale.use(AppLocale.zhCN));

  test('extractReleaseHighlights cleans markdown, selects locale, and caps at 3 items', () {
    final release = _sampleRelease();
    expect(extractReleaseHighlights(release, 'zh'), [
      '毛玻璃升级卡片：支持双气泡标与 四芒星 流光动态提醒。',
      '极速 15 分钟巡检：参考 发布说明 获取最新动态。',
      '设置小蓝点：点选 稍后 后可在侧边栏设置按钮查看新版本。',
    ]);
    expect(extractReleaseHighlights(release, 'en'), [
      'Frosted-glass card: Clean modal offer with breathing starlight.',
      '15-minute OTA polling: Checks quietly without interrupting your chat.',
      'Subtle Settings dot: Highlights pending versions after tapping Later.',
    ]);

    final plainOnly = _sampleRelease(notes: '### Title\n---\n> First `item` here\nSecond **line** here');
    expect(extractReleaseHighlights(plainOnly, 'zh'), [
      'First item here',
      'Second line here',
    ]);
  });

  for (final locale in AppLocale.supported) {
    for (final brightness in Brightness.values) {
      testWidgets('WenWenUpdateDialog fits 360dp at 1.3x in $locale $brightness with reduced motion', (tester) async {
        AppLocale.use(locale);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 800);
        addTearDown(tester.view.reset);
        final controller = _TestUpdateController(_offerState());

        await tester.pumpWidget(
          _wrapApp(
            locale: locale,
            brightness: brightness,
            scale: 1.3,
            overrides: [appUpdateProvider.overrideWith(() => controller)],
            home: const Scaffold(body: Center(child: WenWenUpdateDialog())),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MetalBadge), findsOneWidget);
        expect(find.text('v2.1.2'), findsOneWidget);
        expect(
          find.text(locale == AppLocale.zhCN ? '发现新版本' : 'New version available'),
          findsOneWidget,
        );
        expect(
          find.text(locale == AppLocale.zhCN ? '问问Ai 2.1.2' : 'WenWenAi 2.1.2'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('tapping Upgrade now starts download and transitions to UpdateSheet', (tester) async {
    final controller = _TestUpdateController(_offerState());
    await tester.pumpWidget(
      _wrapApp(
        overrides: [appUpdateProvider.overrideWith(() => controller)],
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => unawaited(showWenWenUpdateDialog(context)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(WenWenUpdateDialog), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wenwen-update-now')));
    await tester.pumpAndSettle();

    expect(controller.calls, ['startDownload']);
    expect(find.byType(WenWenUpdateDialog), findsNothing);
    expect(find.byType(UpdateSheet), findsOneWidget);
  });

  testWidgets('tapping Later keeps offer active and shows subtle drawer Settings update dot until skipped', (
    tester,
  ) async {
    final controller = _TestUpdateController(_offerState());
    await tester.pumpWidget(
      _wrapApp(
        overrides: [
          appUpdateProvider.overrideWith(() => controller),
          localConnectionProvider.overrideWith(FakeConnection.new),
          activeHostProvider.overrideWith(() => _ActiveHost(HostRef.local)),
          hostNameProvider.overrideWith((_, _) => '本机'),
          hostLinkStatusProvider.overrideWith((_, _) => Stream.value(const HostLinkStatus(HostLinkPhase.connected))),
          localRuntimeProvider.overrideWith(() => FakeRuntime(const LocalRuntimeState(loaded: true, status: runningStatus))),
        ],
        home: Scaffold(
          body: Column(
            children: [
              Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => unawaited(showWenWenUpdateDialog(context)),
                  child: const Text('open'),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: SizedBox(
                    width: 320,
                    child: IdentityBar(
                      onHost: () {},
                      onFeatures: () {},
                      onSettings: () {},
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('identity-settings-update-dot')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wenwen-update-later')));
    await tester.pumpAndSettle();

    expect(find.byType(WenWenUpdateDialog), findsNothing);
    final container = ProviderScope.containerOf(tester.element(find.byType(IdentityBar)));
    expect(container.read(appUpdateProvider).hasUpdate, isTrue);
    expect(find.byKey(const ValueKey('identity-settings-update-dot')), findsOneWidget);

    await container.read(appUpdateProvider.notifier).skipLatest();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('identity-settings-update-dot')), findsNothing);
  });

  testWidgets('AboutPage preview entry opens synthetic card and shows brief notice when up to date', (tester) async {
    final controller = _TestUpdateController(
      const AppUpdateState(loaded: true, current: AppVersion(2, 1, 2, build: 1)),
    );
    await tester.pumpWidget(
      _wrapApp(
        overrides: [appUpdateProvider.overrideWith(() => controller)],
        home: const AboutPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('about-preview-update-dialog')));
    await tester.pumpAndSettle();

    expect(find.byType(WenWenUpdateDialog), findsOneWidget);
    expect(find.textContaining('效果预览'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wenwen-update-now')));
    await tester.pumpAndSettle();

    expect(controller.calls, isEmpty);
    expect(find.byType(UpdateSheet), findsNothing);
    expect(find.text('当前已是最新版本，后台发布新包后会自动弹出此卡片'), findsOneWidget);
  });
}
