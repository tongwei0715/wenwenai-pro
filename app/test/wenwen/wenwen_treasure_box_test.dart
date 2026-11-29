import 'package:dsh_app/ui/theme/app_icons.dart';
import 'package:dsh_app/ui/wenwen/wenwen_treasure_box.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('builtInWenWenWorkflows', () {
    test('every card id is unique', () {
      final ids = [for (final c in builtInWenWenWorkflows) c.id];
      expect(ids.toSet().length, ids.length,
          reason: 'duplicate ids: ${ids.where((id) => ids.where((x) => x == id).length > 1).toSet()}');
    });

    test('every card resolves a non-empty icon and has valid field defaults', () {
      for (final card in builtInWenWenWorkflows) {
        final icon = card.icon;
        expect(icon.codePoint, isNot(0), reason: '${card.id} icon must resolve to a real glyph');
        expect(card.title, isNotEmpty);
        expect(card.promptTemplate, isNotEmpty);
        for (final field in card.fields) {
          expect(field.id, isNotEmpty, reason: '${card.id} has a field with empty id');
          expect(field.label, isNotEmpty, reason: '${card.id}.${field.id} label must be non-empty');
          if (field.options.isNotEmpty) {
            expect(
              field.options,
              contains(field.defaultValue),
              reason: '${card.id}.${field.id} defaultValue must be one of its options',
            );
          }
        }
      }
    });

    test('leads with the three flagship cards and keeps the original nine', () {
      expect(builtInWenWenWorkflows.length, 12);
      expect(
        builtInWenWenWorkflows.take(3).map((c) => c.id),
        ['contract-shield', 'official-document-pro', 'web-design-studio'],
      );
      const originalIds = [
        'cross-app-price',
        'invoice-excel',
        'morning-briefing',
        'viral-copywriting',
        'app-patrol',
        'deep-research',
        'meeting-action',
        'python-data-lab',
        'smart-itinerary',
      ];
      for (final id in originalIds) {
        expect(builtInWenWenWorkflows.any((c) => c.id == id), isTrue,
            reason: 'original card $id must be preserved');
      }
    });

    test('the three flagship cards use real AppIcons', () {
      WenWenWorkflowCard byId(String id) => builtInWenWenWorkflows.firstWhere((c) => c.id == id);
      expect(byId('contract-shield').icon, AppIcons.verified);
      expect(byId('official-document-pro').icon, AppIcons.document);
      expect(byId('web-design-studio').icon, AppIcons.theme);
    });
  });

  group('flagship prompt templates', () {
    test('contract-shield renders placeholders and points to its SKILL', () {
      final card = builtInWenWenWorkflows.firstWhere((c) => c.id == 'contract-shield');
      final prompt = card.buildPrompt({
        'stance': '甲方/采购方',
        'contractType': '技术开发/SaaS',
        'rigor': '强力护盘',
        'focus': '知识产权归属',
      });
      expect(prompt, contains(r'$DSH_HOME/skills/contract-review-pro/SKILL.md'));
      expect(prompt, contains('甲方/采购方'));
      expect(prompt, contains('技术开发/SaaS'));
      expect(prompt, contains('强力护盘'));
      expect(prompt, contains('知识产权归属'));
      expect(prompt, isNot(contains('{{')));
    });

    test('official-document-pro renders placeholders and points to its SKILL', () {
      final card = builtInWenWenWorkflows.firstWhere((c) => c.id == 'official-document-pro');
      final prompt = card.buildPrompt({
        'docType': '请示',
        'mode': '深度润色 + 去 AI 味',
        'style': '向上汇报',
        'content': '拟增设一处项目里程碑',
      });
      expect(prompt, contains(r'$DSH_HOME/skills/official-document/SKILL.md'));
      expect(prompt, contains('请示'));
      expect(prompt, contains('深度润色 + 去 AI 味'));
      expect(prompt, contains('向上汇报'));
      expect(prompt, contains('拟增设一处项目里程碑'));
      expect(prompt, contains('anti-AI'));
      expect(prompt, contains('Rubric'));
      expect(prompt, isNot(contains('{{')));
    });

    test('web-design-studio renders placeholders and points to its SKILL', () {
      final card = builtInWenWenWorkflows.firstWhere((c) => c.id == 'web-design-studio');
      final prompt = card.buildPrompt({
        'genre': 'Vercel 锋利黑白',
        'form': 'SaaS 官网落地页',
        'brief': '为「星河 SaaS」做主推自动化数据分析的官网',
      });
      expect(prompt, contains(r'$DSH_HOME/skills/web-design-studio/SKILL.md'));
      expect(prompt, contains('Vercel 锋利黑白'));
      expect(prompt, contains('SaaS 官网落地页'));
      expect(prompt, contains('为「星河 SaaS」做主推自动化数据分析的官网'));
      expect(prompt, isNot(contains('{{')));
    });

    test('buildPrompt falls back to field defaults when a value is missing', () {
      final card = builtInWenWenWorkflows.firstWhere((c) => c.id == 'contract-shield');
      final prompt = card.buildPrompt(const {});
      // stance default 乙方/服务方, contractType default 通用商事, rigor default 商业平衡
      expect(prompt, contains('乙方/服务方'));
      expect(prompt, contains('通用商事'));
      expect(prompt, contains('商业平衡'));
    });
  });

  group('WenWenWorkflowField.tryParse', () {
    test('parses a valid map', () {
      final field = WenWenWorkflowField.tryParse({
        'id': 'stance',
        'label': '审查立场',
        'hint': 'hint',
        'options': ['甲方', '乙方'],
        'defaultValue': '乙方',
        'multiline': true,
      });
      expect(field, isNotNull);
      expect(field!.id, 'stance');
      expect(field.label, '审查立场');
      expect(field.hint, 'hint');
      expect(field.options, ['甲方', '乙方']);
      expect(field.defaultValue, '乙方');
      expect(field.multiline, isTrue);
    });

    test('defaults to the first option when no defaultValue is given', () {
      final field = WenWenWorkflowField.tryParse({
        'id': 'x',
        'label': 'X',
        'options': ['A', 'B'],
      });
      expect(field!.defaultValue, 'A');
    });

    test('returns null for non-map or missing id/label', () {
      expect(WenWenWorkflowField.tryParse('nope'), isNull);
      expect(WenWenWorkflowField.tryParse({'label': 'no id'}), isNull);
      expect(WenWenWorkflowField.tryParse({'id': 'no label'}), isNull);
    });
  });

  group('WenWenWorkflowCard.tryParse', () {
    test('parses a valid map', () {
      final card = WenWenWorkflowCard.tryParse({
        'id': 'web-design-studio',
        'category': '创意设计',
        'title': '网页与 UI 设计工坊',
        'subtitle': 'sub',
        'icon': 'design',
        'tint': 6,
        'badge': '设计系统',
        'fields': [
          {'id': 'genre', 'label': '视觉设计流派', 'options': ['Linear 暗黑极简']},
        ],
        'promptTemplate': '流派：{{genre}}',
      });
      expect(card, isNotNull);
      expect(card!.id, 'web-design-studio');
      expect(card.title, '网页与 UI 设计工坊');
      expect(card.icon, AppIcons.theme);
      expect(card.tint, 6);
      expect(card.badge, '设计系统');
      expect(card.fields, hasLength(1));
      expect(card.buildPrompt({'genre': 'Apple 留白叙事'}), contains('Apple 留白叙事'));
    });

    test('returns null for non-map or missing id/title/promptTemplate', () {
      expect(WenWenWorkflowCard.tryParse('nope'), isNull);
      expect(WenWenWorkflowCard.tryParse({'title': 't', 'promptTemplate': 'p'}), isNull);
      expect(WenWenWorkflowCard.tryParse({'id': 'i', 'promptTemplate': 'p'}), isNull);
      expect(WenWenWorkflowCard.tryParse({'id': 'i', 'title': 't'}), isNull);
    });

    test('defaults category to 精选推荐 when missing', () {
      final card = WenWenWorkflowCard.tryParse({
        'id': 'x',
        'title': 'X',
        'promptTemplate': 'p',
      });
      expect(card!.category, '精选推荐');
    });
  });
}
