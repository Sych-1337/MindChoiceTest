abstract final class AssetPaths {
  static const images = 'assets/images';
  static const appIcon = 'assets/icon/app_icon.png';

  /// Global app backdrop (9:16 watercolor). Export ~1080×1920 px PNG/JPEG.
  static const appBackground = '$images/app_background.png';
  /// Main welcome illustration. Export 1024×1024 px PNG/WebP (square).
  static const heroineWelcome = '$images/heroine_welcome.png';
  /// Optional wordmark if replacing text logo. SVG preferred, or PNG ~600 px wide @3x.
  static const logoMindChoices = '$images/logo_mindchoices.png';

  /// Life-area illustrations for onboarding step 1. ~600×480 px PNG each.
  static const chapterConfidence = '$images/chapter_confidence.png';
  static const chapterCareer = '$images/chapter_career.png';
  static const chapterRelationships = '$images/chapter_relationships.png';
  static const chapterPersonalGrowth = '$images/chapter_personal_growth.png';

  static String chapterIllustration(String lifeAreaValue) => switch (lifeAreaValue) {
        'confidence' => chapterConfidence,
        'career' => chapterCareer,
        'relationships' => chapterRelationships,
        'personal_growth' => chapterPersonalGrowth,
        _ => chapterConfidence,
      };

  /// Archetype portraits for shape step. ~400×400 px PNG with transparency.
  static const archetypeQueen = '$images/archetype_queen.png';
  static const archetypeExplorer = '$images/archetype_explorer.png';
  static const archetypeDreamer = '$images/archetype_dreamer.png';
  static const archetypeStrategist = '$images/archetype_strategist.png';

  static String archetypeIllustration(String archetypeValue) => switch (archetypeValue) {
        'queen' => archetypeQueen,
        'explorer' => archetypeExplorer,
        'dreamer' => archetypeDreamer,
        'strategist' => archetypeStrategist,
        _ => archetypeQueen,
      };

  static const heroineMiraCity = worldCity;

  static const storyStation = worldCity;
  static const storyCafe = worldParis;
  static const storyRooftop = worldMountain;

  static const worldParis = '$images/world_paris.png';
  static const worldSnowy = '$images/world_snowy.png';
  static const worldCity = '$images/world_city.png';
  static const worldMountain = '$images/world_mountain.png';

  static const gameMissionParis = worldParis;
  static const gameSnowyStory = worldSnowy;
  static const gameMillionDollar = worldCity;
  static const gameTryAgain = worldMountain;
}
