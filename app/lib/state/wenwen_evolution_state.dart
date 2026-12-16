import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../share_code/guest_fs.dart';

/// 问问百宝箱 & 问问自进化微应用表单字段模型（纯状态层，无 Flutter UI 依赖）。
@immutable
class WenWenWorkflowField {
  const WenWenWorkflowField({
    required this.id,
    required this.label,
    this.hint = '',
    this.options = const [],
    this.defaultValue = '',
    this.multiline = false,
  });

  final String id;
  final String label;
  final String hint;

  /// 非空时渲染为点选胶囊组；为空时渲染为文本输入框。
  final List<String> options;
  final String defaultValue;
  final bool multiline;

  Map<String, Object?> toJson() => {
        'id': id,
        'label': label,
        if (hint.isNotEmpty) 'hint': hint,
        if (options.isNotEmpty) 'options': options,
        if (defaultValue.isNotEmpty) 'defaultValue': defaultValue,
        if (multiline) 'multiline': true,
      };

  static WenWenWorkflowField? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString().trim() ?? '';
    final label = raw['label']?.toString().trim() ?? '';
    if (id.isEmpty || label.isEmpty) return null;
    final opts = raw['options'] is List
        ? [for (final o in raw['options'] as List) o.toString().trim()]
            .where((s) => s.isNotEmpty)
            .take(12)
            .toList()
        : const <String>[];
    return WenWenWorkflowField(
      id: id,
      label: label,
      hint: raw['hint']?.toString() ?? '',
      options: opts,
      defaultValue: raw['defaultValue']?.toString() ?? (opts.isNotEmpty ? opts.first : ''),
      multiline: raw['multiline'] == true,
    );
  }
}

/// 问问百宝箱微应用卡片模型（内置预置、远端热更、用户自建及 AI 沉淀微应用共用）。
@immutable
class WenWenWorkflowCard {
  const WenWenWorkflowCard({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.iconName,
    required this.tint,
    required this.fields,
    required this.promptTemplate,
    this.badge,
  });

  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String iconName;
  final int tint;
  final String? badge;
  final List<WenWenWorkflowField> fields;

  /// 使用 `{{fieldId}}` 占位符拼装结构化高质量指令。
  final String promptTemplate;

  String buildPrompt(
    Map<String, String> values, {
    String unspecifiedText = '（未额外指定）',
  }) {
    var out = promptTemplate;
    for (final field in fields) {
      final v = (values[field.id] ?? field.defaultValue).trim();
      out = out.replaceAll('{{${field.id}}}', v.isEmpty ? unspecifiedText : v);
    }
    return out.trim();
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'subtitle': subtitle,
        'icon': iconName,
        'tint': tint,
        if (badge != null && badge!.isNotEmpty) 'badge': badge,
        'fields': [for (final f in fields) f.toJson()],
        'promptTemplate': promptTemplate,
      };

  static WenWenWorkflowCard? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString().trim() ?? '';
    final title = raw['title']?.toString().trim() ?? '';
    final tpl = raw['promptTemplate']?.toString().trim() ?? '';
    if (id.isEmpty || title.isEmpty || tpl.isEmpty) return null;
    final parsedFields = <WenWenWorkflowField>[
      if (raw['fields'] is List)
        for (final f in raw['fields'] as List) ?WenWenWorkflowField.tryParse(f),
    ];
    final badgeRaw = raw['badge']?.toString().trim();
    return WenWenWorkflowCard(
      id: id,
      category: raw['category']?.toString().trim().isNotEmpty == true
          ? raw['category']!.toString().trim()
          : '我的进化',
      title: title,
      subtitle: raw['subtitle']?.toString().trim() ?? '',
      iconName: raw['icon']?.toString().trim().isNotEmpty == true
          ? raw['icon']!.toString().trim()
          : 'featured',
      tint: (raw['tint'] is num) ? (raw['tint'] as num).toInt() : 0,
      badge: badgeRaw == null || badgeRaw.isEmpty ? null : badgeRaw,
      fields: parsedFields.take(8).toList(),
      promptTemplate: tpl,
    );
  }
}

typedef WenWenRootfsResolver = Future<Directory?> Function();

/// 可替换的本机 rootfs 解析器（默认读取 [GuestFs.local]，单元测试可覆盖为临时目录）。
final wenwenRootfsResolverProvider = Provider<WenWenRootfsResolver>(
  (ref) => () async => (await GuestFs.local())?.root,
);

