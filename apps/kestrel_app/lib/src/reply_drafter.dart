import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kestrel_core/kestrel_core.dart';

/// Drafts replies to reviews with a language model.
abstract interface class ReplyDrafter {
  /// Null when drafts can be made, otherwise why not, for people.
  Future<String?> unavailableReason();

  /// A reply to review the developer can edit before sending.
  Future<String> draft(ReplyPrompt prompt);
}

/// Apple Intelligence's on-device model, through the macOS runner
/// (`MainFlutterWindow.swift`). The review never leaves the Mac.
class AppleIntelligenceDrafter implements ReplyDrafter {
  const AppleIntelligenceDrafter();

  static const _channel = MethodChannel('kestrel/apple_intelligence');

  @override
  Future<String?> unavailableReason() async {
    if (!Platform.isMacOS) return 'Drafts use Apple Intelligence, which needs a Mac.';
    final String? availability;
    try {
      availability = await _channel.invokeMethod<String>('availability');
    } on MissingPluginException {
      return 'Drafts use Apple Intelligence, which this build of Kestrel cannot reach.';
    }
    return switch (availability) {
      'available' => null,
      'appleIntelligenceNotEnabled' => 'Turn on Apple Intelligence in System Settings to get a draft.',
      'modelNotReady' => 'Apple Intelligence is still getting ready on this Mac. Try again in a few minutes.',
      'deviceNotEligible' => 'This Mac cannot run Apple Intelligence.',
      'systemTooOld' => 'Drafts need macOS 26 or later, with Apple Intelligence.',
      _ => 'Apple Intelligence is not available on this Mac right now.',
    };
  }

  @override
  Future<String> draft(ReplyPrompt prompt) async {
    try {
      final text = await _channel.invokeMethod<String>('draft', {
        'instructions': prompt.instructions,
        'prompt': prompt.prompt,
      });
      return (text ?? '').trim();
    } on PlatformException catch (e) {
      throw StateError('Apple Intelligence could not write a draft: ${e.message ?? e.code}');
    }
  }
}
