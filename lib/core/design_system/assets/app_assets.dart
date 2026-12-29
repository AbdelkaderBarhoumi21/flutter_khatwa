/// Every image the app ships, named by meaning.
///
/// A widget writes `AppAssets.brandMark`, never the path. If a file moves
/// or is renamed, change one line here.
///
/// The folders must also be listed in `pubspec.yaml`. Fonts are not here:
/// they are loaded by family name, not by path.
abstract final class AppAssets {
  static const String _brand = 'assets/brand';
  static const String _illustrations = 'assets/illustrations';
  static const String _maps = 'assets/placeholders/maps';
  static const String _people = 'assets/placeholders/people';
  static const String _qr = 'assets/placeholders/qr';

  // Brand
  static const String brandMark = '$_brand/khatwa_mark.svg';

  // Illustrations
  static const String onboardingCamera =
      '$_illustrations/onboarding/onboarding_1_camera.svg';
  static const String onboardingCoach =
      '$_illustrations/onboarding/onboarding_2_coach.svg';
  static const String onboardingRuns =
      '$_illustrations/onboarding/onboarding_3_runs.svg';
  static const String openedFromLink =
      '$_illustrations/sharing/opened_from_link.svg';
  static const String khatwaPlus =
      '$_illustrations/subscription/khatwa_plus.svg';
  static const String exerciseDetail =
      '$_illustrations/training/exercise_detail.svg';

  // Placeholders: maps
  static const String mapArrivalAlerts = '$_maps/arrival_alerts.svg';
  static const String mapChooseArea = '$_maps/choose_map_area.svg';
  static const String mapDayPassCheckout = '$_maps/day_pass_checkout.svg';
  static const String mapGymDetail = '$_maps/gym_detail.svg';
  static const String mapOffline = '$_maps/offline_maps.svg';
  static const String mapRunSummary = '$_maps/run_summary.svg';

  // Placeholders: people
  static const String callConnecting = '$_people/call_connecting.svg';
  static const String checkCamera = '$_people/check_camera.svg';
  static const String coachProfile = '$_people/coach_profile.svg';
  static const String incomingCall = '$_people/incoming_call.svg';
  static const String liveClassCoach = '$_people/live_class_coach.svg';
  static const String liveClassMember1 = '$_people/live_class_member_1.svg';
  static const String liveClassMember2 = '$_people/live_class_member_2.svg';
  static const String liveClassMember3 = '$_people/live_class_member_3.svg';
  static const String sessionEnded = '$_people/session_ended.svg';
  static const String videoSessionSelf = '$_people/video_session_self.svg';

  // Placeholders: QR codes
  static const String qrDayPass = '$_qr/day_pass_ready.svg';
  static const String qrGymDoorPoster = '$_qr/gym_door_poster.svg';
  static const String qrInviteFriend = '$_qr/invite_a_friend.svg';
  static const String qrScanGym = '$_qr/scan_gym_qr.svg';
}
