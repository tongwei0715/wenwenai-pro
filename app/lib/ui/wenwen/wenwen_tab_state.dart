import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../state/compose_inbox.dart';
import '../../state/sessions_state.dart';
import '../../state/ui_mode_state.dart';
import '../../state/web_target.dart';

/// 开启新会话并将预设提示词填入输入框（不自动发送，方便补充细节）。
void composeInWenWenChat(
  WidgetRef ref,
  String prompt, {
  String? note,
  bool voice = false,
}) {
  HapticFeedback.selectionClick();
  final request = ComposeRequest(
    text: prompt,
    voice: voice,
    note: note ?? appL10n.wenwenComposeDefaultNote,
  );
  if (ref.read(uiModeProvider).web) {
    ref.read(webOpenProvider.notifier).request(const DshWebTarget(newSession: true), compose: request);
    return;
  }
  ref.read(currentSessionProvider.notifier).select(null);
  ref.read(composeInboxProvider.notifier).push(request);
}
