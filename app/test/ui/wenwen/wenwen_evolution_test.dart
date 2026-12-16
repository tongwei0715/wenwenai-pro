import 'dart:convert';
import 'dart:io';

import 'package:dsh_app/l10n/l10n.dart';
import 'package:dsh_app/state/wenwen_evolution_state.dart';
import 'package:dsh_app/ui/theme/theme.dart';
import 'package:dsh_app/ui/wenwen/wenwen_empty_deck.dart';
import 'package:dsh_app/ui/wenwen/wenwen_evolution_page.dart';
import 'package:dsh_app/ui/wenwen/wenwen_treasure_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<WenWenEvolutionState> waitLoaded(ProviderContainer container) async {
    for (var i = 0; i < 40; i++) {
      final state = container.read(wenwenEvolutionProvider);
      if (state.loaded) return state;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return container.read(wenwenEvolutionProvider);
  }

  test('controller loads playbook rules, custom cards & user skills while ignoring managed skills', () async {
    final root = Directory.systemTemp.createTempSync('wenwen_evo_test_');
    addTearDown(() => root.deleteSync(recursive: true));

    final wenwenDir = Directory('${root.path}/root/.dsh/wenwen')..createSync(recursive: true);
    File('${wenwenDir.path}/playbook.md').writeAsStringSync('''
# 个人规则
<!-- wenwen:self-evolve -->
- [文风] 结论前置，不写空洞套话
* [代码] Kotlin 默认 Java 17
1. [安全] 不提交密钥到 Git
''');
    File('${wenwenDir.path}/custom_cards.json').writeAsStringSync(
      jsonEncode({
        'version': 1,
        'cards': [
          {
            'id': 'evolved-daily-brief',
            'category': '我的进化',
            'title': '日报速写器',
            'subtitle': '按照个人规则生成今日日报',
            'icon': 'write',
            'tint': 2,
            'badge': '自进化',
            'fields': [
              {'id': 'done', 'label': '今日完成', 'multiline': true},
            ],
            'promptTemplate': '按我的风格整理日报：{{done}}',
          },
        ],
      }),
    );

    final userSkill = Directory('${root.path}/root/.dsh/skills/user-weekly')..createSync(recursive: true);
    File('${userSkill.path}/SKILL.md').writeAsStringSync('---\nname: user-weekly\n---\n');
    final managedSkill = Directory('${root.path}/root/.dsh/skills/contract-review-pro')..createSync(recursive: true);
    File('${managedSkill.path}/SKILL.md').writeAsStringSync('---\n# dsh-go:managed\nname: contract-review-pro\n---\n');

    final container = ProviderContainer(
      overrides: [wenwenRootfsResolverProvider.overrideWithValue(() async => root)],
    );
    addTearDown(container.dispose);

    final initial = await waitLoaded(container);
    expect(initial.playbookRules, ['[文风] 结论前置，不写空洞套话', '[代码] Kotlin 默认 Java 17', '[安全] 不提交密钥到 Git']);
    expect(initial.engineCustomCards.map((c) => c.id), ['evolved-daily-brief']);
    expect(initial.userEvolvedSkills, ['user-weekly']);
    expect(initial.userEvolvedSkills, isNot(contains('contract-review-pro')));

    // 首次未置顶/未运行过时，即使无内置行为，有了自进化卡则会被 topAdaptiveCard 推荐。
    expect(initial.topAdaptiveCard(builtInWenWenWorkflows)?.id, 'evolved-daily-brief');

    // 置顶排序优先级最高。
    final notifier = container.read(wenwenEvolutionProvider.notifier);
    await notifier.recordWorkflowLaunch(builtInWenWenWorkflows.last.id);
    await notifier.togglePin('invoice-excel');
    final after = container.read(wenwenEvolutionProvider);
    expect(after.totalRuns, 1);
    expect(after.isPinned('invoice-excel'), isTrue);
    expect(after.topAdaptiveCard(builtInWenWenWorkflows)?.id, 'invoice-excel');
    expect(after.mergedCards(builtInWenWenWorkflows).first.id, 'invoice-excel');

    // 删除引擎卡片同时原子更新磁盘上的 custom_cards.json。
    await notifier.removeCustomCard('evolved-daily-brief');
    expect(container.read(wenwenEvolutionProvider).engineCustomCards, isEmpty);
    final updatedJson = WenWenEvolutionController.parseCustomCardsJson(
      File('${wenwenDir.path}/custom_cards.json').readAsStringSync(),
    );
    expect(updatedJson, isEmpty);
  });

  testWidgets('WenWenEvolutionPage displays metrics, creates local card and exposes adaptive chip on EmptyDeck', (
    tester,
  ) async {
    final root = Directory.systemTemp.createTempSync('wenwen_evo_widget_');
    addTearDown(() => root.deleteSync(recursive: true));
    final wenwenDir = Directory('${root.path}/root/.dsh/wenwen')..createSync(recursive: true);
    File('${wenwenDir.path}/playbook.md').writeAsStringSync('- 始终中文回答并标注行号\n');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wenwenRootfsResolverProvider.overrideWithValue(() async => root),
          wenwenWorkflowsProvider.overrideWith((ref) async => builtInWenWenWorkflows),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          theme: buildLightTheme(),
          home: const WenWenEvolutionPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('问问进化中枢'), findsWidgets);
    expect(find.text('始终中文回答并标注行号'), findsOneWidget);

    await tester.tap(find.byTooltip('新建自建微应用'));
    await tester.pumpAndSettle();

    final fields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField));
    await tester.enterText(fields.at(0), '周报提炼助手');
    await tester.enterText(fields.at(3), '整理以下重点：{{input}}');
    await tester.pump();

    await tester.ensureVisible(find.text('保存进百宝箱'));
    await tester.tap(find.text('保存进百宝箱'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    await tester.scrollUntilVisible(find.text('周报提炼助手'), 200);
    expect(find.text('周报提炼助手'), findsOneWidget);

    // 验证空首屏自动浮现该自建微应用胶囊（不触发额外联网）。
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('empty-deck-scope'),
        overrides: [wenwenRootfsResolverProvider.overrideWithValue(() async => root)],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          theme: buildLightTheme(),
          home: Scaffold(
            body: WenWenEmptyDeck(
              connected: true,
              connecting: false,
              starting: false,
              tidying: false,
              onSuggestion: (_) {},
              suggestions: const [],
              tips: const [],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('场景百宝箱'), findsOneWidget);
    expect(find.text('周报提炼助手'), findsOneWidget);
  });
}
