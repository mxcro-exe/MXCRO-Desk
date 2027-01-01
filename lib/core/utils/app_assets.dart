/// Typed asset registry for bundled offline fonts, audio ringtones/chimes,
/// and custom Apple-inspired vector/ICO icons.
abstract final class MxcroAssets {
  // Audio chimes & 6 bundled pleasant alarm tones
  static const String glassCompleteChime = 'audio/glass_complete.wav';
  static const String auroraChime = 'audio/aurora_chime.wav';
  static const String zenBell = 'audio/zen_bell.wav';
  static const String pulseAlarm = 'audio/pulse_alarm.wav';
  static const String crystalMarimba = 'audio/crystal_marimba.wav';
  static const String radarAlert = 'audio/radar_alert.wav';
  static const String softHarp = 'audio/soft_harp.wav';

  static const List<(String id, String label, String assetPath)> alarmTones = [
    ('aurora_chime', 'Aurora Chime', auroraChime),
    ('zen_bell', 'Zen Bell', zenBell),
    ('pulse_alarm', 'Pulse Alarm', pulseAlarm),
    ('crystal_marimba', 'Crystal Marimba', crystalMarimba),
    ('radar_alert', 'Radar Alert', radarAlert),
    ('soft_harp', 'Soft Harp', softHarp),
  ];

  // App & Tray icons
  static const String appIconSvg = 'assets/icons/mxcro_app_icon.svg';
  static const String appIconPng = 'assets/icons/mxcro_app_icon.png';
  static const String appIconIco = 'assets/icons/mxcro_app_icon.ico';
  static const String trayIdleIco = 'assets/icons/mxcro_tray_idle.ico';
  static const String trayActiveIco = 'assets/icons/mxcro_tray_active.ico';
}
