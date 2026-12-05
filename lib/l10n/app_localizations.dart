import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'إعراب'**
  String get appName;

  /// No description provided for @alfiyyaTitle.
  ///
  /// In en, this message translates to:
  /// **'Verses from Ibn Malik’s Alfiyya'**
  String get alfiyyaTitle;

  /// No description provided for @alfiyyaGlossaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Alfiyya glossary'**
  String get alfiyyaGlossaryTitle;

  /// No description provided for @alfiyyaGlossaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Words and expressions from the selected verses.'**
  String get alfiyyaGlossaryDescription;

  /// No description provided for @alfiyyaOpen.
  ///
  /// In en, this message translates to:
  /// **'Read verses from the Alfiyya'**
  String get alfiyyaOpen;

  /// No description provided for @alfiyyaOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional, ungraded reading; it does not affect your score or unlocks.'**
  String get alfiyyaOptional;

  /// No description provided for @alfiyyaVerseLabel.
  ///
  /// In en, this message translates to:
  /// **'From the Alfiyya'**
  String get alfiyyaVerseLabel;

  /// No description provided for @alfiyyaExample.
  ///
  /// In en, this message translates to:
  /// **'An example connected to the lesson'**
  String get alfiyyaExample;

  /// No description provided for @alfiyyaMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More detail'**
  String get alfiyyaMoreDetails;

  /// No description provided for @alfiyyaSource.
  ///
  /// In en, this message translates to:
  /// **'Source: Ibn Malik, Alfiyyat Ibn Malik.'**
  String get alfiyyaSource;

  /// No description provided for @grammarStateRaf.
  ///
  /// In en, this message translates to:
  /// **'Raf'**
  String get grammarStateRaf;

  /// No description provided for @grammarStateNasb.
  ///
  /// In en, this message translates to:
  /// **'Nasb'**
  String get grammarStateNasb;

  /// No description provided for @grammarStateJarr.
  ///
  /// In en, this message translates to:
  /// **'Jarr'**
  String get grammarStateJarr;

  /// No description provided for @grammarStateJazm.
  ///
  /// In en, this message translates to:
  /// **'Jazm'**
  String get grammarStateJazm;

  /// No description provided for @grammarStateIndeclinable.
  ///
  /// In en, this message translates to:
  /// **'Indeclinable'**
  String get grammarStateIndeclinable;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// No description provided for @lessonsTab.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessonsTab;

  /// No description provided for @practiceTab.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTab;

  /// No description provided for @progressTab.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTab;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn why Arabic endings change'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Build the grammar instincts to read Arabic correctly, even when the vowel marks are not written.'**
  String get welcomeBody;

  /// No description provided for @exampleLabel.
  ///
  /// In en, this message translates to:
  /// **'A first look'**
  String get exampleLabel;

  /// No description provided for @exampleSentence.
  ///
  /// In en, this message translates to:
  /// **'الطَّالِبُ مُجْتَهِدٌ'**
  String get exampleSentence;

  /// No description provided for @exampleExplanation.
  ///
  /// In en, this message translates to:
  /// **'Both words end with damma because this is a basic nominal sentence.'**
  String get exampleExplanation;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get startLearning;

  /// No description provided for @pathContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your path'**
  String get pathContinueTitle;

  /// No description provided for @pathCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Path checkpoint complete'**
  String get pathCompleteTitle;

  /// No description provided for @pathMastery.
  ///
  /// In en, this message translates to:
  /// **'{percent}% mastery'**
  String pathMastery(String percent);

  /// No description provided for @pathContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue lesson'**
  String get pathContinueAction;

  /// No description provided for @moduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Beginner foundations'**
  String get moduleTitle;

  /// No description provided for @moduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'58 guided lessons'**
  String get moduleSubtitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Curriculum content is coming in the next phase.'**
  String get comingSoon;

  /// No description provided for @lessonNumber.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String lessonNumber(String number);

  /// No description provided for @estimatedMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String estimatedMinutes(String minutes);

  /// No description provided for @estimatedMinutesPlural.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String estimatedMinutesPlural(String minutes);

  /// No description provided for @objectivesTitle.
  ///
  /// In en, this message translates to:
  /// **'What you will learn'**
  String get objectivesTitle;

  /// No description provided for @mindMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Mind map'**
  String get mindMapTitle;

  /// No description provided for @mindMapIntro.
  ///
  /// In en, this message translates to:
  /// **'Review how the lesson’s ideas connect before you practice.'**
  String get mindMapIntro;

  /// No description provided for @vocalizedLabel.
  ///
  /// In en, this message translates to:
  /// **'With vowel marks'**
  String get vocalizedLabel;

  /// No description provided for @unvocalizedLabel.
  ///
  /// In en, this message translates to:
  /// **'Without vowel marks'**
  String get unvocalizedLabel;

  /// No description provided for @wordAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Word analysis'**
  String get wordAnalysisTitle;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @signLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signLabel;

  /// No description provided for @endingLabel.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get endingLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get reasonLabel;

  /// No description provided for @lessonPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get lessonPracticeTitle;

  /// No description provided for @contentLoadError.
  ///
  /// In en, this message translates to:
  /// **'The lesson could not be loaded.'**
  String get contentLoadError;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @checkAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get checkAnswer;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @quickCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick check'**
  String get quickCheckTitle;

  /// No description provided for @learningModeSimpleQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an answer'**
  String get learningModeSimpleQuestionTitle;

  /// No description provided for @learningModeDetailedQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the rule'**
  String get learningModeDetailedQuestionTitle;

  /// No description provided for @learningModeAdultQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply the rule'**
  String get learningModeAdultQuestionTitle;

  /// No description provided for @learningModeDetailedQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Identify the word\'s role and ending before you choose.'**
  String get learningModeDetailedQuestionHint;

  /// No description provided for @learningModeAdultQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Use syntax, morphology, and context to justify the best reading.'**
  String get learningModeAdultQuestionHint;

  /// No description provided for @chooseTopicPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which word is the topic (mubtada)?'**
  String get chooseTopicPrompt;

  /// No description provided for @correctAnswerTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correctAnswerTitle;

  /// No description provided for @correctAnswerCelebration.
  ///
  /// In en, this message translates to:
  /// **'You got it! Keep going.'**
  String get correctAnswerCelebration;

  /// No description provided for @incorrectAnswerTitle.
  ///
  /// In en, this message translates to:
  /// **'Not quite yet'**
  String get incorrectAnswerTitle;

  /// No description provided for @exploreWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore the sentence'**
  String get exploreWordsTitle;

  /// No description provided for @exploreWordsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap each word to see its role, state, sign, ending, and reason.'**
  String get exploreWordsBody;

  /// No description provided for @lessonCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete!'**
  String get lessonCompleteTitle;

  /// No description provided for @lessonCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'You noticed how word endings can reveal a word\'s job in a sentence.'**
  String get lessonCompleteBody;

  /// No description provided for @restartLesson.
  ///
  /// In en, this message translates to:
  /// **'Practice again'**
  String get restartLesson;

  /// No description provided for @returnToLessons.
  ///
  /// In en, this message translates to:
  /// **'Back to lessons'**
  String get returnToLessons;

  /// No description provided for @previousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousStep;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @nextStepLocked.
  ///
  /// In en, this message translates to:
  /// **'Answer this question to continue'**
  String get nextStepLocked;

  /// No description provided for @stepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepProgress(String current, String total);

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTitle;

  /// No description provided for @practiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises will unlock with each lesson.'**
  String get practiceSubtitle;

  /// No description provided for @practiceFamilySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your grammar strength, earn stars, and unlock badges—one question at a time.'**
  String get practiceFamilySubtitle;

  /// No description provided for @practiceDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get practiceDailyGoalTitle;

  /// No description provided for @practiceDailyGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {goal} questions'**
  String practiceDailyGoalProgress(String current, String goal);

  /// No description provided for @practiceMixedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mixed review'**
  String get practiceMixedTitle;

  /// No description provided for @practiceMixedBody.
  ///
  /// In en, this message translates to:
  /// **'Review varied questions from lessons you have unlocked or attempted.'**
  String get practiceMixedBody;

  /// No description provided for @practiceWeakAreasTitle.
  ///
  /// In en, this message translates to:
  /// **'Strengthen weak areas'**
  String get practiceWeakAreasTitle;

  /// No description provided for @practiceWeakAreasBody.
  ///
  /// In en, this message translates to:
  /// **'Review items due today first, then lessons below 70% mastery and question types you previously missed.'**
  String get practiceWeakAreasBody;

  /// No description provided for @practiceRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your badges'**
  String get practiceRewardsTitle;

  /// No description provided for @practiceBadgeFirstSteps.
  ///
  /// In en, this message translates to:
  /// **'First Steps'**
  String get practiceBadgeFirstSteps;

  /// No description provided for @practiceBadgePerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect Ten'**
  String get practiceBadgePerfect;

  /// No description provided for @practiceBadgeHabit.
  ///
  /// In en, this message translates to:
  /// **'Practice Habit'**
  String get practiceBadgeHabit;

  /// No description provided for @practiceBadgeGrammarStar.
  ///
  /// In en, this message translates to:
  /// **'Grammar Star'**
  String get practiceBadgeGrammarStar;

  /// No description provided for @practiceCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice complete!'**
  String get practiceCompleteTitle;

  /// No description provided for @practiceScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String practiceScore(String correct, String total);

  /// No description provided for @practiceStarsEarned.
  ///
  /// In en, this message translates to:
  /// **'You earned {stars} stars'**
  String practiceStarsEarned(String stars);

  /// No description provided for @practiceAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice again'**
  String get practiceAgain;

  /// No description provided for @practiceExit.
  ///
  /// In en, this message translates to:
  /// **'Back to practice'**
  String get practiceExit;

  /// No description provided for @practiceExitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit this practice?'**
  String get practiceExitConfirmTitle;

  /// No description provided for @practiceExitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This session won\'t count as completed. Your recorded answer reviews will be kept.'**
  String get practiceExitConfirmBody;

  /// No description provided for @practiceExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get practiceExitConfirm;

  /// No description provided for @practiceExitCancel.
  ///
  /// In en, this message translates to:
  /// **'Continue practice'**
  String get practiceExitCancel;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// No description provided for @progressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning progress will stay on this device.'**
  String get progressSubtitle;

  /// No description provided for @progressCurriculumSummary.
  ///
  /// In en, this message translates to:
  /// **'{mastered} of {total} lessons mastered'**
  String progressCurriculumSummary(String mastered, String total);

  /// No description provided for @progressLessonsStarted.
  ///
  /// In en, this message translates to:
  /// **'Lessons started'**
  String get progressLessonsStarted;

  /// No description provided for @progressPracticeStars.
  ///
  /// In en, this message translates to:
  /// **'Practice stars'**
  String get progressPracticeStars;

  /// No description provided for @progressDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get progressDailyGoal;

  /// No description provided for @progressPracticeAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Practice accuracy'**
  String get progressPracticeAccuracy;

  /// No description provided for @progressStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get progressStreak;

  /// No description provided for @progressTotalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get progressTotalXp;

  /// No description provided for @progressLevelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress by level'**
  String get progressLevelsTitle;

  /// No description provided for @progressAverageMastery.
  ///
  /// In en, this message translates to:
  /// **'Average mastery: {percent}%'**
  String progressAverageMastery(String percent);

  /// No description provided for @progressNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next: {lesson}'**
  String progressNextLesson(String lesson);

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About & credits'**
  String get aboutTitle;

  /// No description provided for @aboutAppVersionTitle.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get aboutAppVersionTitle;

  /// No description provided for @aboutAppVersion.
  ///
  /// In en, this message translates to:
  /// **'{version}'**
  String aboutAppVersion(String version);

  /// No description provided for @aboutAppVersionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the app version.'**
  String get aboutAppVersionError;

  /// No description provided for @androidReviewerAccessEnabled.
  ///
  /// In en, this message translates to:
  /// **'Reviewer access enabled on this device.'**
  String get androidReviewerAccessEnabled;

  /// No description provided for @aboutPurposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Our purpose'**
  String get aboutPurposeTitle;

  /// No description provided for @aboutPurposeBody.
  ///
  /// In en, this message translates to:
  /// **'إعراب teaches learners to infer Arabic word endings from grammar, word form, and context. Lessons move gradually from examples to independent reading without vowel marks.'**
  String get aboutPurposeBody;

  /// No description provided for @aboutCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'Developed by Ebaid LLC'**
  String get aboutCompanyTitle;

  /// No description provided for @aboutCompanyBody.
  ///
  /// In en, this message translates to:
  /// **'Ebaid LLC develops practical educational technology that makes structured learning more accessible. It created and publishes إعراب, including the app\'s original software, lesson explanations, examples, translations, feedback, and exercises.'**
  String get aboutCompanyBody;

  /// No description provided for @aboutResourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Resources and attribution'**
  String get aboutResourcesTitle;

  /// No description provided for @aboutResourceTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Resource'**
  String get aboutResourceTitleLabel;

  /// No description provided for @aboutResourceAuthorLabel.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get aboutResourceAuthorLabel;

  /// No description provided for @aboutResourceCitationLabel.
  ///
  /// In en, this message translates to:
  /// **'Source note'**
  String get aboutResourceCitationLabel;

  /// No description provided for @aboutReviewersTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher reviewers'**
  String get aboutReviewersTitle;

  /// No description provided for @aboutReviewerName.
  ///
  /// In en, this message translates to:
  /// **'د. شريف محمد الصادق'**
  String get aboutReviewerName;

  /// No description provided for @aboutReviewerCredentials.
  ///
  /// In en, this message translates to:
  /// **'Lecturer in Linguistics, Faculty of Islamic and Arabic Studies for Men in Cairo, Al-Azhar University'**
  String get aboutReviewerCredentials;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @restorePurchasesChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for previous purchases…'**
  String get restorePurchasesChecking;

  /// No description provided for @restorePurchasesSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has been restored.'**
  String get restorePurchasesSuccess;

  /// No description provided for @restorePurchasesNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No active subscription was found for this store account.'**
  String get restorePurchasesNoneFound;

  /// No description provided for @restorePurchasesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchase restoration is not configured yet.'**
  String get restorePurchasesUnavailable;

  /// No description provided for @restorePurchasesError.
  ///
  /// In en, this message translates to:
  /// **'Could not restore your subscription. Check your connection and try again.'**
  String get restorePurchasesError;

  /// No description provided for @plusTitle.
  ///
  /// In en, this message translates to:
  /// **'إعراب Plus'**
  String get plusTitle;

  /// No description provided for @plusDescription.
  ///
  /// In en, this message translates to:
  /// **'Continue your grammar journey with advanced study.'**
  String get plusDescription;

  /// No description provided for @plusProgressiveUnlockNotice.
  ///
  /// In en, this message translates to:
  /// **'Plus unlocks Level 2 and above. Lessons still open in order as you reach 70% mastery in earlier lessons.'**
  String get plusProgressiveUnlockNotice;

  /// No description provided for @plusBenefitLessons.
  ///
  /// In en, this message translates to:
  /// **'Unlock Level 2 and all following levels.'**
  String get plusBenefitLessons;

  /// No description provided for @plusBenefitPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice across a wider range of grammar topics.'**
  String get plusBenefitPractice;

  /// No description provided for @plusBenefitExplanations.
  ///
  /// In en, this message translates to:
  /// **'Explore extended explanations and examples.'**
  String get plusBenefitExplanations;

  /// No description provided for @plusLevelNotice.
  ///
  /// In en, this message translates to:
  /// **'إعراب Plus subscription required for this level.'**
  String get plusLevelNotice;

  /// No description provided for @plusRequired.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to إعراب Plus to unlock this level.'**
  String get plusRequired;

  /// No description provided for @plusMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly subscription'**
  String get plusMonthly;

  /// No description provided for @plusAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual subscription'**
  String get plusAnnual;

  /// No description provided for @plusPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Renews every month'**
  String get plusPerMonth;

  /// No description provided for @plusPerYear.
  ///
  /// In en, this message translates to:
  /// **'Renews every year'**
  String get plusPerYear;

  /// No description provided for @plusPurchaseAction.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get plusPurchaseAction;

  /// No description provided for @plusPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'إعراب Plus is now active.'**
  String get plusPurchaseSuccess;

  /// No description provided for @plusPurchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled.'**
  String get plusPurchaseCancelled;

  /// No description provided for @plusPurchaseChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking subscription…'**
  String get plusPurchaseChecking;

  /// No description provided for @plusPurchaseError.
  ///
  /// In en, this message translates to:
  /// **'The subscription could not be completed. Please try again.'**
  String get plusPurchaseError;

  /// No description provided for @plusNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions are not available right now. Please try again later.'**
  String get plusNotConfigured;

  /// No description provided for @plusOfferingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No subscription packages are currently available.'**
  String get plusOfferingUnavailable;

  /// No description provided for @plusOfferingError.
  ///
  /// In en, this message translates to:
  /// **'Could not load subscription packages.'**
  String get plusOfferingError;

  /// No description provided for @plusRenewalDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Payment is charged through your app store and renews automatically unless cancelled in the store subscription settings before renewal.'**
  String get plusRenewalDisclosure;

  /// No description provided for @plusPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get plusPrivacyPolicy;

  /// No description provided for @plusTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get plusTermsOfUse;

  /// No description provided for @plusConfigurationError.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions could not be configured. Please try again later.'**
  String get plusConfigurationError;

  /// No description provided for @plusExternalLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this page. Please try again.'**
  String get plusExternalLinkError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @glossaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Grammar glossary'**
  String get glossaryTitle;

  /// No description provided for @glossaryExampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get glossaryExampleLabel;

  /// No description provided for @glossarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Arabic, English, or transliteration'**
  String get glossarySearchHint;

  /// No description provided for @glossaryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching grammar terms.'**
  String get glossaryNoResults;

  /// No description provided for @glossaryLessonLinks.
  ///
  /// In en, this message translates to:
  /// **'Connected to {count} lessons'**
  String glossaryLessonLinks(String count);

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @bookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved items'**
  String get bookmarksTitle;

  /// No description provided for @bookmarksEmpty.
  ///
  /// In en, this message translates to:
  /// **'Bookmark a lesson, worked example, or glossary term to find it here.'**
  String get bookmarksEmpty;

  /// No description provided for @bookmarkedLessons.
  ///
  /// In en, this message translates to:
  /// **'Saved lessons'**
  String get bookmarkedLessons;

  /// No description provided for @bookmarkedExamples.
  ///
  /// In en, this message translates to:
  /// **'Saved examples'**
  String get bookmarkedExamples;

  /// No description provided for @bookmarkedTerms.
  ///
  /// In en, this message translates to:
  /// **'Saved glossary terms'**
  String get bookmarkedTerms;

  /// No description provided for @addBookmark.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get addBookmark;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved items'**
  String get removeBookmark;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @textSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeTitle;

  /// No description provided for @textSizeBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a comfortable reading size. This setting applies throughout the app.'**
  String get textSizeBody;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get textSizeDefault;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get textSizeLargest;

  /// No description provided for @learningModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning style'**
  String get learningModeTitle;

  /// No description provided for @learningModeBody.
  ///
  /// In en, this message translates to:
  /// **'Choose how much explanation you want to see in lessons.'**
  String get learningModeBody;

  /// No description provided for @learningModeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get learningModeSimple;

  /// No description provided for @learningModeDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get learningModeDetailed;

  /// No description provided for @learningModeAdult.
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get learningModeAdult;

  /// No description provided for @learnerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Learner type'**
  String get learnerProfileTitle;

  /// No description provided for @learnerProfileBody.
  ///
  /// In en, this message translates to:
  /// **'This helps us shape the pace and encouragement for your learning path.'**
  String get learnerProfileBody;

  /// No description provided for @learnerProfileYoung.
  ///
  /// In en, this message translates to:
  /// **'Young learner'**
  String get learnerProfileYoung;

  /// No description provided for @learnerProfileYoungSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guided steps, cheerful colors, and friendly encouragement'**
  String get learnerProfileYoungSubtitle;

  /// No description provided for @learnerProfileGeneral.
  ///
  /// In en, this message translates to:
  /// **'General learner'**
  String get learnerProfileGeneral;

  /// No description provided for @learnerProfileGeneralSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deeper grammatical explanations and direct rule application'**
  String get learnerProfileGeneralSubtitle;

  /// No description provided for @comingSoonShort.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonShort;

  /// No description provided for @learnerProfileChange.
  ///
  /// In en, this message translates to:
  /// **'Change learner type'**
  String get learnerProfileChange;

  /// No description provided for @youngLearnerBanner.
  ///
  /// In en, this message translates to:
  /// **'A fun step-by-step adventure'**
  String get youngLearnerBanner;

  /// No description provided for @youngLearnerQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Read the example carefully, then pick the right answer.'**
  String get youngLearnerQuestionHint;

  /// No description provided for @learningIllustrationLabel.
  ///
  /// In en, this message translates to:
  /// **'A cheerful Arabic learning card'**
  String get learningIllustrationLabel;

  /// No description provided for @celebrationIllustrationLabel.
  ///
  /// In en, this message translates to:
  /// **'A colorful Arabic grammar celebration'**
  String get celebrationIllustrationLabel;

  /// No description provided for @homeStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String homeStreakDays(String days);

  /// No description provided for @homeTotalXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String homeTotalXp(String xp);

  /// No description provided for @streakMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak!'**
  String streakMilestoneTitle(String days);

  /// No description provided for @streakMilestoneBody.
  ///
  /// In en, this message translates to:
  /// **'Keep it up. Come back tomorrow to extend it.'**
  String get streakMilestoneBody;

  /// No description provided for @perfectScoreMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect score!'**
  String get perfectScoreMilestoneTitle;

  /// No description provided for @perfectScoreMilestoneBody.
  ///
  /// In en, this message translates to:
  /// **'You answered every question correctly.'**
  String get perfectScoreMilestoneBody;

  /// No description provided for @practiceXpEarned.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String practiceXpEarned(String xp);

  /// No description provided for @lessonUnlockRequirement.
  ///
  /// In en, this message translates to:
  /// **'Reach {percent} mastery in each lesson to unlock the next.'**
  String lessonUnlockRequirement(String percent);

  /// No description provided for @lessonLockedPrevious.
  ///
  /// In en, this message translates to:
  /// **'Locked until the previous lesson is mastered'**
  String get lessonLockedPrevious;

  /// No description provided for @lessonMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery: {percent}'**
  String lessonMastery(String percent);

  /// No description provided for @lessonPracticeAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice again'**
  String get lessonPracticeAgain;

  /// No description provided for @lessonUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get lessonUpdated;

  /// No description provided for @lessonUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'This lesson has updated content. Explore it again.'**
  String get lessonUpdatedMessage;

  /// No description provided for @lessonRetryBody.
  ///
  /// In en, this message translates to:
  /// **'You need {percent} to unlock the next lesson. Mistakes are part of learning, and a new attempt has no penalty.'**
  String lessonRetryBody(String percent);

  /// No description provided for @courseCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'You completed the course. Well done!'**
  String get courseCompleteTitle;

  /// No description provided for @courseCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'An important step in your Arabic journey. Keep reviewing to strengthen what you have learned.'**
  String get courseCompleteBody;

  /// No description provided for @courseCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'Lessons completed: {count}\nAverage mastery: {mastery}'**
  String courseCompleteSummary(String count, String mastery);

  /// No description provided for @courseReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review what you learned'**
  String get courseReviewAction;

  /// No description provided for @rateAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateAppTitle;

  /// No description provided for @rateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying إعراب? Share a review to help others discover the app.'**
  String get rateAppSubtitle;

  /// No description provided for @rateAppUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the review prompt right now. Please try again later.'**
  String get rateAppUnavailable;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