/// 问问自进化底座状态（跨页共享：频次学习 + 置顶习惯 + 偏好规则 + 对话沉淀卡 + 自造技能）。
@immutable
class WenWenEvolutionState {
  const WenWenEvolutionState({
    this.usageCounts = const {},
    this.pinnedIds = const {},
    this.localCustomCards = const [],
    this.engineCustomCards = const [],
    this.playbookRules = const [],
    this.userEvolvedSkills = const [],
    this.totalRuns = 0,
    this.loaded = false,
  });

  final Map<String, int> usageCounts;
  final Set<String> pinnedIds;
  final List<WenWenWorkflowCard> localCustomCards;
  final List<WenWenWorkflowCard> engineCustomCards;
  final List<String> playbookRules;
  final List<String> userEvolvedSkills;
  final int totalRuns;
  final bool loaded;

  /// 所有自定义与 AI 沉淀卡片（含本机引擎产出与 App 内手动自建）。
  List<WenWenWorkflowCard> get customCards {
    final byId = <String, WenWenWorkflowCard>{};
    for (final c in localCustomCards) {
      byId[c.id] = c;
    }
    for (final c in engineCustomCards) {
      byId[c.id] = c;
    }
    return List.unmodifiable(byId.values);
  }

  Set<String> get customCardIds => {
        for (final c in localCustomCards) c.id,
        for (final c in engineCustomCards) c.id,
      };

  Set<String> get engineCardIds => {for (final c in engineCustomCards) c.id};

  bool isPinned(String id) => pinnedIds.contains(id);

  bool isCustomCard(String id) => customCardIds.contains(id);

  bool isEngineEvolvedCard(String id) => engineCardIds.contains(id);

  int usageOf(String id) => usageCounts[id] ?? 0;

  /// 聚合内置/远端卡片与进化卡片，并按「置顶 > 自进化/自建 > 高频使用 > 默认顺序」稳定排序。
  List<WenWenWorkflowCard> mergedCards(List<WenWenWorkflowCard> baseCards) {
    final byId = <String, WenWenWorkflowCard>{};
    for (final c in baseCards) {
      byId[c.id] = c;
    }
    for (final c in localCustomCards) {
      byId[c.id] = c;
    }
    for (final c in engineCustomCards) {
      byId[c.id] = c;
    }
    final all = byId.values.toList();
    final orderIndex = <String, int>{
      for (var i = 0; i < all.length; i++) all[i].id: i,
    };
    final customIds = customCardIds;
    all.sort((a, b) {
      final pinDiff = (pinnedIds.contains(b.id) ? 1 : 0) - (pinnedIds.contains(a.id) ? 1 : 0);
      if (pinDiff != 0) return pinDiff;
      final evoDiff = (customIds.contains(b.id) ? 1 : 0) - (customIds.contains(a.id) ? 1 : 0);
      if (evoDiff != 0) return evoDiff;
      final useDiff = usageOf(b.id).compareTo(usageOf(a.id));
      if (useDiff != 0) return useDiff;
      return orderIndex[a.id]!.compareTo(orderIndex[b.id]!);
    });
    return List.unmodifiable(all);
  }

  /// 首屏自适应推荐胶囊：仅在用户已置顶、运行过或拥有自进化卡片时出现，做到「零打扰启动、越用越懂你」。
  WenWenWorkflowCard? topAdaptiveCard(List<WenWenWorkflowCard> baseCards) {
    final merged = mergedCards(baseCards);
    if (merged.isEmpty) return null;
    for (final card in merged) {
      if (pinnedIds.contains(card.id) || customCardIds.contains(card.id) || usageOf(card.id) > 0) {
        return card;
      }
    }
    return null;
  }

  WenWenEvolutionState copyWith({
    Map<String, int>? usageCounts,
    Set<String>? pinnedIds,
    List<WenWenWorkflowCard>? localCustomCards,
    List<WenWenWorkflowCard>? engineCustomCards,
    List<String>? playbookRules,
    List<String>? userEvolvedSkills,
    int? totalRuns,
    bool? loaded,
  }) =>
      WenWenEvolutionState(
        usageCounts: usageCounts ?? this.usageCounts,
        pinnedIds: pinnedIds ?? this.pinnedIds,
        localCustomCards: localCustomCards ?? this.localCustomCards,
        engineCustomCards: engineCustomCards ?? this.engineCustomCards,
        playbookRules: playbookRules ?? this.playbookRules,
        userEvolvedSkills: userEvolvedSkills ?? this.userEvolvedSkills,
        totalRuns: totalRuns ?? this.totalRuns,
        loaded: loaded ?? this.loaded,
      );
}

