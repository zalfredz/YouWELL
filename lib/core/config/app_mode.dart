import 'package:flutter/foundation.dart';

/// The phone UI inside a desktop browser frame, for previews and the demo.
/// Built with --dart-define=MOBILE_PREVIEW=true.
const mobilePreview = kIsWeb && bool.fromEnvironment('MOBILE_PREVIEW');

enum AppSurface { mobile, mobilePreview }

/// Android, iOS and the web all run the phone app; only a web preview build
/// draws it inside a phone frame.
AppSurface resolveAppSurface({required bool isWeb, bool preview = false}) =>
    isWeb && preview ? AppSurface.mobilePreview : AppSurface.mobile;

final appSurface = resolveAppSurface(isWeb: kIsWeb, preview: mobilePreview);

/// A framed preview never reads the real profile stored in the same browser.
String storageKeyForSurface(String base, AppSurface surface) =>
    switch (surface) {
      AppSurface.mobilePreview => '$base.mobile-preview',
      AppSurface.mobile => base,
    };

/// Browsers stop GPS once the screen locks, so on the web walk/run quests
/// are counted from session time instead of GPS distance.
const timedWorkouts = kIsWeb;
