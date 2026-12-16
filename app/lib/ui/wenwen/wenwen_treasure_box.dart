import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../state/wenwen_evolution_state.dart';
import '../common/app_sheet.dart';
import '../common/capsule_chip.dart';
import '../common/pressable.dart';
import '../common/sheet_title_bar.dart';
import '../common/tile_grid.dart';
import '../settings/settings_widgets.dart';
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'wenwen_brand_hooks.dart';
import 'wenwen_evolution_page.dart';
import 'wenwen_tab_state.dart';

export '../../state/wenwen_evolution_state.dart' show WenWenWorkflowCard, WenWenWorkflowField;

extension WenWenWorkflowCardIcon on WenWenWorkflowCard {
  IconData get icon => switch (iconName) {
        'phone' => AppIcons.phoneControl,
        'table' => AppIcons.spreadsheet,
        'alarm' => AppIcons.automation,
        'web' => AppIcons.webSearch,
        'code' => AppIcons.terminal,
        'todo' => AppIcons.todo,
        'write' => AppIcons.write,
        'shield' => AppIcons.permissions,
        'contract' => AppIcons.verified,
        'document' => AppIcons.document,
        'design' => AppIcons.theme,
        'travel' => AppIcons.travel,
        'chart' => AppIcons.chart,
        _ => AppIcons.featured,
      };
}

