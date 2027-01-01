import '../l10n/l10n.dart';

/// Build-time app metadata.
///
/// There is no package_info plugin in the dependency set, so the version is a
/// constant kept in sync with `pubspec.yaml` (checked by tooling tests). Release builds can
/// override it with `--dart-define=DSH_APP_VERSION=1.2.0+7`.
abstract final class AppInfo {
  static const version = String.fromEnvironment('DSH_APP_VERSION', defaultValue: '2.4.0+1');

  /// "1.0.0 (1)" for display.
  static String get displayVersion {
    final parts = version.split('+');
    return parts.length == 2 ? '${parts[0]} (${parts[1]})' : version;
  }

  /// The app's name as the phone shows it: launcher, Recents, notifications, system
  /// settings, the licence page. Matches `android:label` in AndroidManifest.xml.
  static const name = '问问Ai Pro';

  /// The in-app wordmark: the drawer's lockup, the welcome page and the brand mark's
  /// spoken label.
  static const wordmark = '问问Ai Pro';

  /// Required wording: the app is built on DSH but is not an official DeepSeek product.
  /// Shown on the About and licence pages.
  static String get disclaimer => appL10n.stateAppDisclaimer;

  /// The line under the brand mark (welcome page, 关于 dsh-go).
  static String get slogan => appL10n.appSlogan;

  /// Official download channels for WenWenAi Pro.
  static const officialRepo = 'tongwei0715/wenwenai-pro';
  static const officialRepoHost = 'github.com/$officialRepo';
  static const officialRepoUrl = 'https://github.com/$officialRepo';
  static const contributorsUrl = '$officialRepoUrl/graphs/contributors';

  /// Link to this project's own licensing terms.
  static String projectLicenseUrl(String language) {
    final readme = language == 'zh' ? 'README.md' : 'README.en.md';
    return '$officialRepoUrl/blob/main/$readme';
  }

  static const officialWebsiteHost = 'wenwenai.cn';
  static const officialWebsiteUrl = 'https://wenwenai.cn';

  /// Brand & official links.
  static const author = 'wenwenai.cn';
  static const authorWebsiteHost = 'wenwenai.cn';
  static const authorWebsiteUrl = 'https://wenwenai.cn';
  static const authorBilibiliName = '问问Ai';
  static const authorBilibiliUrl = 'https://wenwenai.cn';
  static const authorXHandle = '@wenwenai';
  static const authorXUrl = 'https://wenwenai.cn';
  static const authorGithubUrl = 'https://wenwenai.cn';

  static const deepseekPlatform = 'https://platform.deepseek.com/api_keys';
  static const remoteConsole = 'https://dsh.r2049.cn/app';

  /// Remote relay bridge identifier.
  static const remotePluginPackage = 'ds-harness-remote';
  static const remoteProject = 'WenWen Remote Bridge';
  static const remoteProjectUrl = 'https://wenwenai.cn';
}
