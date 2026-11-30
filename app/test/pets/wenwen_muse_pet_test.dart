import 'dart:convert';
import 'dart:io';

import 'package:dsh_app/pets/pet_library.dart';
import 'package:dsh_app/pets/pet_pack.dart';
import 'package:dsh_app/pets/pet_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('wenwen-muse is the default built-in pet and first in picker order', () {
    expect(defaultPetId, 'wenwen-muse');
    expect(builtInPets.first, 'wenwen-muse');
  });

  test('wenwen-muse pack parses cleanly and passes Android overlay + PNG checks', () {
    final dir = Directory('assets/pets/wenwen-muse');
    final raw = File('${dir.path}/pack.json').readAsStringSync();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final pack = PetPack.parse(map);

    expect(pack.id, 'wenwen-muse');
    expect(pack.animations.keys, containsAll([
      'idle',
      'think',
      'type',
      'happy',
      'waking',
      'wave',
      'sleep',
      'cry',
      'swim',
    ]));
    expect(overlayPackProblem(map), isNull);

    final sheets = pack.animations.values.map((a) => a.sheet).toSet();
    for (final sheet in sheets) {
      final bytes = File('${dir.path}/$sheet').readAsBytesSync();
      expect(pngIntact(bytes), isTrue, reason: 'sheet $sheet failed pngIntact');
      final size = pngSize(bytes);
      expect(size, isNotNull, reason: 'sheet $sheet missing PNG dimensions');
      expect(size!.$1, lessThanOrEqualTo(petSheetSideCap));
      expect(size.$2, lessThanOrEqualTo(petSheetSideCap));
      expect(size.$1 * size.$2 * 4, lessThanOrEqualTo(petSheetDecodedCap));
    }
  });
}
