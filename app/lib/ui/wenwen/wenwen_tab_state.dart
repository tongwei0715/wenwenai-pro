import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/compose_inbox.dart';
import '../../state/sessions_state.dart';

/// 问问Ai Pro 底部四栏主导航页签。
enum WenWenRootTab {
  /// 主对话与超级助理首屏
  chat,

  /// 手机屏幕操控、技能库与定时自动化
  skills,

  /// 问问仔伴侣小屋、悬浮桌宠与酒馆角色剧场
  companion,

  /// 本机 Linux 容器、插件生态、远程电脑与系统设置
  studio,
}

class WenWenTabNotifier extends Notifier<WenWenRootTab> {
  @override
  WenWenRootTab build() => WenWenRootTab.chat;

  void select(WenWenRootTab tab) {
    if (state == tab) return;
    state = tab;
  }
}

final wenwenTabProvider = NotifierProvider<WenWenTabNotifier, WenWenRootTab>(WenWenTabNotifier.new);

/// 切换回「对话」主栏，开启新会话并将预设提示词填入输入框（不自动发送，方便补充细节）。
void composeInWenWenChat(
  WidgetRef ref,
  String prompt, {
  String? note,
  bool voice = false,
}) {
  HapticFeedback.selectionClick();
  ref.read(wenwenTabProvider.notifier).select(WenWenRootTab.chat);
  ref.read(currentSessionProvider.notifier).select(null);
  ref.read(composeInboxProvider.notifier).push(
        ComposeRequest(
          text: prompt,
          voice: voice,
          note: note ?? '已填入效率指令，可补充细节后发送',
        ),
      );
}
