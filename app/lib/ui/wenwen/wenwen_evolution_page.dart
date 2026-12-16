import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../state/wenwen_evolution_state.dart';
import '../common/app_sheet.dart';
import '../common/brief_notice.dart';
import '../common/list_page_row.dart';
import '../common/pressable.dart';
import '../common/sheet_title_bar.dart';
import '../common/tile_grid.dart';
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'wenwen_skin_switcher.dart' show SettingsHeaderStyle;
import 'wenwen_tab_state.dart';
import 'wenwen_treasure_box.dart';

/// 问问进化中枢：端侧偏好记忆预览、自进化动作派发与自建微应用管理。
class WenWenEvolutionPage extends ConsumerStatefulWidget {
  const WenWenEvolutionPage({super.key});

  @override
  ConsumerState<WenWenEvolutionPage> createState() => _WenWenEvolutionPageState();
}

class _WenWenEvolutionPageState extends ConsumerState<WenWenEvolutionPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(wenwenEvolutionProvider.notifier).refreshEngineArtifacts());
      }
    });
  }

  void _launchEvolutionPrompt(String prompt, {required String title}) {
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    composeInWenWenChat(
      ref,
      prompt,
      note: context.l10n.wenwenTreasureDefaultNote(title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final evo = ref.watch(wenwenEvolutionProvider);
    final customCards = evo.customCards;

    return AppPage.list(
      title: l10n.wenwenEvolutionTitle,
      subtitle: Text(l10n.wenwenEvolutionSubtitle),
      actions: [
        GlassIconButton(
          icon: AppIcons.refresh,
          tooltip: AppLocale.isEnglish ? 'Refresh' : '刷新',
          onPressed: () {
            HapticFeedback.selectionClick();
            unawaited(ref.read(wenwenEvolutionProvider.notifier).refreshEngineArtifacts());
          },
        ),
        GlassIconButton(
          icon: AppIcons.add,
          tooltip: l10n.wenwenEvolutionManualCreate,
          onPressed: () => unawaited(showWenWenCreateWorkflowSheet(context)),
        ),
      ],
      children: [
        _EvolutionMetricsCard(evo: evo),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Text(
            l10n.wenwenEvolutionActionsTitle,
            style: SettingsHeaderStyle.of(context),
          ),
        ),
        TileGrid(
          children: [
            FeatureCard(
              icon: AppIcons.instructions,
              tint: 0,
              title: l10n.wenwenEvolutionActionPlaybookTitle,
              subtitle: l10n.wenwenEvolutionActionPlaybookSub,
              onTap: () => _launchEvolutionPrompt(
                '/wenwen-self-evolve 请启动【模式 A：偏好与避坑记忆提炼】：回顾我们近期对话和我的纠偏习惯，总结高信噪比的个人规则并写入 \$DSH_HOME/wenwen/playbook.md，同时同步摘要到 \$DSH_HOME/AGENTS.md。',
                title: l10n.wenwenEvolutionActionPlaybookTitle,
              ),
            ),
            FeatureCard(
              icon: AppIcons.featured,
              tint: 2,
              title: l10n.wenwenEvolutionActionCardTitle,
              subtitle: l10n.wenwenEvolutionActionCardSub,
              onTap: () => _launchEvolutionPrompt(
                '/wenwen-self-evolve 请启动【模式 B：对话沉淀百宝箱微应用】：把我刚才描述或常用的任务流程提炼成带字段表单的标准卡片 JSON，校验后写入 \$DSH_HOME/wenwen/custom_cards.json，方便我在问问百宝箱一键复用。',
                title: l10n.wenwenEvolutionActionCardTitle,
              ),
            ),
            FeatureCard(
              icon: AppIcons.generating,
              tint: 5,
              title: l10n.wenwenEvolutionActionCapsuleTitle,
              subtitle: l10n.wenwenEvolutionActionCapsuleSub,
              onTap: () => _launchEvolutionPrompt(
                '/wenwen-self-evolve 请启动【模式 C：定制输入框快捷胶囊与专属技能】：结合 \$DSH_HOME/skills/dsh-go-ui/SKILL.md 检查并优化 \$DSH_HOME/dsh-go/ui.json 的 composer.quickActions 快捷胶囊（并运行 check.mjs 校验），若适合长期复用也一并写成 user- 前缀技能。',
                title: l10n.wenwenEvolutionActionCapsuleTitle,
              ),
            ),
            FeatureCard(
              icon: AppIcons.verified,
              tint: 3,
              title: l10n.wenwenEvolutionActionAuditTitle,
              subtitle: l10n.wenwenEvolutionActionAuditSub,
              onTap: () => _launchEvolutionPrompt(
                '/wenwen-self-evolve 请启动【模式 D：自进化生态深度自检】：检查 \$DSH_HOME/wenwen/playbook.md、custom_cards.json 与 user-* 私有技能，去重合并冲突规则、修复格式隐患，并汇报可进一步自动化提效的建议。',
                title: l10n.wenwenEvolutionActionAuditTitle,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.wenwenEvolutionPlaybookHeader,
                  style: SettingsHeaderStyle.of(context),
                ),
              ),
              Text(
                '${evo.playbookRules.length}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: DshColors.of(context).textTertiary,
                    ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListPageCard(
            children: evo.playbookRules.isEmpty
                ? [
                    ListPageRow(
                      icon: AppIcons.instructions,
                      title: l10n.wenwenEvolutionActionPlaybookTitle,
                      subtitle: l10n.wenwenEvolutionPlaybookEmpty,
                      subtitleMaxLines: 3,
                      onTap: () => _launchEvolutionPrompt(
                        '/wenwen-self-evolve 请启动【模式 A：偏好与避坑记忆提炼】：根据我对回复风格、语言规范和技术栈的要求，建立初始个人偏好手册 \$DSH_HOME/wenwen/playbook.md。',
                        title: l10n.wenwenEvolutionActionPlaybookTitle,
                      ),
                    ),
                  ]
                : [
                    for (final (idx, rule) in evo.playbookRules.take(20).indexed)
                      ListPageRow(
                        icon: AppIcons.allowed,
                        title: rule,
                        titleMaxLines: 3,
                        meta: '#${idx + 1}',
                      ),
                  ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.wenwenEvolutionCustomCardsHeader,
                  style: SettingsHeaderStyle.of(context),
                ),
              ),
              TextButton.icon(
                onPressed: () => unawaited(showWenWenCreateWorkflowSheet(context)),
                icon: const Icon(AppIcons.add, size: 16),
                label: Text(l10n.wenwenEvolutionManualCreate),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListPageCard(
            children: customCards.isEmpty
                ? [
                    ListPageRow(
                      icon: AppIcons.featured,
                      title: l10n.wenwenEvolutionManualCreate,
                      subtitle: l10n.wenwenEvolutionCustomCardsEmpty,
                      subtitleMaxLines: 3,
                      onTap: () => unawaited(showWenWenCreateWorkflowSheet(context)),
                    ),
                  ]
                : [
                    for (final card in customCards)
                      ListPageRow(
                        icon: card.icon,
                        title: card.title,
                        subtitle: evo.isEngineEvolvedCard(card.id)
                            ? l10n.wenwenEvolutionSourceEngine
                            : l10n.wenwenEvolutionSourceLocal,
                        onTap: () => unawaited(showWenWenWorkflowSheet(context, ref, card)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: evo.isPinned(card.id)
                                  ? l10n.wenwenEvolutionUnpin
                                  : l10n.wenwenEvolutionPin,
                              icon: Icon(
                                evo.isPinned(card.id) ? AppIcons.pinActive : AppIcons.pin,
                                size: 18,
                                color: evo.isPinned(card.id)
                                    ? Theme.of(context).colorScheme.primary
                                    : DshColors.of(context).textTertiary,
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                unawaited(ref.read(wenwenEvolutionProvider.notifier).togglePin(card.id));
                              },
                            ),
                            IconButton(
                              tooltip: l10n.wenwenEvolutionDelete,
                              icon: Icon(AppIcons.delete, size: 18, color: DshColors.of(context).danger),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                unawaited(ref.read(wenwenEvolutionProvider.notifier).removeCustomCard(card.id));
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
          ),
        ),
        if (evo.userEvolvedSkills.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            child: Text(
              l10n.wenwenEvolutionUserSkillsHeader,
              style: SettingsHeaderStyle.of(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListPageCard(
              children: [
                for (final skill in evo.userEvolvedSkills)
                  ListPageRow(
                    icon: AppIcons.skill,
                    title: '/$skill',
                    meta: l10n.wenwenEvolutionEvolvedBadge,
                    onTap: () => _launchEvolutionPrompt('/$skill ', title: skill),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _EvolutionMetricsCard extends StatelessWidget {
  const _EvolutionMetricsCard({required this.evo});

  final WenWenEvolutionState evo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final rim = dark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.onSurface.withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: GlassSurface(
        tier: GlassTier.card,
        borderRadius: AppShape.radiusLg,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: RoundedSuperellipseBorder(
              borderRadius: AppShape.radiusLg,
              side: BorderSide(color: rim, width: 0.5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                _StatCell(label: l10n.wenwenEvolutionStatRules, value: evo.playbookRules.length),
                _StatCell(label: l10n.wenwenEvolutionStatCards, value: evo.customCards.length),
                _StatCell(label: l10n.wenwenEvolutionStatSkills, value: evo.userEvolvedSkills.length),
                _StatCell(label: l10n.wenwenEvolutionStatRuns, value: evo.totalRuns),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: AppType.tabular(
              theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ) ??
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: colors.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// 在百宝箱或进化中枢快速手动创建一个专属微应用卡片（不依赖本机容器，立即持久保存）。
Future<void> showWenWenCreateWorkflowSheet(BuildContext context) {
  HapticFeedback.selectionClick();
  return showAppSheet<void>(
    context,
    isScrollControlled: true,
    builder: (_) => const _CreateWorkflowSheet(),
  );
}

class _CreateWorkflowSheet extends ConsumerStatefulWidget {
  const _CreateWorkflowSheet();

  @override
  ConsumerState<_CreateWorkflowSheet> createState() => _CreateWorkflowSheetState();
}

class _CreateWorkflowSheetState extends ConsumerState<_CreateWorkflowSheet> {
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _subtitleCtrl = TextEditingController();
  final _promptCtrl = TextEditingController();
  var _didInitDefaults = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitDefaults) {
      _didInitDefaults = true;
      _categoryCtrl.text = context.l10n.wenwenEvolutionFormDefaultCategory;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _subtitleCtrl.dispose();
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final template = _promptCtrl.text.trim();
    if (title.isEmpty || template.isEmpty) return;

    final l10n = context.l10n;
    final category = _categoryCtrl.text.trim().isEmpty
        ? l10n.wenwenEvolutionFormDefaultCategory
        : _categoryCtrl.text.trim();
    final subtitle = _subtitleCtrl.text.trim().isEmpty
        ? l10n.wenwenEvolutionSourceLocal
        : _subtitleCtrl.text.trim();
    final hasInputVar = template.contains('{{input}}');
    final fields = hasInputVar
        ? [
            WenWenWorkflowField(
              id: 'input',
              label: l10n.wenwenEvolutionFormInputLabel,
              hint: l10n.wenwenEvolutionFormInputHint,
              multiline: true,
            ),
          ]
        : const <WenWenWorkflowField>[];

    final card = WenWenWorkflowCard(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      category: category,
      title: title,
      subtitle: subtitle,
      iconName: 'write',
      tint: 2,
      badge: l10n.wenwenEvolutionEvolvedBadge,
      fields: fields,
      promptTemplate: template,
    );
    await ref.read(wenwenEvolutionProvider.notifier).addLocalCustomCard(card);
    if (!mounted) return;
    Navigator.of(context).pop();
    showBriefNotice(context, l10n.wenwenEvolutionSavedNotice(card.title));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTitleBar(l10n.wenwenEvolutionManualCreate),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.wenwenEvolutionManualHint,
                      style: theme.textTheme.bodySmall?.copyWith(color: DshColors.of(context).textTertiary),
                    ),
                    const SizedBox(height: 14),
                    _LabeledInput(controller: _titleCtrl, label: l10n.wenwenEvolutionFormTitle),
                    const SizedBox(height: 12),
                    _LabeledInput(controller: _categoryCtrl, label: l10n.wenwenEvolutionFormCategory),
                    const SizedBox(height: 12),
                    _LabeledInput(controller: _subtitleCtrl, label: l10n.wenwenEvolutionFormSubtitle),
                    const SizedBox(height: 12),
                    _LabeledInput(
                      controller: _promptCtrl,
                      label: l10n.wenwenEvolutionFormPrompt,
                      minLines: 3,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _titleCtrl,
                      builder: (context, titleVal, _) => ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _promptCtrl,
                        builder: (context, promptVal, _) {
                          final canSave = titleVal.text.trim().isNotEmpty && promptVal.text.trim().isNotEmpty;
                          return Pressable(
                            child: FilledButton.icon(
                              onPressed: canSave ? () => unawaited(_save()) : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: scheme.primary,
                                foregroundColor: scheme.onPrimary,
                              ),
                              icon: const Icon(AppIcons.add, size: 18),
                              label: Text(l10n.wenwenEvolutionFormSave),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  const _LabeledInput({
    required this.controller,
    required this.label,
    this.minLines = 1,
    this.maxLines = 2,
  });

  final TextEditingController controller;
  final String label;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          minLines: minLines,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: AppShape.radiusMd,
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
