// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MiAni';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navLists => 'My Lists';

  @override
  String get navSettings => 'Settings';

  @override
  String get ongoingsTitle => 'Seasonal Ongoings';

  @override
  String get popularTitle => 'Popular';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get loading => 'Loading...';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get networkError => 'Network error. Please check your connection.';

  @override
  String get watch => 'Watch';

  @override
  String continueWatching(int episode) {
    return 'Continue: Ep $episode';
  }

  @override
  String episodesCount(int count) {
    return '$count ep.';
  }

  @override
  String ratingOutOfFive(String score) {
    return '$score / 5';
  }

  @override
  String get ratingBreakdown => 'Ratings by platform';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabFranchise => 'Franchise';

  @override
  String get synopsis => 'Synopsis';

  @override
  String get noDescription => 'No description available yet.';

  @override
  String get genres => 'Genres';

  @override
  String get statusOngoing => 'Ongoing';

  @override
  String get statusReleased => 'Released';

  @override
  String get statusAnons => 'Announced';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get listWatching => 'Watching';

  @override
  String get listPlanToWatch => 'Plan to Watch';

  @override
  String get listCompleted => 'Completed';

  @override
  String get listOnHold => 'On Hold';

  @override
  String get listDropped => 'Dropped';

  @override
  String get listNotWatching => 'Not Watching';

  @override
  String get removeFromList => 'Remove from list';

  @override
  String addedToList(String list) {
    return 'Added to \"$list\"';
  }

  @override
  String get quickAddTitle => 'Quick Add';

  @override
  String get quickAddHint => 'Type an anime title...';

  @override
  String get emptyListTitle => 'Nothing here yet';

  @override
  String get emptyListSubtitle => 'Tap + to quickly add a title';

  @override
  String get searchHint => 'Search by title...';

  @override
  String get searchByFrame => 'By Frame';

  @override
  String get searchByFrameDesc => 'trace.moe • gallery or clipboard';

  @override
  String get searchByOcr => 'Screenshot List';

  @override
  String get searchByOcrDesc => 'OCR • import from Anixart / jut.su';

  @override
  String get frameSearchTitle => 'Frame Search (trace.moe)';

  @override
  String get pickFromGallery => 'Pick from Gallery';

  @override
  String get pasteFromClipboard => 'Paste from Clipboard';

  @override
  String get searchingFrame => 'Searching frame on trace.moe...';

  @override
  String frameMatchSimilarity(String percent) {
    return 'Similarity: $percent%';
  }

  @override
  String frameMatchEpisode(String episode, String time) {
    return 'Episode $episode • $time';
  }

  @override
  String get openCard => 'Open Details';

  @override
  String get noClipboardImage => 'No image found in clipboard';

  @override
  String get ocrScreenTitle => 'Import from Screenshot';

  @override
  String get ocrPickScreenshot => 'Pick List Screenshot';

  @override
  String get ocrPasteText => 'Paste Text List';

  @override
  String get ocrRecognizing => 'Recognizing text (rus+eng)...';

  @override
  String get ocrPreviewHint =>
      'Remove noise lines and fix typos before searching';

  @override
  String get ocrAddLineHint => 'Add a title manually...';

  @override
  String get ocrFindAll => 'Find All';

  @override
  String ocrSearchingProgress(int current, int total) {
    return 'Searching: $current of $total';
  }

  @override
  String ocrApplySelected(int count) {
    return 'Add Selected ($count)';
  }

  @override
  String get ocrNoMatches => 'No matches found';

  @override
  String ocrSelectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get ocrClearNoise => 'Clean Noise';

  @override
  String ocrAddedBatch(int count) {
    return 'Added titles: $count';
  }

  @override
  String get playerDubs => 'Dubs';

  @override
  String get playerEpisodes => 'Episodes';

  @override
  String playerEpisodeLabel(int episode) {
    return 'Episode $episode';
  }

  @override
  String get playerQuality => 'Quality';

  @override
  String get playerAutoNext => 'Auto-next';

  @override
  String get playerSkipOp => 'Skip Opening';

  @override
  String get playerSkipEd => 'Skip Ending';

  @override
  String get playerSkipManual => '+85 sec';

  @override
  String get playerNoKodikToken =>
      'Kodik token is not configured. Add it in Settings or via --dart-define=KODIK_TOKEN=...';

  @override
  String get playerNoStreams => 'No streams found for this title yet.';

  @override
  String get playerOpenExternal => 'Open externally';

  @override
  String get playerWebFallbackHint =>
      'The browser blocked the direct stream (CORS). Use the embedded frame, a Cloudflare Workers proxy, or open externally.';

  @override
  String get playerLoadError => 'Failed to load video stream';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsGuestMode => 'Guest mode (local cache)';

  @override
  String get settingsSignInGoogle => 'Sign in with Google';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsFirebaseNotConfigured =>
      'Firebase is not configured — data is stored locally. See README for setup.';

  @override
  String get settingsSyncNow => 'Sync now';

  @override
  String get settingsSynced => 'Sync completed';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsLanguage => 'Interface language';

  @override
  String get settingsLanguageRu => 'Русский';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsAutoSkipOp => 'Auto-skip opening';

  @override
  String get settingsAutoSkipOpDesc =>
      'Automatically skip openings when AniSkip intervals exist';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get settingsExportJson => 'Export JSON';

  @override
  String get settingsImportJson => 'Import JSON';

  @override
  String get settingsBackupExported => 'Backup exported';

  @override
  String settingsBackupImported(int count) {
    return 'Imported entries: $count';
  }

  @override
  String get settingsBackupInvalid => 'Invalid backup JSON format';

  @override
  String get settingsPasteJson => 'Paste backup JSON';

  @override
  String get settingsSources => 'Video Sources & Proxy';

  @override
  String get settingsKodikToken => 'Kodik API Token';

  @override
  String get settingsKodikTokenHint =>
      'Paste token or pass KODIK_TOKEN at build time';

  @override
  String get settingsKodikTokenActive => 'Active';

  @override
  String get settingsKodikTokenMissing => 'Not set';

  @override
  String get settingsProxyUrl => 'Proxy URL (Cloudflare Workers)';

  @override
  String get settingsProxyUrlHint => 'https://your-worker.workers.dev';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutDesc =>
      'MiAni is a personal ad-free anime app without banners or comments.';

  @override
  String lastWatchedInfo(int episode, String time) {
    return 'Ep $episode • $time';
  }

  @override
  String get franchiseEmpty => 'No related titles found.';

  @override
  String get relatedSequel => 'Sequel';

  @override
  String get relatedPrequel => 'Prequel';

  @override
  String get relatedSideStory => 'Side Story';

  @override
  String get relatedSpinOff => 'Spin-off';

  @override
  String get relatedParent => 'Parent Story';

  @override
  String get relatedSummary => 'Summary';

  @override
  String get relatedOther => 'Related';
}
