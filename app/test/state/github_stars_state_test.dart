import 'package:dsh_app/state/github_stars_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('WenWenAi Pro disables outbound GitHub star polling and keeps count null', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final asked = <Uri>[];
    await http.runWithClient(
      () => container.read(githubStarsProvider.notifier).refresh(),
      () => MockClient((request) async {
        asked.add(request.url);
        return http.Response('{"stars": 41460}', 200);
      }),
    );
    expect(asked, isEmpty);
    expect(container.read(githubStarsProvider), isNull);
  });
}
