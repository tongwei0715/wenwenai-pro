import 'package:dsh_app/ui/chat/composer.dart';
import 'package:dsh_app/ui/chat/mention/mention_text_controller.dart';
import 'package:dsh_app/ui/chat/voice/voice_bridge.dart';
import 'package:dsh_app/ui/chat/voice/voice_controller.dart';
import 'package:dsh_app/ui/chat/widgets/attachments.dart';
import 'package:dsh_app/ui/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../chat/support/composer_fakes.dart';
import '../../chat/support/harness.dart';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('long-pressing empty composer opens Paste toolbar instead of starting voice', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.hasStrings') return {'value': true};
        if (call.method == 'Clipboard.getData') return {'text': '剪贴板测试'};
        return null;
      },
    );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final bridge = FakeVoiceBridge();
    final input = MentionTextController();
    final voice = VoiceInputController(input: input, bridge: bridge, client: () => null, observeLifecycle: false);
    addTearDown(voice.dispose);

    usePhoneView(tester);
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Composer(
                  controller: input,
                  connected: true,
                  running: false,
                  onSend: () {},
                  onStop: () {},
                  leading: AttachButton(onPressed: () {}),
                  voice: voice,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final field = find.byType(TextField);
    await tester.longPress(field);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(bridge.calls, isEmpty);
    expect(voice.phase, VoicePhase.idle);
    expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);

    final pasteLabel = MaterialLocalizations.of(tester.element(field)).pasteButtonLabel;
    await tester.tap(find.descendant(of: find.byType(AdaptiveTextSelectionToolbar), matching: find.text(pasteLabel)));
    await tester.pump();
    expect(input.text, '剪贴板测试');

    // Focused empty composer also keeps native long-press paste.
    input.clear();
    await tester.tap(field);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.longPress(field);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(bridge.calls, isEmpty);
    expect(voice.phase, VoicePhase.idle);
    expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AdaptiveTextSelectionToolbar), matching: find.text(pasteLabel)));
    await tester.pump();
    expect(input.text, '剪贴板测试');

    // Holding the mic button still triggers dictation and stops on release.
    input.clear();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final touch = await tester.startGesture(tester.getCenter(find.byIcon(AppIcons.voice)));
    await tester.pump(const Duration(milliseconds: 600));
    expect(bridge.calls, ['permission', 'recognizer']);
    expect(voice.phase, VoicePhase.listening);
    await touch.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(bridge.calls, ['permission', 'recognizer', 'stop']);
    expect(voice.phase, VoicePhase.transcribing);
    bridge.emit(const VoiceEnd());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(voice.phase, VoicePhase.idle);
  });
}
