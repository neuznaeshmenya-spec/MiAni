// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'MiAni';

  @override
  String get navHome => 'Главная';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navLists => 'Мои списки';

  @override
  String get navSettings => 'Настройки';

  @override
  String get ongoingsTitle => 'Онгоинги сезона';

  @override
  String get popularTitle => 'Популярное';

  @override
  String get retry => 'Повторить';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get add => 'Добавить';

  @override
  String get delete => 'Удалить';

  @override
  String get close => 'Закрыть';

  @override
  String get done => 'Готово';

  @override
  String get loading => 'Загрузка...';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get networkError => 'Ошибка сети. Проверьте подключение.';

  @override
  String get watch => 'Смотреть';

  @override
  String continueWatching(int episode) {
    return 'Продолжить: серия $episode';
  }

  @override
  String episodesCount(int count) {
    return '$count эп.';
  }

  @override
  String ratingOutOfFive(String score) {
    return '$score / 5';
  }

  @override
  String get ratingBreakdown => 'Оценки по площадкам';

  @override
  String get tabOverview => 'Обзор';

  @override
  String get tabFranchise => 'Франшиза';

  @override
  String get synopsis => 'Описание';

  @override
  String get noDescription => 'Описание пока отсутствует.';

  @override
  String get genres => 'Жанры';

  @override
  String get statusOngoing => 'Онгоинг';

  @override
  String get statusReleased => 'Вышло';

  @override
  String get statusAnons => 'Анонс';

  @override
  String get statusUnknown => 'Неизвестно';

  @override
  String get listWatching => 'Смотрю';

  @override
  String get listPlanToWatch => 'В планах';

  @override
  String get listCompleted => 'Просмотрено';

  @override
  String get listOnHold => 'Отложено';

  @override
  String get listDropped => 'Брошено';

  @override
  String get listNotWatching => 'Не смотрю';

  @override
  String get removeFromList => 'Убрать из списка';

  @override
  String addedToList(String list) {
    return 'Добавлено в «$list»';
  }

  @override
  String get quickAddTitle => 'Быстрое добавление';

  @override
  String get quickAddHint => 'Введите название аниме...';

  @override
  String get emptyListTitle => 'Здесь пока пусто';

  @override
  String get emptyListSubtitle => 'Нажмите +, чтобы быстро добавить тайтл';

  @override
  String get searchHint => 'Поиск по названию...';

  @override
  String get searchByFrame => 'По кадру';

  @override
  String get searchByFrameDesc => 'trace.moe • кадр или буфер обмена';

  @override
  String get searchByOcr => 'Список со скрина';

  @override
  String get searchByOcrDesc => 'OCR • импорт из Anixart / jut.su';

  @override
  String get frameSearchTitle => 'Поиск по кадру (trace.moe)';

  @override
  String get pickFromGallery => 'Выбрать из галереи';

  @override
  String get pasteFromClipboard => 'Вставить из буфера';

  @override
  String get searchingFrame => 'Ищем кадр в trace.moe...';

  @override
  String frameMatchSimilarity(String percent) {
    return 'Совпадение: $percent%';
  }

  @override
  String frameMatchEpisode(String episode, String time) {
    return 'Серия $episode • $time';
  }

  @override
  String get openCard => 'Открыть карточку';

  @override
  String get noClipboardImage => 'В буфере обмена нет изображения';

  @override
  String get ocrScreenTitle => 'Импорт со скриншота';

  @override
  String get ocrPickScreenshot => 'Выбрать скриншот списка';

  @override
  String get ocrPasteText => 'Вставить текст списком';

  @override
  String get ocrRecognizing => 'Распознаём текст (rus+eng)...';

  @override
  String get ocrPreviewHint =>
      'Удалите лишние строки и исправьте опечатки перед поиском';

  @override
  String get ocrAddLineHint => 'Добавить название вручную...';

  @override
  String get ocrFindAll => 'Найти все';

  @override
  String ocrSearchingProgress(int current, int total) {
    return 'Поиск: $current из $total';
  }

  @override
  String ocrApplySelected(int count) {
    return 'Добавить выбранные ($count)';
  }

  @override
  String get ocrNoMatches => 'Совпадения не найдены';

  @override
  String ocrSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get ocrClearNoise => 'Очистить мусор';

  @override
  String ocrAddedBatch(int count) {
    return 'Добавлено тайтлов: $count';
  }

  @override
  String get playerDubs => 'Озвучки';

  @override
  String get playerEpisodes => 'Серии';

  @override
  String playerEpisodeLabel(int episode) {
    return 'Серия $episode';
  }

  @override
  String get playerQuality => 'Качество';

  @override
  String get playerAutoNext => 'Автопереключение';

  @override
  String get playerSkipOp => 'Пропустить опенинг';

  @override
  String get playerSkipEd => 'Пропустить эндинг';

  @override
  String get playerSkipManual => '+85 сек';

  @override
  String get playerNoKodikToken =>
      'Токен Kodik не задан. Добавьте его в настройках или через --dart-define=KODIK_TOKEN=...';

  @override
  String get playerNoStreams => 'Озвучки для этого тайтла пока не найдены.';

  @override
  String get playerOpenExternal => 'Открыть во внешнем окне';

  @override
  String get playerWebFallbackHint =>
      'Браузер ограничил прямой поток (CORS). Используйте встроенный фрейм, прокси Cloudflare Workers или откройте плеер отдельно.';

  @override
  String get playerLoadError => 'Не удалось загрузить поток';

  @override
  String get settingsAccount => 'Аккаунт';

  @override
  String get settingsGuestMode => 'Гостевой режим (локальный кэш)';

  @override
  String get settingsSignInGoogle => 'Войти через Google';

  @override
  String get settingsSignOut => 'Выйти';

  @override
  String get settingsFirebaseNotConfigured =>
      'Firebase не подключён — данные сохраняются локально. Инструкция в README.';

  @override
  String get settingsSyncNow => 'Синхронизировать';

  @override
  String get settingsSynced => 'Синхронизация завершена';

  @override
  String get settingsGeneral => 'Основные';

  @override
  String get settingsLanguage => 'Язык интерфейса';

  @override
  String get settingsLanguageRu => 'Русский';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsAutoSkipOp => 'Автопропуск опенинга';

  @override
  String get settingsAutoSkipOpDesc =>
      'Автоматически пропускать опенинг при наличии данных AniSkip';

  @override
  String get settingsBackup => 'Резервная копия';

  @override
  String get settingsExportJson => 'Экспортировать JSON';

  @override
  String get settingsImportJson => 'Импортировать JSON';

  @override
  String get settingsBackupExported => 'Резервная копия готова';

  @override
  String settingsBackupImported(int count) {
    return 'Импортировано записей: $count';
  }

  @override
  String get settingsBackupInvalid => 'Неверный формат файла резервной копии';

  @override
  String get settingsPasteJson => 'Вставьте JSON резервной копии';

  @override
  String get settingsSources => 'Источники видео и прокси';

  @override
  String get settingsKodikToken => 'Токен Kodik API';

  @override
  String get settingsKodikTokenHint =>
      'Вставьте токен или задайте KODIK_TOKEN при сборке';

  @override
  String get settingsKodikTokenActive => 'Активен';

  @override
  String get settingsKodikTokenMissing => 'Не задан';

  @override
  String get settingsProxyUrl => 'URL прокси (Cloudflare Workers)';

  @override
  String get settingsProxyUrlHint => 'https://your-worker.workers.dev';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get settingsAboutDesc =>
      'MiAni — личный клиент для просмотра аниме без рекламы, баннеров и комментариев.';

  @override
  String lastWatchedInfo(int episode, String time) {
    return 'Серия $episode • $time';
  }

  @override
  String get franchiseEmpty => 'Связанные тайтлы не найдены.';

  @override
  String get relatedSequel => 'Продолжение';

  @override
  String get relatedPrequel => 'Предыстория';

  @override
  String get relatedSideStory => 'Ответвление';

  @override
  String get relatedSpinOff => 'Спин-офф';

  @override
  String get relatedParent => 'Основа';

  @override
  String get relatedSummary => 'Рекап';

  @override
  String get relatedOther => 'Связано';
}
