// The two skills bundled for the wenwen (问问) build: contract-review-pro and
// official-document. They ship flat under assets/skills/<name>/ with a
// manifest.json mapping each flat asset into the skill folder, exactly like
// pet-theme. These tests assert the same invariants: the manifest maps are
// loadable and complete (no target silently dropped by `_safePath`), the
// skills are managed, SKILL.md is written last, and installUiSkill lands the
// whole bundle in a temp rootfs.

import 'dart:convert';
import 'dart:io';

import 'package:dsh_app/ui_config/ui_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const skills = <String, String>{
    contractReviewSkillName: 'contract-review-pro',
    officialDocumentSkillName: 'official-document',
    webDesignStudioSkillName: 'web-design-studio',
  };

  for (final MapEntry(key: skillName, value: expectedName) in skills.entries) {
    group(skillName, () {
      late Map<String, String> declared;

      setUpAll(() {
        final manifest = jsonDecode(
          File('$appDir/assets/skills/$skillName/manifest.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        expect(manifest['name'], expectedName);
        declared = {
          for (final MapEntry(:key, :value) in (manifest['files'] as Map).entries) value as String: key as String,
        };
      });

      test('bundle loads, every manifest target is kept, managed and SKILL.md last', () async {
        final bundle = await loadUiSkillBundle(readAssetFromDisk, skillName);
        expect(bundle.name, skillName);

        // Nothing in the manifest may be silently dropped by `_safePath`.
        expect(bundle.files.keys.toSet(), containsAll(declared.keys));
        expect(bundle.files.length, declared.keys.length);

        // Must fit Android ManagedSkillRequest budgets (<=64 files, <=512 KiB/file, <=1 MiB UTF-8 total).
        expect(bundle.files.length, inInclusiveRange(1, 64));
        var totalUtf8Bytes = 0;
        for (final MapEntry(:key, :value) in bundle.files.entries) {
          final byteLen = utf8.encode(value).length;
          expect(byteLen, lessThanOrEqualTo(512 * 1024), reason: '$skillName/$key exceeds 512 KiB');
          totalUtf8Bytes += byteLen;
        }
        expect(totalUtf8Bytes, lessThanOrEqualTo(1024 * 1024), reason: '$skillName total exceeds 1 MiB');

        expect(bundle.writeOrder.last.key, 'SKILL.md');
        expect(isManagedUiSkill(bundle.skillMd), isTrue);
        expect(bundle.skillMd, contains('name: $expectedName'));
        expect(bundle.skillMd.trimLeft(), startsWith('---'));
      });

      test('installs into the engine home with every declared file', () async {
        final bundle = await loadUiSkillBundle(readAssetFromDisk, skillName);
        final root = tempRootfs();
        addTearDown(() => root.deleteSync(recursive: true));
        expect(await installUiSkill(root, bundle), UiSkillInstallResult.installed);

        final installed = Directory([root.path, 'root', '.dsh', 'skills', skillName].join('/'));
        for (final path in declared.keys) {
          expect(
            File([installed.path, path].join('/')).existsSync(),
            isTrue,
            reason: 'installed skill is missing $path',
          );
        }
      });
    });
  }
}
