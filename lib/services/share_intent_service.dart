import 'dart:async';

import 'package:flutter/services.dart';

/// Links shared to Videospot from other apps: on YouTube, Condividi and then
/// Videospot. The Android side is `MainActivity.kt`.
///
/// Listen to [links] first, then call [start]: links shared while the app
/// was closed arrive right after [start], the others as they are shared.
class ShareIntentService {
  ShareIntentService._();

  static final ShareIntentService instance = ShareIntentService._();

  static const MethodChannel _channel = MethodChannel('videospot/share');

  final StreamController<String> _links = StreamController.broadcast();
  bool _started = false;
  String? _last;
  DateTime? _lastAt;

  Stream<String> get links => _links.stream;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _channel.setMethodCallHandler((call) async {
      final text = call.arguments;
      if (call.method == 'shared' && text is String) _emit(text);
      return null;
    });
    try {
      final initial = await _channel.invokeMethod<String>('takeInitial');
      if (initial != null) _emit(initial);
    } on MissingPluginException {
      // Not on Android, or the activity is not attached yet: the native side
      // then pushes the link with "shared" as soon as it can.
    } on PlatformException {
      // Same as above.
    }
  }

  void _emit(String text) {
    final link = extractLink(text);
    if (link == null) return;
    // The native side may deliver the same share twice at a cold start
    // ("shared" and "takeInitial"): keep only the first.
    final now = DateTime.now();
    final last = _lastAt;
    if (link == _last &&
        last != null &&
        now.difference(last) < const Duration(seconds: 5)) {
      return;
    }
    _last = link;
    _lastAt = now;
    _links.add(link);
  }

  /// The link to import from a shared text. Apps often share "Title + URL":
  /// prefer a YouTube URL, then any URL, then the text itself, so the import
  /// screen can explain what is wrong with it.
  static String? extractLink(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final urls = RegExp(r'https?://[^\s<>"]+')
        .allMatches(trimmed)
        .map((m) => m.group(0)!)
        .toList();
    if (urls.isEmpty) return trimmed;
    return urls.firstWhere(
      (u) => u.contains('youtube.com') || u.contains('youtu.be'),
      orElse: () => urls.first,
    );
  }
}