/// 内置 12 款高频旗舰场景微应用卡片（前 3 款为专业技能/设计系统旗舰卡）。
const builtInWenWenWorkflows = <WenWenWorkflowCard>[
  WenWenWorkflowCard(
    id: 'contract-shield',
    category: '专业法务',
    title: '合同审核 Pro',
    subtitle: '七步专业审核 · 8 维风险评分 · 直接可替换的修订条款',
    iconName: 'contract',
    tint: 5,
    badge: '专业技能',
    fields: [
      WenWenWorkflowField(
        id: 'stance',
        label: '审查立场',
        options: ['甲方/采购方', '乙方/服务方', '中立第三方', '个人维权/租房劳务'],
        defaultValue: '乙方/服务方',
      ),
      WenWenWorkflowField(
        id: 'contractType',
        label: '合同类型',
        options: ['采购/销售', '技术开发/SaaS', '劳务/雇佣', '租赁/合作', '通用商事'],
        defaultValue: '通用商事',
      ),
      WenWenWorkflowField(
        id: 'rigor',
        label: '审查尺度',
        options: ['强力护盘', '商业平衡', '快速排雷'],
        defaultValue: '商业平衡',
      ),
      WenWenWorkflowField(
        id: 'focus',
        label: '重点关注与背景说明',
        hint: '例如：违约金上限、知识产权归属、结款周期；也可留空，进入对话后直接发送合同文件',
        multiline: true,
      ),
    ],
    promptTemplate:
        '请先读取并严格遵循 `\$DSH_HOME/skills/contract-review-pro/SKILL.md`，按「合同审核 Pro」的完整七步专业审核执行：立场确认 → 框架审阅 → 通用+专项门禁 → 8 维风险评分 → 可直接替换的修订条款与汇总报告。\n\n审查立场：{{stance}}\n合同类型：{{contractType}}\n审查尺度：{{rigor}}\n重点关注与背景：{{focus}}\n\n请按该 SKILL 的模板逐条输出：风险点、风险等级、修订条款与最终建议。',
  ),
  WenWenWorkflowCard(
    id: 'official-document-pro',
    category: '效率办公',
    title: '公文写作与润色',
    subtitle: '规范文种模板 · 去 AI 味 · 质量评分 Rubric 把关',
    iconName: 'document',
    tint: 3,
    badge: '专业技能',
    fields: [
      WenWenWorkflowField(
        id: 'docType',
        label: '公文文种',
        options: ['通知', '请示', '报告', '函', '会议纪要', '领导讲话稿', '工作总结'],
        defaultValue: '通知',
      ),
      WenWenWorkflowField(
        id: 'mode',
        label: '任务模式',
        options: ['从零规范起草', '深度润色 + 去 AI 味', '公文格式与措辞体检'],
        defaultValue: '从零规范起草',
      ),
      WenWenWorkflowField(
        id: 'style',
        label: '行文风格',
        options: ['庄重权威', '务实精炼', '向上汇报'],
        defaultValue: '庄重权威',
      ),
      WenWenWorkflowField(
        id: 'content',
        label: '核心事实要点或待润色草稿',
        hint: '例如：关于开展 XX 工作的通知要点 / 直接粘贴待润色草稿',
        multiline: true,
      ),
    ],
    promptTemplate:
        '请先读取并严格遵循 `\$DSH_HOME/skills/official-document/SKILL.md`，按其结构模板、去 AI 味（anti-AI + humanizer）与质量评分 Rubric 产出终稿。\n\n公文文种：{{docType}}\n任务模式：{{mode}}\n行文风格：{{style}}\n核心事实要点或待润色草稿：\n{{content}}\n\n请输出格式规范、措辞得体、无 AI 味的高质量公文终稿。',
  ),
  WenWenWorkflowCard(
    id: 'web-design-studio',
    category: '创意设计',
    title: '网页与 UI 设计工坊',
    subtitle: '六套顶尖设计系统 Token · 反 AI 廉价感红线',
    iconName: 'design',
    tint: 6,
    badge: '设计系统',
    fields: [
      WenWenWorkflowField(
        id: 'genre',
        label: '视觉设计流派',
        options: [
          'Linear 暗黑极简',
          'Stripe 精致商务',
          'Vercel 锋利黑白',
          'Apple 留白叙事',
          'Notion 温润文档',
          'Editorial 杂志编辑风',
        ],
        defaultValue: 'Linear 暗黑极简',
      ),
      WenWenWorkflowField(
        id: 'form',
        label: '交付形态',
        options: ['单文件响应式 HTML', 'SaaS 官网落地页', '移动端卡片/海报', '数据仪表盘'],
        defaultValue: '单文件响应式 HTML',
      ),
      WenWenWorkflowField(
        id: 'brief',
        label: '页面主题与核心内容',
        hint: '例如：为「星河 SaaS」做一个官网落地页，主推自动化数据分析',
        multiline: true,
      ),
    ],
    promptTemplate:
        '请先读取 `\$DSH_HOME/skills/web-design-studio/SKILL.md`，并加载所选流派的对应规范文档，严格按该设计系统的 Token 产出高审美代码。\n\n视觉设计流派：{{genre}}\n交付形态：{{form}}\n页面主题与核心内容：\n{{brief}}\n\n请输出一个自包含的响应式 HTML（内联 CSS，含排版层级、精准色值、留白节奏、明暗适配与微交互），并规避 AI 紫蓝渐变廉价感。',
  ),
  WenWenWorkflowCard(
    id: 'cross-app-price',
    category: '手机跑腿',
    title: '全网跨端比价官',
    subtitle: '自动唤起购物与外卖应用检索规格与到手价',
    iconName: 'phone',
    tint: 4,
    badge: '控屏热门',
    fields: [
      WenWenWorkflowField(
        id: 'item',
        label: '想比价的商品或外卖',
        hint: '例如：iPhone 16 Pro 256G 原色钛金属 / 生椰拿铁两杯',
      ),
      WenWenWorkflowField(
        id: 'strategy',
        label: '比价偏好',
        options: ['最低到手价优先', '官方自营正品优先', '最快配送时效优先'],
        defaultValue: '最低到手价优先',
      ),
    ],
    promptTemplate:
        '请调用手机屏幕操控能力，帮我针对「{{item}}」进行跨应用检索比价（偏好：{{strategy}}）。请汇总各平台的商品规格、优惠后到手价、运费及时效，最后用清晰的对比表格给出购买建议。',
  ),
  WenWenWorkflowCard(
    id: 'invoice-excel',
    category: '效率办公',
    title: '发票报销核算出表',
    subtitle: '提取多张截图或 PDF 明细，精准求和并导出表格',
    iconName: 'table',
    tint: 2,
    badge: '容器算力',
    fields: [
      WenWenWorkflowField(
        id: 'scene',
        label: '报销类型',
        options: ['差旅交通与住宿', '团队餐饮团建', '日常办公采购', '混合项目支出'],
        defaultValue: '差旅交通与住宿',
      ),
      WenWenWorkflowField(
        id: 'format',
        label: '输出形式',
        options: ['Markdown表格 + 生成CSV文件', '仅输出分类汇总表'],
        defaultValue: 'Markdown表格 + 生成CSV文件',
      ),
    ],
    promptTemplate:
        '我将上传「{{scene}}」相关的发票或账单文件。请逐一提取开票日期、商户名称、明细项目、税额与价税合计，使用本机 Python 精确校验总金额，并按「{{format}}」输出报销清单。',
  ),
  WenWenWorkflowCard(
    id: 'morning-briefing',
    category: '效率办公',
    title: '早八行业情报定时官',
    subtitle: '每天准点联网巡检关键赛道，生成精炼内参推送',
    iconName: 'alarm',
    tint: 1,
    badge: '定时任务',
    fields: [
      WenWenWorkflowField(
        id: 'topic',
        label: '关注的行业或关键词',
        hint: '例如：大模型Agent、跨境电商、新能源与宏观财经',
        defaultValue: 'AI 大模型与科技创业',
      ),
      WenWenWorkflowField(
        id: 'time',
        label: '每日推送时间',
        options: ['每天 08:00', '每天 08:30', '每天 09:00', '每天 21:30 晚报'],
        defaultValue: '每天 08:30',
      ),
    ],
    promptTemplate:
        '请帮我创建一个「{{time}}」执行的定时自动化任务：联网检索过去 24 小时关于「{{topic}}」的重要新闻、产品发布与数据变化，去重核验后提炼成 5 条高信息密度简报（每条附一句话商业洞察）。',
  ),
  WenWenWorkflowCard(
    id: 'viral-copywriting',
    category: '自媒体搞钱',
    title: '爆款图文与短视频脚本',
    subtitle: '黄金 3 秒钩子 + 痛点拆解 + 高互动评论区引导',
    iconName: 'write',
    tint: 7,
    fields: [
      WenWenWorkflowField(
        id: 'platform',
        label: '发布平台',
        options: ['小红书高赞种草图文', '抖音/视频号 60 秒口播', '公众号深度干货长文'],
        defaultValue: '小红书高赞种草图文',
      ),
      WenWenWorkflowField(
        id: 'subject',
        label: '核心产品或分享主题',
        hint: '例如：用问问Ai十分钟搞定一周竞品周报',
      ),
    ],
    promptTemplate:
        '请作为资深新媒体操盘手，围绕主题「{{subject}}」创作一篇适配「{{platform}}」的爆款内容：1. 给出 5 个高点击率备选标题；2. 编写完整正文或分镜台词（含前 3 秒强留存钩子）；3. 附带热门标签与评论区置顶互动话术。',
  ),
  WenWenWorkflowCard(
    id: 'app-patrol',
    category: '手机跑腿',
    title: '跨应用通知与待办巡检',
    subtitle: '替你浏览指定应用动态，过滤噪音只留关键事项',
    iconName: 'phone',
    tint: 5,
    fields: [
      WenWenWorkflowField(
        id: 'apps',
        label: '要巡检的应用或页面',
        hint: '例如：工作群未读消息、物流进度、店铺后台数据',
      ),
      WenWenWorkflowField(
        id: 'focus',
        label: '汇报重点',
        options: ['仅列出需我拍板/回复的事项', '完整动态摘要 + 紧急度排序'],
        defaultValue: '仅列出需我拍板/回复的事项',
      ),
    ],
    promptTemplate:
        '请使用手机屏幕操控能力依次查看「{{apps}}」，读取最新状态后按「{{focus}}」为我整理一份清爽的巡检简报（请勿擅自发送任何消息或点击付款按钮）。',
  ),
  WenWenWorkflowCard(
    id: 'deep-research',
    category: '深度科研',
    title: '多源交叉核验投研报告',
    subtitle: '自动搜索权威来源、对比正反观点并附带出处链接',
    iconName: 'web',
    tint: 0,
    fields: [
      WenWenWorkflowField(
        id: 'query',
        label: '调研课题或公司/技术',
        hint: '例如：2026 端侧 AI 智能体硬件生态与商业化路径',
      ),
      WenWenWorkflowField(
        id: 'depth',
        label: '报告规格',
        options: ['3分钟高管速览版', '深度结构化分析（含数据对比表）'],
        defaultValue: '深度结构化分析（含数据对比表）',
      ),
    ],
    promptTemplate:
        '请针对课题「{{query}}」开展多轮联网深度检索与交叉验证，按「{{depth}}」输出报告：涵盖核心现状、关键玩家对比表、技术/商业壁垒、潜在风险及信息来源出处。',
  ),
  WenWenWorkflowCard(
    id: 'meeting-action',
    category: '效率办公',
    title: '杂乱纪要秒变行动表',
    subtitle: '提炼三句话结论、卡点风险与带截止日的 Todo',
    iconName: 'todo',
    tint: 3,
    fields: [
      WenWenWorkflowField(
        id: 'style',
        label: '整理风格',
        options: ['向上汇报精简版', '项目组落地执行表（含责任人列）'],
        defaultValue: '项目组落地执行表（含责任人列）',
      ),
      WenWenWorkflowField(
        id: 'raw',
        label: '粘贴会议记录或语音转写草稿（可留空进对话再发）',
        hint: '直接粘贴杂乱文字，或留空后在对话里上传录音/文档…',
        multiline: true,
      ),
    ],
    promptTemplate:
        '请按「{{style}}」帮我重构以下会议纪要：\n1. 核心结论（不超过3条）；\n2. 关键分歧与风险预警；\n3. 可执行行动清单表格（事项 / 负责人 / 优先级 / 建议节点）。\n\n原始材料：\n{{raw}}',
  ),
  WenWenWorkflowCard(
    id: 'python-data-lab',
    category: '深度科研',
    title: '本机数据清洗与图表室',
    subtitle: '在 Ubuntu 容器内写代码跑通统计分析并出图',
    iconName: 'chart',
    tint: 6,
    fields: [
      WenWenWorkflowField(
        id: 'goal',
        label: '数据处理目标',
        options: ['清洗异常值并生成趋势图', '多表合并汇总导出新表', '编写自动化批处理脚本'],
        defaultValue: '清洗异常值并生成趋势图',
      ),
      WenWenWorkflowField(
        id: 'note',
        label: '数据说明或具体指标',
        hint: '例如：按月统计各渠道销售额环比与TOP10单品',
      ),
    ],
    promptTemplate:
        '请在本机工作区使用 Python 完成「{{goal}}」（具体指标要求：{{note}}）。请直接运行脚本验证无报错，展示关键统计结论并将生成的结果文件或图表呈现给我。',
  ),
  WenWenWorkflowCard(
    id: 'smart-itinerary',
    category: '生活管家',
    title: '反特种兵松弛感路书',
    subtitle: '顺路不折腾、地道馆子与实时预算精细规划',
    iconName: 'travel',
    tint: 4,
    fields: [
      WenWenWorkflowField(
        id: 'dest',
        label: '目的地与天数',
        hint: '例如：泉州 3 天 2 晚 / 京都红叶季 5 天',
      ),
      WenWenWorkflowField(
        id: 'vibe',
        label: '出行偏好',
        options: ['松弛感小众不排队', '本地老饕美食暴走', '带父母/小朋友轻松游'],
        defaultValue: '松弛感小众不排队',
      ),
    ],
    promptTemplate:
        '请帮我定制一份「{{dest}}」的「{{vibe}}」旅行路书：按天规划完全顺路、不走回头路的动线，推荐本地人常去的口碑餐厅（避开纯网红坑），并附带交通衔接建议与分项预算表。',
  ),
];

