import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'MiAni'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get navSearch;

  /// No description provided for @navLists.
  ///
  /// In ru, this message translates to:
  /// **'Мои списки'**
  String get navLists;

  /// No description provided for @navSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get navSettings;

  /// No description provided for @ongoingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Онгоинги сезона'**
  String get ongoingsTitle;

  /// No description provided for @popularTitle.
  ///
  /// In ru, this message translates to:
  /// **'Популярное'**
  String get popularTitle;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @done.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка...'**
  String get loading;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get nothingFound;

  /// No description provided for @networkError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сети. Проверьте подключение.'**
  String get networkError;

  /// No description provided for @watch.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть'**
  String get watch;

  /// No description provided for @continueWatching.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить: серия {episode}'**
  String continueWatching(int episode);

  /// No description provided for @episodesCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} эп.'**
  String episodesCount(int count);

  /// No description provided for @ratingOutOfFive.
  ///
  /// In ru, this message translates to:
  /// **'{score} / 5'**
  String ratingOutOfFive(String score);

  /// No description provided for @ratingBreakdown.
  ///
  /// In ru, this message translates to:
  /// **'Оценки по площадкам'**
  String get ratingBreakdown;

  /// No description provided for @tabOverview.
  ///
  /// In ru, this message translates to:
  /// **'Обзор'**
  String get tabOverview;

  /// No description provided for @tabFranchise.
  ///
  /// In ru, this message translates to:
  /// **'Франшиза'**
  String get tabFranchise;

  /// No description provided for @synopsis.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get synopsis;

  /// No description provided for @noDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание пока отсутствует.'**
  String get noDescription;

  /// No description provided for @genres.
  ///
  /// In ru, this message translates to:
  /// **'Жанры'**
  String get genres;

  /// No description provided for @statusOngoing.
  ///
  /// In ru, this message translates to:
  /// **'Онгоинг'**
  String get statusOngoing;

  /// No description provided for @statusReleased.
  ///
  /// In ru, this message translates to:
  /// **'Вышло'**
  String get statusReleased;

  /// No description provided for @statusAnons.
  ///
  /// In ru, this message translates to:
  /// **'Анонс'**
  String get statusAnons;

  /// No description provided for @statusUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестно'**
  String get statusUnknown;

  /// No description provided for @listWatching.
  ///
  /// In ru, this message translates to:
  /// **'Смотрю'**
  String get listWatching;

  /// No description provided for @listPlanToWatch.
  ///
  /// In ru, this message translates to:
  /// **'В планах'**
  String get listPlanToWatch;

  /// No description provided for @listCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Просмотрено'**
  String get listCompleted;

  /// No description provided for @listOnHold.
  ///
  /// In ru, this message translates to:
  /// **'Отложено'**
  String get listOnHold;

  /// No description provided for @listDropped.
  ///
  /// In ru, this message translates to:
  /// **'Брошено'**
  String get listDropped;

  /// No description provided for @listNotWatching.
  ///
  /// In ru, this message translates to:
  /// **'Не смотрю'**
  String get listNotWatching;

  /// No description provided for @removeFromList.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из списка'**
  String get removeFromList;

  /// No description provided for @addedToList.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено в «{list}»'**
  String addedToList(String list);

  /// No description provided for @quickAddTitle.
  ///
  /// In ru, this message translates to:
  /// **'Быстрое добавление'**
  String get quickAddTitle;

  /// No description provided for @quickAddHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите название аниме...'**
  String get quickAddHint;

  /// No description provided for @emptyListTitle.
  ///
  /// In ru, this message translates to:
  /// **'Здесь пока пусто'**
  String get emptyListTitle;

  /// No description provided for @emptyListSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите +, чтобы быстро добавить тайтл'**
  String get emptyListSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по названию...'**
  String get searchHint;

  /// No description provided for @searchByFrame.
  ///
  /// In ru, this message translates to:
  /// **'По кадру'**
  String get searchByFrame;

  /// No description provided for @searchByFrameDesc.
  ///
  /// In ru, this message translates to:
  /// **'trace.moe • кадр или буфер обмена'**
  String get searchByFrameDesc;

  /// No description provided for @searchByOcr.
  ///
  /// In ru, this message translates to:
  /// **'Список со скрина'**
  String get searchByOcr;

  /// No description provided for @searchByOcrDesc.
  ///
  /// In ru, this message translates to:
  /// **'OCR • импорт из Anixart / jut.su'**
  String get searchByOcrDesc;

  /// No description provided for @frameSearchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по кадру (trace.moe)'**
  String get frameSearchTitle;

  /// No description provided for @pickFromGallery.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из галереи'**
  String get pickFromGallery;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In ru, this message translates to:
  /// **'Вставить из буфера'**
  String get pasteFromClipboard;

  /// No description provided for @searchingFrame.
  ///
  /// In ru, this message translates to:
  /// **'Ищем кадр в trace.moe...'**
  String get searchingFrame;

  /// No description provided for @frameMatchSimilarity.
  ///
  /// In ru, this message translates to:
  /// **'Совпадение: {percent}%'**
  String frameMatchSimilarity(String percent);

  /// No description provided for @frameMatchEpisode.
  ///
  /// In ru, this message translates to:
  /// **'Серия {episode} • {time}'**
  String frameMatchEpisode(String episode, String time);

  /// No description provided for @openCard.
  ///
  /// In ru, this message translates to:
  /// **'Открыть карточку'**
  String get openCard;

  /// No description provided for @noClipboardImage.
  ///
  /// In ru, this message translates to:
  /// **'В буфере обмена нет изображения'**
  String get noClipboardImage;

  /// No description provided for @ocrScreenTitle.
  ///
  /// In ru, this message translates to:
  /// **'Импорт со скриншота'**
  String get ocrScreenTitle;

  /// No description provided for @ocrPickScreenshot.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать скриншот списка'**
  String get ocrPickScreenshot;

  /// No description provided for @ocrPasteText.
  ///
  /// In ru, this message translates to:
  /// **'Вставить текст списком'**
  String get ocrPasteText;

  /// No description provided for @ocrRecognizing.
  ///
  /// In ru, this message translates to:
  /// **'Распознаём текст (rus+eng)...'**
  String get ocrRecognizing;

  /// No description provided for @ocrPreviewHint.
  ///
  /// In ru, this message translates to:
  /// **'Удалите лишние строки и исправьте опечатки перед поиском'**
  String get ocrPreviewHint;

  /// No description provided for @ocrAddLineHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавить название вручную...'**
  String get ocrAddLineHint;

  /// No description provided for @ocrFindAll.
  ///
  /// In ru, this message translates to:
  /// **'Найти все'**
  String get ocrFindAll;

  /// No description provided for @ocrSearchingProgress.
  ///
  /// In ru, this message translates to:
  /// **'Поиск: {current} из {total}'**
  String ocrSearchingProgress(int current, int total);

  /// No description provided for @ocrApplySelected.
  ///
  /// In ru, this message translates to:
  /// **'Добавить выбранные ({count})'**
  String ocrApplySelected(int count);

  /// No description provided for @ocrNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Совпадения не найдены'**
  String get ocrNoMatches;

  /// No description provided for @ocrSelectedCount.
  ///
  /// In ru, this message translates to:
  /// **'Выбрано: {count}'**
  String ocrSelectedCount(int count);

  /// No description provided for @ocrClearNoise.
  ///
  /// In ru, this message translates to:
  /// **'Очистить мусор'**
  String get ocrClearNoise;

  /// No description provided for @ocrAddedBatch.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено тайтлов: {count}'**
  String ocrAddedBatch(int count);

  /// No description provided for @playerDubs.
  ///
  /// In ru, this message translates to:
  /// **'Озвучки'**
  String get playerDubs;

  /// No description provided for @playerEpisodes.
  ///
  /// In ru, this message translates to:
  /// **'Серии'**
  String get playerEpisodes;

  /// No description provided for @playerEpisodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Серия {episode}'**
  String playerEpisodeLabel(int episode);

  /// No description provided for @playerQuality.
  ///
  /// In ru, this message translates to:
  /// **'Качество'**
  String get playerQuality;

  /// No description provided for @playerAutoNext.
  ///
  /// In ru, this message translates to:
  /// **'Автопереключение'**
  String get playerAutoNext;

  /// No description provided for @playerSkipOp.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить опенинг'**
  String get playerSkipOp;

  /// No description provided for @playerSkipEd.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить эндинг'**
  String get playerSkipEd;

  /// No description provided for @playerSkipManual.
  ///
  /// In ru, this message translates to:
  /// **'+85 сек'**
  String get playerSkipManual;

  /// No description provided for @playerNoKodikToken.
  ///
  /// In ru, this message translates to:
  /// **'Токен Kodik не задан. Добавьте его в настройках или через --dart-define=KODIK_TOKEN=...'**
  String get playerNoKodikToken;

  /// No description provided for @playerNoStreams.
  ///
  /// In ru, this message translates to:
  /// **'Озвучки для этого тайтла пока не найдены.'**
  String get playerNoStreams;

  /// No description provided for @playerOpenExternal.
  ///
  /// In ru, this message translates to:
  /// **'Открыть во внешнем окне'**
  String get playerOpenExternal;

  /// No description provided for @playerWebFallbackHint.
  ///
  /// In ru, this message translates to:
  /// **'Браузер ограничил прямой поток (CORS). Используйте встроенный фрейм, прокси Cloudflare Workers или откройте плеер отдельно.'**
  String get playerWebFallbackHint;

  /// No description provided for @playerLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить поток'**
  String get playerLoadError;

  /// No description provided for @settingsAccount.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get settingsAccount;

  /// No description provided for @settingsGuestMode.
  ///
  /// In ru, this message translates to:
  /// **'Гостевой режим (локальный кэш)'**
  String get settingsGuestMode;

  /// No description provided for @settingsSignInGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Войти через Google'**
  String get settingsSignInGoogle;

  /// No description provided for @settingsSignOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get settingsSignOut;

  /// No description provided for @settingsFirebaseNotConfigured.
  ///
  /// In ru, this message translates to:
  /// **'Firebase не подключён — данные сохраняются локально. Инструкция в README.'**
  String get settingsFirebaseNotConfigured;

  /// No description provided for @settingsSyncNow.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизировать'**
  String get settingsSyncNow;

  /// No description provided for @settingsSynced.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация завершена'**
  String get settingsSynced;

  /// No description provided for @settingsGeneral.
  ///
  /// In ru, this message translates to:
  /// **'Основные'**
  String get settingsGeneral;

  /// No description provided for @settingsLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык интерфейса'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageRu.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get settingsLanguageRu;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsAutoSkipOp.
  ///
  /// In ru, this message translates to:
  /// **'Автопропуск опенинга'**
  String get settingsAutoSkipOp;

  /// No description provided for @settingsAutoSkipOpDesc.
  ///
  /// In ru, this message translates to:
  /// **'Автоматически пропускать опенинг при наличии данных AniSkip'**
  String get settingsAutoSkipOpDesc;

  /// No description provided for @settingsBackup.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия'**
  String get settingsBackup;

  /// No description provided for @settingsExportJson.
  ///
  /// In ru, this message translates to:
  /// **'Экспортировать JSON'**
  String get settingsExportJson;

  /// No description provided for @settingsImportJson.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать JSON'**
  String get settingsImportJson;

  /// No description provided for @settingsBackupExported.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия готова'**
  String get settingsBackupExported;

  /// No description provided for @settingsBackupImported.
  ///
  /// In ru, this message translates to:
  /// **'Импортировано записей: {count}'**
  String settingsBackupImported(int count);

  /// No description provided for @settingsBackupInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Неверный формат файла резервной копии'**
  String get settingsBackupInvalid;

  /// No description provided for @settingsPasteJson.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте JSON резервной копии'**
  String get settingsPasteJson;

  /// No description provided for @settingsSources.
  ///
  /// In ru, this message translates to:
  /// **'Источники видео и прокси'**
  String get settingsSources;

  /// No description provided for @settingsKodikToken.
  ///
  /// In ru, this message translates to:
  /// **'Токен Kodik API'**
  String get settingsKodikToken;

  /// No description provided for @settingsKodikTokenHint.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте токен или задайте KODIK_TOKEN при сборке'**
  String get settingsKodikTokenHint;

  /// No description provided for @settingsKodikTokenActive.
  ///
  /// In ru, this message translates to:
  /// **'Активен'**
  String get settingsKodikTokenActive;

  /// No description provided for @settingsKodikTokenMissing.
  ///
  /// In ru, this message translates to:
  /// **'Не задан'**
  String get settingsKodikTokenMissing;

  /// No description provided for @settingsProxyUrl.
  ///
  /// In ru, this message translates to:
  /// **'URL прокси (Cloudflare Workers)'**
  String get settingsProxyUrl;

  /// No description provided for @settingsProxyUrlHint.
  ///
  /// In ru, this message translates to:
  /// **'https://your-worker.workers.dev'**
  String get settingsProxyUrlHint;

  /// No description provided for @settingsAbout.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDesc.
  ///
  /// In ru, this message translates to:
  /// **'MiAni — личный клиент для просмотра аниме без рекламы, баннеров и комментариев.'**
  String get settingsAboutDesc;

  /// No description provided for @lastWatchedInfo.
  ///
  /// In ru, this message translates to:
  /// **'Серия {episode} • {time}'**
  String lastWatchedInfo(int episode, String time);

  /// No description provided for @franchiseEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Связанные тайтлы не найдены.'**
  String get franchiseEmpty;

  /// No description provided for @relatedSequel.
  ///
  /// In ru, this message translates to:
  /// **'Продолжение'**
  String get relatedSequel;

  /// No description provided for @relatedPrequel.
  ///
  /// In ru, this message translates to:
  /// **'Предыстория'**
  String get relatedPrequel;

  /// No description provided for @relatedSideStory.
  ///
  /// In ru, this message translates to:
  /// **'Ответвление'**
  String get relatedSideStory;

  /// No description provided for @relatedSpinOff.
  ///
  /// In ru, this message translates to:
  /// **'Спин-офф'**
  String get relatedSpinOff;

  /// No description provided for @relatedParent.
  ///
  /// In ru, this message translates to:
  /// **'Основа'**
  String get relatedParent;

  /// No description provided for @relatedSummary.
  ///
  /// In ru, this message translates to:
  /// **'Рекап'**
  String get relatedSummary;

  /// No description provided for @relatedOther.
  ///
  /// In ru, this message translates to:
  /// **'Связано'**
  String get relatedOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
