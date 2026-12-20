import 'package:flutter/widgets.dart';

/// Internal color tokens used across the package so `lib/` relies exclusively
/// on `package:flutter/widgets.dart` with zero Material library imports.
abstract final class CardColors {
  /// Fully transparent color (`0x00000000`).
  static const Color transparent = Color(0x00000000);

  /// Pure opaque black (`0xFF000000`).
  static const Color black = Color(0xFF000000);

  /// Black with 87% opacity (`0xDD000000`).
  static const Color black87 = Color(0xDD000000);

  /// Pure opaque white (`0xFFFFFFFF`).
  static const Color white = Color(0xFFFFFFFF);

  /// White with 54% opacity (`0x8AFFFFFF`).
  static const Color white54 = Color(0x8AFFFFFF);

  /// Cyan accent (`0xFF18FFFF`).
  static const Color cyanAccent = Color(0xFF18FFFF);

  /// Amber accent (`0xFFFFD740`).
  static const Color amberAccent = Color(0xFFFFD740);

  /// Pink accent (`0xFFFF4081`).
  static const Color pinkAccent = Color(0xFFFF4081);
}

/// Internal Material Icons code points kept as pure `IconData` constants so
/// widgets render identically without importing `package:flutter/material.dart`.
abstract final class CardIcons {
  /// Rounded outlined lock icon (`Icons.lock_outline_rounded`).
  static const IconData lockOutlineRounded =
      IconData(0xf888, fontFamily: 'MaterialIcons');

  /// Standard credit card icon (`Icons.credit_card`).
  static const IconData creditCard =
      IconData(0xe19f, fontFamily: 'MaterialIcons');

  /// Rounded credit card icon (`Icons.credit_card_rounded`).
  static const IconData creditCardRounded =
      IconData(0xf67c, fontFamily: 'MaterialIcons');

  /// Rounded outlined person icon (`Icons.person_outline_rounded`).
  static const IconData personOutlineRounded =
      IconData(0xf006c, fontFamily: 'MaterialIcons');

  /// Outlined calendar icon (`Icons.calendar_today_outlined`).
  static const IconData calendarTodayOutlined =
      IconData(0xef11, fontFamily: 'MaterialIcons');

  /// Rounded upward arrow icon (`Icons.arrow_upward_rounded`).
  static const IconData arrowUpwardRounded =
      IconData(0xf57e, fontFamily: 'MaterialIcons');

  /// Outlined visibility-off icon (`Icons.visibility_off_outlined`).
  static const IconData visibilityOffOutlined =
      IconData(0xf4a0, fontFamily: 'MaterialIcons');

  /// Outlined visibility icon (`Icons.visibility_outlined`).
  static const IconData visibilityOutlined =
      IconData(0xf4a1, fontFamily: 'MaterialIcons');
}
