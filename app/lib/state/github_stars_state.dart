// The project's star count on GitHub, disabled in WenWenAi Pro so no requests
// are sent to upstream share hosts or repositories.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Null in WenWenAi Pro (network star count polling is disabled).
final githubStarsProvider = NotifierProvider<GithubStars, int?>(GithubStars.new);

class GithubStars extends Notifier<int?> {
  @override
  int? build() => null;

  /// No-op in WenWenAi Pro: never queries upstream endpoints.
  Future<void> refresh() async {}
}
