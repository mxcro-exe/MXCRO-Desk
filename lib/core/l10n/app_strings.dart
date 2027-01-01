import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/feature_module.dart';
import '../utils/local_prefs.dart';

enum AppLanguage { en, ta }

class LanguageController extends Notifier<AppLanguage> {
  static const _prefKey = 'app_language';

  @override
  AppLanguage build() {
    final saved = LocalPrefs.instance.read<String>(_prefKey);
    return saved == AppLanguage.ta.name ? AppLanguage.ta : AppLanguage.en;
  }

  void setLanguage(AppLanguage lang) {
    state = lang;
    LocalPrefs.instance.write(_prefKey, lang.name);
  }

  void toggle() {
    setLanguage(state == AppLanguage.en ? AppLanguage.ta : AppLanguage.en);
  }
}

final appLanguageProvider =
    NotifierProvider<LanguageController, AppLanguage>(LanguageController.new);

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(appLanguageProvider);
  return AppStrings(lang);
});

/// Bilingual English + Tamil (தமிழ்) dictionary covering Stage 1 shell,
/// modular zero-load engine, and Apple-style workspace surfaces.
class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;
  bool get isTamil => lang == AppLanguage.ta;

  String get appTitle => 'MXCRO Desk';
  String get subtitle =>
      isTamil ? 'நவீன ஆஃப்லைன் செயல்திறன் தளம்' : 'Offline-First Productivity Suite';

  // Primary navigation
  String get navWorkspace => isTamil ? 'பணியிடம்' : 'Workspace';
  String get navNotes => isTamil ? 'குறிப்புகள்' : 'Notes';
  String get navTasks => isTamil ? 'பணிகள்' : 'Tasks';
  String get navVibeCoder => isTamil ? 'டெவ் கருவிகள்' : 'Vibe-Coder';
  String get navModules => isTamil ? 'தொகுதிகள்' : 'Modules';
  String get configureModules =>
      isTamil ? 'தொகுதி அமைப்பு' : 'Configure Modules';

  // Header & controls
  String get themeDark => isTamil ? 'இருண்ட தீம்' : 'Obsidian';
  String get themeLight => isTamil ? 'வெளிர் தீம்' : 'Alabaster';
  String get themeSystem => isTamil ? 'தானியங்கி' : 'System';
  String get languageLabel => isTamil ? 'தமிழ் / EN' : 'EN / தமிழ்';

  // Workspace overview
  String get workspaceHeadline =>
      isTamil ? 'துல்லியமான பணித்தளம்' : 'Focused Workspace';
  String get workspaceLead => isTamil
      ? 'உடனடி குறிப்புகள், ஸ்மார்ட் நினைவூட்டல்கள் மற்றும் பூஜ்ஜிய சுமை தொகுதி கட்டுப்பாடு.'
      : 'Local SQLite speed, deterministic modules, and tactile glass precision.';

  // Dynamic Island states
  String get islandIdle => isTamil ? 'MXCRO தயார்' : 'MXCRO Ready';
  String get islandPomodoro => isTamil ? 'ஃபோகஸ் டைமர்' : 'Focus Session';
  String get islandAlarm => isTamil ? 'அலாரம் தயார்' : 'Next Alarm';
  String get islandLan => isTamil ? 'Wi-Fi ஒத்திசைவு' : 'LAN Sync Live';
  String get islandSync => isTamil ? 'மேக ஒத்திசைவு' : 'Delta Sync';

  // Modular Feature-Toggle Engine
  String get modulesHeading =>
      isTamil ? 'தொகுதி கட்டுப்பாடு (Zero-Load)' : 'Feature Modules';
  String get modulesSubtitle => isTamil
      ? 'அணைக்கப்பட்ட தொகுதிகள் 0 MB RAM மற்றும் 0% CPU பயன்படுத்தும்.'
      : 'Turn off any module to unload hotkeys, listeners, and buffers to 0 MB RAM.';

  String get presetLite => isTamil ? 'லைட் முறை' : 'Lite Mode';
  String get presetFocus => isTamil ? 'கவனம் முறை' : 'Focus / Work';
  String get presetPro => isTamil ? 'வைப்-கோடர் புரோ' : 'Vibe-Coder Pro';

  String get activeModulesLabel =>
      isTamil ? 'இயங்கும் தொகுதிகள்' : 'Active Modules';
  String get estimatedRamLabel => isTamil ? 'மதிப்பீட்டு RAM' : 'Module Budget';
  String get desktopOnlyBadge => isTamil ? 'விண்டோஸ்' : 'Windows';
  String get lazyBadge => isTamil ? 'தேவைக்கேற்ப' : 'Lazy';

  String moduleTitle(FeatureModuleId id) {
    switch (id) {
      case FeatureModuleId.desktopWidgets:
        return isTamil ? 'டெஸ்க்டாப் கண்ணாடி விட்ஜெட்கள்' : 'Pinned Desktop Widgets';
      case FeatureModuleId.screenCapture:
        return isTamil ? 'திரை பிடிப்பு & குறிப்பான்' : 'Screen Snipper & Annotator';
      case FeatureModuleId.clipboardHistory:
        return isTamil ? 'கிளிப்போர்டு வரலாறு' : 'Clipboard History & Eyedropper';
      case FeatureModuleId.ocrAndQr:
        return isTamil ? 'ஆஃப்லைன் OCR & QR' : 'Offline OCR & QR Decoder';
      case FeatureModuleId.lanSync:
        return isTamil ? 'உள்ளூர் Wi-Fi ஒத்திசைவு' : 'Local LAN Wi-Fi Sync';
      case FeatureModuleId.cloudSync:
        return isTamil ? 'Supabase கிளவுட் ஒத்திசைவு' : 'Supabase Cloud Delta Sync';
      case FeatureModuleId.vibeCoderTools:
        return isTamil ? 'AI ப்ராம்ப்ட் & டெவ் கருவிகள்' : 'Vibe-Coder Prompt & Dev Tools';
      case FeatureModuleId.pomodoroFocus:
        return isTamil ? 'போமோடோரோ ஃபோகஸ் டைமர்' : 'Pomodoro Dynamic Timer';
      case FeatureModuleId.voiceMemos:
        return isTamil ? 'குரல் குறிப்புகள்' : 'Voice Memos';
      case FeatureModuleId.knowledgeGraph:
        return isTamil ? 'அறிவு வரைபடம் & அட்டைகள்' : 'Knowledge Graph & Flashcards';
    }
  }

  String moduleDescription(FeatureModuleId id) {
    switch (id) {
      case FeatureModuleId.desktopWidgets:
        return isTamil
            ? 'பூட்டக்கூடிய 🔓/🔒 மிதக்கும் குறிப்பு விட்ஜெட்கள்.'
            : 'Lockable translucent glass cards anchored on Windows desktop.';
      case FeatureModuleId.screenCapture:
        return isTamil
            ? 'PrtSc மூலம் திரை வெட்டி உடனடி கிளிப்போர்டு நகல்.'
            : 'Instant region snip with auto-clipboard copy and pin-on-screen.';
      case FeatureModuleId.clipboardHistory:
        return isTamil
            ? 'Ctrl+Alt+V வரலாறு மற்றும் Ctrl+Alt+C வண்ணம் எடுப்பான்.'
            : 'Multi-item clipboard ring and screen pixel color sampler.';
      case FeatureModuleId.ocrAndQr:
        return isTamil
            ? 'தமிழ்/ஆங்கில எழுத்து பிரிப்பு — பயன்பாட்டில் மட்டுமே ஏறும்.'
            : 'Loads on trigger only for English + Tamil text and QR extraction.';
      case FeatureModuleId.lanSync:
        return isTamil
            ? 'இணையமில்லா PC ↔ போன் உடனடி பரிமாற்றம்.'
            : 'Zero-internet mDNS + encrypted WebSocket sync between PC & Android.';
      case FeatureModuleId.cloudSync:
        return isTamil
            ? 'இலவச Supabase Realtime இருவழி ஒத்திசைவு.'
            : 'Outbox-queued Supabase Free Tier delta sync with tombstones.';
      case FeatureModuleId.vibeCoderTools:
        return isTamil
            ? 'AI ப்ராம்ப்ட் பெட்டகம், JSON/JWT, .env மற்றும் உரை விரிவாக்கி.'
            : 'Prompt Vault {{vars}}, JSON/JWT/Regex, .env vault, and text expander.';
      case FeatureModuleId.pomodoroFocus:
        return isTamil
            ? 'Dynamic Island டைமர் மற்றும் திரை மங்கலாக்கி.'
            : 'Live Activity focus countdown with distraction dimmer.';
      case FeatureModuleId.voiceMemos:
        return isTamil
            ? 'பதிவு செய்யும் போது மட்டுமே நினைவகம் எடுக்கும்.'
            : 'On-demand audio capture attached cleanly to local notes.';
      case FeatureModuleId.knowledgeGraph:
        return isTamil
            ? '[[Wiki-Links]] இணைப்புகள், Flashcards மற்றும் பதிப்பு வரலாறு.'
            : 'Bi-directional note graph, study flashcards, and Time Machine diffs.';
    }
  }

  // Stage 1 interactive showcase items
  String get sampleTasksHeading =>
      isTamil ? 'உடனடி சரிபார்ப்புப் பட்டியல்' : 'Interactive Focus Queue';
  String get stage1ChecklistNote => isTamil
      ? 'அடுத்த கட்டத்தில் SQLite FTS5 மற்றும் அலாரம் சேர்க்கப்படும்.'
      : 'Tap any item to preview the spring checkmark, strikethrough, and chime.';

  // ── Stage 2 strings ──────────────────────────────────────────────────────

  // Notes
  String get notes => isTamil ? 'குறிப்புகள்' : 'Notes';
  String get noteTitleHint => isTamil ? 'தலைப்பு…' : 'Title…';
  String get searchNotes => isTamil ? 'குறிப்புகளை தேடு…' : 'Search notes…';
  String get newNote => isTamil ? 'புதிய குறிப்பு' : 'New note';
  String get noNotes => isTamil ? 'இன்னும் குறிப்புகள் இல்லை' : 'No notes yet';
  String get savedStatus => isTamil ? 'சேமிக்கப்பட்டது' : 'Saved';
  String get savingStatus => isTamil ? 'சேமிக்கிறது…' : 'Saving…';
  String get unsavedStatus => isTamil ? 'சேமிக்கவில்லை' : 'Unsaved';
  String get pinNote => isTamil ? 'குறிப்பை பின் செய்' : 'Pin Note';
  String get unpinNote => isTamil ? 'பின் நீக்கு' : 'Unpin Note';
  String get archiveNote => isTamil ? 'காப்பகத்தில் வை' : 'Archive Note';
  String get trashNote => isTamil ? 'குப்பையில் போடு' : 'Move to Trash';

  // Tasks
  String get tasks => isTamil ? 'பணிகள்' : 'Tasks';
  String get quickAddHint => isTamil
      ? 'விரைவாக சேர்…'
      : 'Quick add… "Call dentist tomorrow 10am !high #health"';
  String get noTasks => isTamil ? 'நிலுவையில் பணிகள் இல்லை' : 'No pending tasks';
  String get completedLabel => isTamil ? 'முடிந்தது' : 'Completed';
  String get priorityNone => isTamil ? 'இல்லை' : 'None';
  String get priorityLow => isTamil ? 'குறைந்த முன்னுரிமை' : 'Low';
  String get priorityMedium => isTamil ? 'நடுத்தர முன்னுரிமை' : 'Medium';
  String get priorityHigh => isTamil ? 'அதிக முன்னுரிமை' : 'High';
  String get priorityCritical => isTamil ? 'மிக முக்கியம்' : 'Critical';

  // Alarms
  String get alarmFiredTitle => isTamil ? 'நினைவூட்டல்!' : 'Reminder!';
  String get alarmsTitle => isTamil ? 'அலாரங்கள் & நினைவூட்டல்' : 'Smart Alarms';
  String get alarmsSubtitle => isTamil
      ? 'துல்லியமான உள்ளூர் அலாரம் மற்றும் Anti-Snooze சவால்கள்.'
      : 'Exact local OS alarms, 6 bundled chimes & anti-snooze challenges.';
  String get scheduleAlarmBtn => isTamil ? 'அலாரம் அமை' : 'Set Alarm';
  String get testAlarmBtn => isTamil ? 'சோதனை செய்' : 'Test Fire';
  String get oemWizardTitle =>
      isTamil ? 'Android OEM நம்பகத்தன்மை வழிகாட்டி' : 'OEM Reliability Wizard';
  String get alertModeGentle => isTamil ? 'மென்மையான ஒலி' : 'Gentle Ping';
  String get alertModePersistent =>
      isTamil ? 'தொடர் அலாரம்' : 'Persistent Alarm';
  String get customToneBtn => isTamil ? 'தனிப்பயன் ஒலி' : 'Custom Audio';
  String get challengeNone => isTamil ? 'இல்லை' : 'None';
  String get challengeMath => isTamil ? 'கணித புதிர்' : 'Math Puzzle';
  String get challengePhrase => isTamil ? 'வாக்கியம் தட்டச்சு' : 'Type Phrase';
  String get challengeShake => isTamil ? 'குலுக்கு / தட்டு' : 'Shake / Tap';
  String get markDone => isTamil ? 'முடிந்தது' : 'Mark Done';
  String get snooze5m => isTamil ? '5 நிமிடம்' : 'Snooze 5m';
  String get snooze15m => isTamil ? '15 நிமிடம்' : 'Snooze 15m';
  String get snooze1h => isTamil ? '1 மணி' : 'Snooze 1h';

  // Stage 3 Knowledge Notes
  String get knowledgeGraphTitle =>
      isTamil ? 'அறிவு வரைபடம்' : 'Knowledge Graph';
  String get flashcardsTitle => isTamil ? 'பயிற்சி அட்டைகள்' : 'Flashcards';
  String get timeMachineTitle =>
      isTamil ? 'பதிப்பு வரலாறு' : 'Time Machine';
  String get restoreSnapshot => isTamil ? 'மீட்டெடு' : 'Restore';
  String get selfDestructTitle =>
      isTamil ? 'தானியங்கி அழிப்பு' : 'Self-Destruct';
  String get backlinksTitle => isTamil ? 'பின் இணைப்புகள்' : 'Backlinks';
}
