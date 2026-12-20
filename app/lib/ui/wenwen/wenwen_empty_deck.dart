import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../state/wenwen_evolution_state.dart';
import '../chat/empty_actions.dart';
import '../chat/empty_state.dart';
import '../common/expand_reveal.dart';
import '../common/fade_in.dart';
import '../common/pressable.dart';
import '../common/status_dot.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'wenwen_sparkle.dart';
import 'wenwen_treasure_box.dart';

/// 问问Ai Pro 极简首屏：通透大留白 + 双气泡品牌标 + 渐变问候 + 轻量圆角建议胶囊。
class WenWenEmptyDeck extends StatelessWidget {
  const WenWenEmptyDeck({
    super.key,
    required this.connected,
    required this.connecting,
    required this.starting,
    required this.tidying,
    required this.onSuggestion,
    required this.suggestions,
    required this.tips,
    this.onReconnect,
    this.idle,
    this.now,
    this.workspace,
    this.onWorkspace,
    this.options,
    this.tipStart,
  });

  final bool connected;
  final bool connecting;
  final bool starting;
  final bool tidying;
  final VoidCallback? onReconnect;
  final ChatIdleAction? idle;
  final ValueChanged<ChatSuggestion> onSuggestion;
  final List<ChatSuggestion> suggestions;
  final List<String> tips;
  final DateTime? now;
  final String? workspace;
  final VoidCallback? onWorkspace;
  final Widget? options;
  final int? tipStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);

    final retry = connected ? null : onReconnect;
    final idleAction = connected || retry != null ? null : idle;
    final greeting = greetingFor(now ?? DateTime.now());

    final String secondLine = connected
        ? l10n.wenwenEmptySubtitle
        : retry != null
        ? l10n.commonEngineUnreachable
        : idleAction != null
        ? idleAction.message
        : starting
        ? (tidying ? l10n.phoneEngineTidyingFilesEllipsis : l10n.viewEmptyStarting)
        : connecting
        ? l10n.viewEmptyConnecting
        : l10n.viewEmptyDisconnected;

    final Widget? recoveryPill = retry != null
        ? EmptyPrimaryPill(
            key: const ValueKey('reconnect'),
            label: l10n.viewEmptyReconnect,
            onTap: retry,
          )
        : idleAction != null && idleAction.label != null && idleAction.onTap != null
        ? EmptyPrimaryPill(
            key: ValueKey(idleAction.label),
            label: idleAction.label!,
            onTap: idleAction.onTap!,
          )
        : null;

    final pillFill = Color.alphaBlend(DshSurfaces.of(context).pill.fill, scheme.surfaceContainer);

    var order = 0;
    Widget enter(Widget child) => FadeSlideIn(index: order++, child: child);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              enter(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WenWenGradientText(
                      greeting,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 30,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.quick),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [...previous, ?current],
                      ),
                      child: Text(
                        secondLine,
                        key: ValueKey(secondLine),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 22,
                          height: 1.32,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.35,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (recoveryPill != null) ...[
                const SizedBox(height: 22),
                enter(recoveryPill),
              ],
              ExpandReveal(
                open: retry == null && idleAction == null,
                child: Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: enter(
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final s in suggestions)
                          _GeminiSuggestionChip(
                            icon: s.icon,
                            label: s.label,
                            fill: pillFill,
                            enabled: connected,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              if (s.onTap != null) {
                                s.onTap!();
                              } else {
                                onSuggestion(s);
                              }
                            },
                          ),
                        _GeminiSuggestionChip(
                          icon: AppIcons.featured,
                          label: l10n.wenwenTreasureBox,
                          fill: pillFill,
                          enabled: true,
                          accented: true,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const WenWenTreasureBoxPage(),
                              ),
                            );
                          },
                        ),
                        _AdaptiveWorkflowChip(fill: pillFill),
                      ],
                    ),
                  ),
                ),
              ),
              if (connected && (workspace != null || options != null)) ...[
                const SizedBox(height: 18),
                enter(
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (workspace != null && onWorkspace != null)
                        Semantics(
                          key: const ValueKey('workspace'),
                          button: true,
                          label: workspace,
                          onTap: onWorkspace,
                          excludeSemantics: true,
                          child: Pressable(
                            haptic: false,
                            child: GestureDetector(
                              onTap: onWorkspace,
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: scheme.onSurface.withValues(alpha: 0.04),
                                  shape: const StadiumBorder(),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const StatusDot(tone: StatusTone.ok, size: 5.5),
                                      const SizedBox(width: 6),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 180),
                                        child: Text(
                                          workspace!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall?.copyWith(
                                            fontSize: 12,
                                            color: dsh.textTertiary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(AppIcons.expand, size: 13, color: dsh.textTertiary),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ?options,
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AdaptiveWorkflowChip extends StatelessWidget {
  const _AdaptiveWorkflowChip({required this.fill});

  final Color fill;

  @override
  Widget build(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() == null) {
      return const SizedBox.shrink();
    }
    return Consumer(
      builder: (context, ref, _) {
        final evo = ref.watch(wenwenEvolutionProvider);
        final top = evo.topAdaptiveCard(builtInWenWenWorkflows);
        if (top == null) return const SizedBox.shrink();
        return _GeminiSuggestionChip(
          icon: top.icon,
          label: top.title,
          fill: fill,
          enabled: true,
          accented: evo.isPinned(top.id) || evo.isCustomCard(top.id),
          onTap: () => showWenWenWorkflowSheet(context, ref, top),
        );
      },
    );
  }
}

class _GeminiSuggestionChip extends StatelessWidget {
  const _GeminiSuggestionChip({
    required this.icon,
    required this.label,
    required this.fill,
    required this.enabled,
    required this.onTap,
    this.accented = false,
  });

  final IconData icon;
  final String label;
  final Color fill;
  final bool enabled;
  final VoidCallback onTap;
  final bool accented;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = accented ? scheme.primary : scheme.onSurface;
    final iconColor = accented ? scheme.primary : scheme.onSurfaceVariant;

    return AnimatedOpacity(
      opacity: enabled ? 1.0 : 0.5,
      duration: AppMotion.of(context, AppMotion.quick),
      child: Pressable(
        haptic: false,
        child: Material(
          color: fill,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: iconColor),
                  const SizedBox(width: 7),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