List<WenWenWorkflowCard>? _cachedRemoteWorkflows;

/// 优先加载官网 `https://wenwenai.cn/pro/cards.json` 云端热更卡片；仅成功后缓存，离线或失败时自动保留重试能力。
final wenwenWorkflowsProvider = FutureProvider.autoDispose<List<WenWenWorkflowCard>>((ref) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  try {
    final req = await client
        .getUrl(Uri.parse('https://wenwenai.cn/pro/cards.json'))
        .timeout(const Duration(seconds: 4));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final resp = await req.close().timeout(const Duration(seconds: 4));
    if (resp.statusCode == 200) {
      final bytes = <int>[];
      const maxCardBytes = 512 * 1024;
      await for (final chunk in resp.timeout(const Duration(seconds: 4))) {
        bytes.addAll(chunk);
        if (bytes.length > maxCardBytes) return _cachedRemoteWorkflows ?? builtInWenWenWorkflows;
      }
      final body = utf8.decode(bytes);
      final decoded = jsonDecode(body);
      final rawList = decoded is Map ? decoded['cards'] : decoded;
      if (rawList is List) {
        final remote = [for (final item in rawList) ?WenWenWorkflowCard.tryParse(item)];
        if (remote.isNotEmpty) {
          _cachedRemoteWorkflows = List.unmodifiable(remote);
          return _cachedRemoteWorkflows!;
        }
      }
    }
  } catch (_) {
    // 官网未放置 cards.json 或离线时静默使用缓存或内置精选库
  } finally {
    client.close(force: true);
  }
  return _cachedRemoteWorkflows ?? builtInWenWenWorkflows;
});

