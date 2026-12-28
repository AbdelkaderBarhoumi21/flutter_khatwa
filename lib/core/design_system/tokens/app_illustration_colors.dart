import 'package:flutter/painting.dart';

/// Colors of the drawn people and scenes (`illustration/*` in Figma).
///
/// They are the same in light and dark mode, so they are plain constants
/// and not a theme extension. Use them only inside illustration painters.
abstract final class AppIllustrationColors {
  static const Color sceneWall = Color(0xFF18201C);
  static const Color sceneFloor = Color(0xFF232D28);
  static const Color sceneEquipment = Color(0xFF2D3933);
  static const Color bodyFar = Color(0xFF5F7168);
  static const Color bodyNear = Color(0xFF7C9086);

  static const Color skin1 = Color(0xFFE3B08F);
  static const Color skin2 = Color(0xFFD9A07C);
  static const Color skin3 = Color(0xFFB98A6B);
  static const Color skin4 = Color(0xFFB97C57);
  static const Color skin5 = Color(0xFF8F5A3C);

  static const Color hair1 = Color(0xFF4A2E20);
  static const Color hair2 = Color(0xFF2B211C);
  static const Color hair3 = Color(0xFF1E1A18);
  static const Color hair4 = Color(0xFF15110F);

  static const Color shirtGreen = Color(0xFF0B7A43);
  static const Color shirtBlue = Color(0xFF2F4A63);
  static const Color shirtAmber = Color(0xFF8F5200);
  static const Color shirtViolet = Color(0xFF5B3A6B);

  static const Color backdropGreen = Color(0xFFDDE9E0);
  static const Color backdropSand = Color(0xFFE8E3D8);
  static const Color backdropSky = Color(0xFFDCE4EA);
  static const Color backdropRose = Color(0xFFE6DDDC);

  static const Color faceLine = Color(0xFF1B1614);
  static const Color shade = Color(0x1F000000);
}