class WenWenEvolutionController extends Notifier<WenWenEvolutionState> {
  static const usageKey = 'wenwen.evolution.usage_counts_v1';
  static const pinnedKey = 'wenwen.evolution.pinned_ids_v1';
  static const localCardsKey = 'wenwen.evolution.local_cards_v1';
  static const totalRunsKey = 'wenwen.evolution.total_runs_v1';

  static const maxCustomCardsBytes = 256 * 1024;
  static const maxPlaybookBytes = 128 * 1024;
  static const maxPlaybookRules = 80;

  static const managedSkillNames = <String>{
    'dsh-go-ui',
    'dsh-go-plugin',
    'dsh-go-guide',
    'dsh-go-support',
    'companion-adapt',
    'pet-theme',
    'contract-review-pro',
    'official-document',
    'web-design-studio',
    'wenwen-self-evolve',
  };

  @override
  WenWenEvolutionState build() {
    unawaited(_init());
    return const WenWenEvolutionState();
  }

  Future<void> _init() async {
    var usage = const <String, int>{};
    var pinned = const <String>{};
    var localCards = const <WenWenWorkflowCard>[];
    var total = 0;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted) return;
      final usageRaw = prefs.getString(usageKey);
      if (usageRaw != null && usageRaw.isNotEmpty) {
        final decoded = jsonDecode(usageRaw);
        if (decoded is Map) {
          usage = {
            for (final entry in decoded.entries)
              if (entry.value is num && (entry.value as num).toInt() > 0)
                entry.key.toString(): (entry.value as num).toInt(),
          };
        }
      }
      pinned = Set.unmodifiable(prefs.getStringList(pinnedKey) ?? const <String>[]);
      total = prefs.getInt(totalRunsKey) ?? 0;
      final cardsRaw = prefs.getString(localCardsKey);
      if (cardsRaw != null && cardsRaw.isNotEmpty) {
        localCards = parseCustomCardsJson(cardsRaw);
      }
    } catch (_) {
      // 无 SharedPreferences 后端（极简测试）时优雅降级。
    }

    if (!ref.mounted) return;
    state = state.copyWith(
      usageCounts: Map.unmodifiable(usage),
      pinnedIds: pinned,
      localCustomCards: localCards,
      totalRuns: total,
      loaded: true,
    );
    await refreshEngineArtifacts();
  }

  /// 从本机 `$DSH_HOME/wenwen/` 与 `$DSH_HOME/skills/` 同步进化产物。
  Future<void> refreshEngineArtifacts() async {
    try {
      final root = await ref.read(wenwenRootfsResolverProvider)();
      if (!ref.mounted || root == null) return;
      final dshHome = Directory('${root.path}/root/.dsh');
      if (!dshHome.existsSync()) return;

      final cardsFile = File('${dshHome.path}/wenwen/custom_cards.json');
      var engineCards = const <WenWenWorkflowCard>[];
      if (cardsFile.existsSync() && cardsFile.lengthSync() <= maxCustomCardsBytes) {
        engineCards = parseCustomCardsJson(cardsFile.readAsStringSync());
      }

      final playbookFile = File('${dshHome.path}/wenwen/playbook.md');
      var rules = const <String>[];
      if (playbookFile.existsSync() && playbookFile.lengthSync() <= maxPlaybookBytes) {
        rules = parsePlaybookRules(playbookFile.readAsStringSync());
      }

      final skillsDir = Directory('${dshHome.path}/skills');
      final userSkills = <String>[];
      if (skillsDir.existsSync()) {
        for (final entity in skillsDir.listSync(followLinks: false)) {
          if (entity is! Directory) continue;
          final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull ?? '';
          if (name.isEmpty || name.startsWith('.') || managedSkillNames.contains(name)) continue;
          if (File('${entity.path}/SKILL.md').existsSync()) {
            userSkills.add(name);
          }
        }
        userSkills.sort();
      }

      if (!ref.mounted) return;
      state = state.copyWith(
        engineCustomCards: engineCards,
        playbookRules: rules,
        userEvolvedSkills: List.unmodifiable(userSkills),
      );
    } catch (_) {
      // 文件被引擎并发改写或权限异常时保留现状，不打断交互。
    }
  }

  /// 记录微应用执行次数，驱动首页自适应胶囊与排序进化。
  Future<void> recordWorkflowLaunch(String cardId) async {
    final nextUsage = Map<String, int>.from(state.usageCounts);
    nextUsage[cardId] = (nextUsage[cardId] ?? 0) + 1;
    final nextTotal = state.totalRuns + 1;
    state = state.copyWith(
      usageCounts: Map.unmodifiable(nextUsage),
      totalRuns: nextTotal,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(usageKey, jsonEncode(nextUsage));
      await prefs.setInt(totalRunsKey, nextTotal);
    } catch (_) {}
  }

  /// 置顶或取消置顶微应用卡片。
  Future<void> togglePin(String cardId) async {
    final nextPinned = Set<String>.from(state.pinnedIds);
    if (!nextPinned.add(cardId)) {
      nextPinned.remove(cardId);
    }
    state = state.copyWith(pinnedIds: Set.unmodifiable(nextPinned));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(pinnedKey, nextPinned.toList()..sort());
    } catch (_) {}
  }

  /// 在 App 内创建或更新手动自建微应用。
  Future<void> addLocalCustomCard(WenWenWorkflowCard card) async {
    final next = [
      for (final existing in state.localCustomCards)
        if (existing.id != card.id) existing,
      card,
    ];
    state = state.copyWith(localCustomCards: List.unmodifiable(next));
    await _persistLocalCards(next);
  }

  /// 删除自建或 AI 沉淀微应用；若同时位于本机 `custom_cards.json` 则安全原子移除。
  Future<void> removeCustomCard(String cardId) async {
    final nextLocal = [
      for (final c in state.localCustomCards)
        if (c.id != cardId) c,
    ];
    final nextEngine = [
      for (final c in state.engineCustomCards)
        if (c.id != cardId) c,
    ];
    final nextPinned = Set<String>.from(state.pinnedIds)..remove(cardId);
    state = state.copyWith(
      localCustomCards: List.unmodifiable(nextLocal),
      engineCustomCards: List.unmodifiable(nextEngine),
      pinnedIds: Set.unmodifiable(nextPinned),
    );
    await _persistLocalCards(nextLocal);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(pinnedKey, nextPinned.toList()..sort());
    } catch (_) {}

    try {
      final root = await ref.read(wenwenRootfsResolverProvider)();
      if (root == null) return;
      final cardsFile = File('${root.path}/root/.dsh/wenwen/custom_cards.json');
      if (!cardsFile.existsSync()) return;
      final payload = jsonEncode({
        'version': 1,
        'cards': [for (final c in nextEngine) c.toJson()],
      });
      final tmp = File('${cardsFile.path}.wenwen-tmp');
      tmp.writeAsStringSync(payload, flush: true);
      tmp.renameSync(cardsFile.path);
    } catch (_) {}
  }

  Future<void> _persistLocalCards(List<WenWenWorkflowCard> cards) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        localCardsKey,
        jsonEncode({
          'version': 1,
          'cards': [for (final c in cards) c.toJson()],
        }),
      );
    } catch (_) {}
  }

  /// 解析 `custom_cards.json` 为已校验卡片列表（容错非法结构并按 `id` 去重）。
  static List<WenWenWorkflowCard> parseCustomCardsJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      final rawList = decoded is Map ? decoded['cards'] : decoded;
      if (rawList is! List) return const [];
      final byId = <String, WenWenWorkflowCard>{};
      for (final item in rawList) {
        final card = WenWenWorkflowCard.tryParse(item);
        if (card != null) byId[card.id] = card;
      }
      return List.unmodifiable(byId.values);
    } catch (_) {
      return const [];
    }
  }

  /// 从 `playbook.md` 提取 `- ` / `* ` / 编号规则列表，忽略空行与 HTML 注释。
  static List<String> parsePlaybookRules(String markdown) {
    final rules = <String>[];
    final seen = <String>{};
    for (final rawLine in markdown.splitlinesCompat) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('<!--') || line.startsWith('#')) continue;
      final match = RegExp(r'^(?:[-*]|\d+[.)])\s+(.+)$').firstMatch(line);
      if (match == null) continue;
      final rule = match.group(1)!.trim();
      if (rule.isEmpty || !seen.add(rule)) continue;
      rules.add(rule);
      if (rules.length >= maxPlaybookRules) break;
    }
    return List.unmodifiable(rules);
  }
}

extension on String {
  List<String> get splitlinesCompat => replaceAll('\r\n', '\n').split('\n');
}

final wenwenEvolutionProvider = NotifierProvider<WenWenEvolutionController, WenWenEvolutionState>(
  WenWenEvolutionController.new,
);