/// 打开单个微应用卡片的可视化参数配置抽屉。
Future<void> showWenWenWorkflowSheet(
  BuildContext context,
  WidgetRef ref,
  WenWenWorkflowCard card,
) {
  HapticFeedback.selectionClick();
  return showAppSheet<void>(
    context,
    isScrollControlled: true,
    builder: (sheetCtx) => _WorkflowConfigSheet(card: card),
  );
}

class _WorkflowConfigSheet extends ConsumerStatefulWidget {
  const _WorkflowConfigSheet({required this.card});

  final WenWenWorkflowCard card;

  @override
  ConsumerState<_WorkflowConfigSheet> createState() => _WorkflowConfigSheetState();
}

class _WorkflowConfigSheetState extends ConsumerState<_WorkflowConfigSheet> {
  late final Map<String, String> _choices = {
    for (final f in widget.card.fields)
      if (f.options.isNotEmpty) f.id: f.defaultValue,
  };
  late final Map<String, TextEditingController> _controllers = {
    for (final f in widget.card.fields)
      if (f.options.isEmpty) f.id: TextEditingController(text: f.defaultValue),
  };

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _launch() {
    final l10n = context.l10n;
    final values = <String, String>{
      ..._choices,
      for (final entry in _controllers.entries) entry.key: entry.value.text,
    };
    final prompt = widget.card.buildPrompt(values, unspecifiedText: l10n.wenwenFieldUnspecified);
    final note = l10n.wenwenTreasureDefaultNote(widget.card.title);
    unawaited(ref.read(wenwenEvolutionProvider.notifier).recordWorkflowLaunch(widget.card.id));
    // 同步退回到对话首页（不仅关掉底部抽屉），避免停留在百宝箱页。
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    composeInWenWenChat(ref, prompt, note: note);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final evo = ref.watch(wenwenEvolutionProvider);
    final pinned = evo.isPinned(widget.card.id);
    final canDelete = evo.isCustomCard(widget.card.id);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTitleBar(widget.card.title),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.card.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(color: dsh.textTertiary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CapsuleChoiceChip(
                          label: pinned ? l10n.wenwenEvolutionUnpin : l10n.wenwenEvolutionPin,
                          selected: pinned,
                          onSelected: () {
                            HapticFeedback.selectionClick();
                            unawaited(ref.read(wenwenEvolutionProvider.notifier).togglePin(widget.card.id));
                          },
                        ),
                        if (canDelete) ...[
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: l10n.wenwenEvolutionDelete,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(AppIcons.delete, size: 18, color: dsh.danger),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              unawaited(
                                ref.read(wenwenEvolutionProvider.notifier).removeCustomCard(widget.card.id),
                              );
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    for (final field in widget.card.fields) ...[
                      Text(
                        field.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (field.options.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final opt in field.options)
                              CapsuleChoiceChip(
                                label: opt,
                                selected: _choices[field.id] == opt,
                                onSelected: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _choices[field.id] = opt);
                                },
                              ),
                          ],
                        )
                      else
                        TextField(
                          controller: _controllers[field.id],
                          minLines: field.multiline ? 3 : 1,
                          maxLines: field.multiline ? 5 : 2,
                          decoration: InputDecoration(
                            hintText: field.hint,
                            filled: true,
                            fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: AppShape.radiusMd,
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 4),
                    FilledButton.icon(
                      onPressed: _launch,
                      icon: const Icon(AppIcons.running, size: 18),
                      label: Text(
                        WenWenBrand.isMechaPersona(context)
                            ? context.l10n.wenwenRunWorkflowMecha
                            : context.l10n.wenwenRunWorkflow,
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

/// 问问百宝箱全屏工坊页。
class WenWenTreasureBoxPage extends ConsumerStatefulWidget {
  const WenWenTreasureBoxPage({super.key});

  @override
  ConsumerState<WenWenTreasureBoxPage> createState() => _WenWenTreasureBoxPageState();
}

class _WenWenTreasureBoxPageState extends ConsumerState<WenWenTreasureBoxPage> {
  String? _selectedCategory;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(wenwenEvolutionProvider.notifier).refreshEngineArtifacts());
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);

    final asyncCards = ref.watch(wenwenWorkflowsProvider);
    final baseCards = asyncCards.value ?? builtInWenWenWorkflows;
    final evo = ref.watch(wenwenEvolutionProvider);
    final mergedCards = evo.mergedCards(baseCards);

    final allCat = l10n.wenwenTreasureAllCategory;
    final smartCat = l10n.wenwenTreasureSmartCategory;
    final hasSmart = mergedCards.any(
      (c) => evo.isPinned(c.id) || evo.isCustomCard(c.id) || evo.usageOf(c.id) > 0,
    );
    final categories = <String>{
      allCat,
      if (hasSmart) smartCat,
      for (final c in mergedCards) c.category,
    }.toList();
    final activeCategory = _selectedCategory != null && categories.contains(_selectedCategory)
        ? _selectedCategory!
        : allCat;

    final q = _query.trim().toLowerCase();
    final filtered = [
      for (final c in mergedCards)
        if ((activeCategory == allCat ||
                (activeCategory == smartCat
                    ? (evo.isPinned(c.id) || evo.isCustomCard(c.id) || evo.usageOf(c.id) > 0)
                    : c.category == activeCategory)) &&
            (q.isEmpty ||
                c.title.toLowerCase().contains(q) ||
                c.subtitle.toLowerCase().contains(q) ||
                c.category.toLowerCase().contains(q)))
          c,
    ];

    return AppPage.list(
      title: l10n.wenwenTreasureTitle,
      subtitle: Text(l10n.wenwenTreasureSubtitle),
      actions: [
        GlassIconButton(
          icon: AppIcons.generating,
          tooltip: l10n.wenwenEvolutionTitle,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WenWenEvolutionPage()),
          ),
        ),
        GlassIconButton(
          icon: AppIcons.add,
          tooltip: l10n.wenwenEvolutionManualCreate,
          onPressed: () => unawaited(showWenWenCreateWorkflowSheet(context)),
        ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: l10n.wenwenTreasureSearchHint,
              prefixIcon: const Icon(AppIcons.search, size: 18),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.commonClear,
                      icon: const Icon(AppIcons.clear, size: 16),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    ),
              filled: true,
              fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: AppShape.radiusMd,
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              for (final (i, cat) in categories.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                CapsuleChoiceChip(
                  label: cat,
                  selected: activeCategory == cat,
                  onSelected: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCategory = cat == allCat ? null : cat);
                  },
                ),
              ],
            ],
          ),
        ),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Center(
              child: Text(
                l10n.wenwenTreasureSearchEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(color: dsh.textTertiary),
              ),
            ),
          )
        else
          TileGrid(
            children: [
              for (final card in filtered)
                FeatureCard(
                  icon: card.icon,
                  tint: card.tint,
                  badge: evo.isPinned(card.id)
                      ? l10n.wenwenEvolutionPinnedBadge
                      : (card.badge ?? card.category),
                  title: card.title,
                  subtitle: card.subtitle,
                  onTap: () => unawaited(showWenWenWorkflowSheet(context, ref, card)),
                ),
            ],
          ),
      ],
    );
  }
}

/// 嵌入在「控屏与技能」顶部的问问百宝箱精选入口横幅。
class WenWenTreasureBanner extends ConsumerWidget {
  const WenWenTreasureBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final rim = dark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.onSurface.withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Pressable(
        child: GlassSurface(
          tier: GlassTier.card,
          borderRadius: AppShape.radiusLg,
          child: Material(
            type: MaterialType.transparency,
            shape: RoundedSuperellipseBorder(
              borderRadius: AppShape.radiusLg,
              side: BorderSide(color: rim, width: 0.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WenWenTreasureBoxPage()),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Row(
                  children: [
                    const SettingsIcon(AppIcons.featured, tint: 1),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.wenwenTreasureBannerTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.wenwenTreasureBannerSub,
                            style: theme.textTheme.bodySmall?.copyWith(color: dsh.textTertiary),
                          ),
                        ],
                      ),
                    ),
                    Icon(AppIcons.disclosure, size: 18, color: dsh.textTertiary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
