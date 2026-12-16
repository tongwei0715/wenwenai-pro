import 'dart:convert';
import 'dart:io';

import 'package:dsh_app/state/wenwen_evolution_state.dart';
import 'package:dsh_app/ui_config/ui_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundle: manifest maps SKILL.md last, valid managed frontmatter and small size', () async {
    final bundle = await loadUiSkillBundle(readAssetFromDisk, wenwenSelfEvolveSkillName);
    expect(bundle.name, wenwenSelfEvolveSkillName);
    expect(
      bundle.files.keys,
      containsAll(['SKILL.md', ['references', 'card-schema.md'].join('/')]),
    );
    expect(bundle.writeOrder.last.key, 'SKILL.md');
    expect(isManagedUiSkill(bundle.skillMd), isTrue);
    expect(bundle.skillMd, contains('name: wenwen-self-evolve'));

    final totalBytes = bundle.files.values.fold<int>(0, (sum, text) => sum + utf8.encode(text).length);
    expect(totalBytes, lessThan(64 * 1024));
  });

  test('reference card-schema example parses cleanly with WenWenWorkflowCard', () async {
    final bundle = await loadUiSkillBundle(readAssetFromDisk, wenwenSelfEvolveSkillName);
    final schemaDoc = bundle.files[['references', 'card-schema.md'].join('/')]!;
    final match = RegExp(r'```json\s*([\s\S]*?)```').firstMatch(schemaDoc);
    expect(match, isNotNull);

    final cards = WenWenEvolutionController.parseCustomCardsJson(match!.group(1)!);
    expect(cards, hasLength(1));
    final card = cards.single;
    expect(card.id, 'evolved-weekly-sync');
    expect(card.fields, hasLength(2));
    final prompt = card.buildPrompt({'audience': '跨部门同步', 'notes': '上线 1.8.304 自进化中枢'});
    expect(prompt, contains('跨部门同步'));
    expect(prompt, contains('上线 1.8.304 自进化中枢'));
  });

  test('installs into local DSH home and updates only when managed', () async {
    final bundle = await loadUiSkillBundle(readAssetFromDisk, wenwenSelfEvolveSkillName);
    final root = tempRootfs();
    addTearDown(() => root.deleteSync(recursive: true));
    expect(await installUiSkill(root, bundle), UiSkillInstallResult.installed);
    final installedDir = Directory([root.path, 'root', '.dsh', 'skills', wenwenSelfEvolveSkillName].join('/'));
    expect(File([installedDir.path, 'SKILL.md'].join('/')).existsSync(), isTrue);
    expect(File([installedDir.path, 'references', 'card-schema.md'].join('/')).existsSync(), isTrue);
    expect(await installUiSkill(root, bundle), UiSkillInstallResult.unchanged);
  });
}
