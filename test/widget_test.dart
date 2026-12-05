import 'dart:convert';
import 'dart:io';

import 'package:arabic_grammar/app.dart';
import 'package:arabic_grammar/core/config/app_environment.dart';
import 'package:arabic_grammar/core/localization/arabic_diacritics.dart';
import 'package:arabic_grammar/core/localization/locale_controller.dart';
import 'package:arabic_grammar/core/models/content_models.dart';
import 'package:arabic_grammar/core/progress/lesson_progress_controller.dart';
import 'package:arabic_grammar/core/subscriptions/subscription_configuration.dart';
import 'package:arabic_grammar/core/subscriptions/subscription_controller.dart';
import 'package:arabic_grammar/core/theme/app_theme.dart';
import 'package:arabic_grammar/core/user/user_data_controller.dart';
import 'package:arabic_grammar/shared/widgets/young_learner_mascot.dart';
import 'package:arabic_grammar/shared/widgets/course_completion_celebration.dart';
import 'package:arabic_grammar/features/home/home_screen.dart';
import 'package:arabic_grammar/features/about/about_screen.dart';
import 'package:arabic_grammar/features/lessons/lesson_detail_screen.dart';
import 'package:arabic_grammar/features/practice/practice_screen.dart';
import 'package:arabic_grammar/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  for (final otherLessonComplete in [false, true]) {
    testWidgets(
      'course celebration requires all lessons mastered: $otherLessonComplete',
      (tester) async {
        final lessons = _draftCatalog().lessons.take(2).toList();
        final lesson = lessons.last;
        final progress = LessonProgressController.inMemory();
        await progress.prepareLesson(lesson);
        if (otherLessonComplete) {
          await progress.complete(lessons.first.id, 0, mastery: 75);
        }
        for (final exercise in lesson.exercises) {
          await progress.recordFirstAttempt(
            lesson.id,
            exercise.id,
            correct: true,
          );
        }
        final finalStep =
            1 +
            lesson.sections.length +
            lesson.sections.fold<int>(0, (sum, s) => sum + s.examples.length) +
            (lesson.mindMap == null ? 0 : 1) +
            lesson.exercises.length;
        await progress.saveStep(lesson.id, finalStep - 1);
        Widget screen() => MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightFor(youngLearner: false),
          home: LessonDetailScreen(
            lesson: lesson,
            courseLessons: lessons,
            progressController: progress,
            userDataController: UserDataController.inMemory(),
          ),
        );
        await tester.pumpWidget(screen());
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('lessonNextStep')));
        await tester.pumpAndSettle();
        expect(
          find.byType(CourseCompletionCelebration),
          otherLessonComplete ? findsOneWidget : findsNothing,
        );
        if (otherLessonComplete) {
          expect(find.text('أتممت المنهج، أحسنت!'), findsOneWidget);
          expect(find.textContaining('٨٨%'), findsOneWidget);
          await tester.tap(find.text('إغلاق'));
          await tester.pumpAndSettle();
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(screen());
          await tester.pumpAndSettle();
          expect(find.byType(CourseCompletionCelebration), findsNothing);
        }
      },
    );
  }

  testWidgets('course celebration respects reduced motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: CourseCompletionCelebration(lessonCount: 58, mastery: 90),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('courseFireworks')), findsNothing);
    expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
    expect(find.textContaining('٥٨'), findsOneWidget);
  });

  testWidgets('course fireworks fill the screen and finish without looping', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CourseCompletionCelebration(lessonCount: 58, mastery: 90),
      ),
    );
    final fireworks = find.byKey(const ValueKey('courseFireworks'));
    expect(tester.getSize(fireworks), tester.getSize(find.byType(Dialog)));
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.text('راجع ما تعلّمت'), findsOneWidget);
  });

  testWidgets('general learner sees internal vowels in passive examples', (
    tester,
  ) async {
    final lesson = _draftCatalog().lessons.singleWhere(
      (lesson) => lesson.id == 'lesson_35',
    );
    final progress = LessonProgressController.inMemory();
    await progress.prepareLesson(lesson);
    await progress.saveStep(lesson.id, 3);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightFor(youngLearner: false),
        home: LessonDetailScreen(
          lesson: lesson,
          progressController: progress,
          userDataController: UserDataController.inMemory(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('كُتِبَ'), findsOneWidget);
    expect(find.text('كتبَ'), findsNothing);
  });

  for (final language in ['ar', 'en']) {
    testWidgets('optional Alfiyya reading preserves progress in $language', (
      tester,
    ) async {
      final catalog = _draftCatalog();
      final lesson = catalog.lessons.firstWhere(
        (item) => item.id == 'lesson_07',
      );
      final progress = LessonProgressController.inMemory();
      await progress.prepareLesson(lesson);
      for (final exercise in lesson.exercises) {
        await progress.recordFirstAttempt(
          lesson.id,
          exercise.id,
          correct: true,
        );
      }
      final finalStep =
          1 +
          lesson.sections.length +
          lesson.sections.fold<int>(
            0,
            (count, section) => count + section.examples.length,
          ) +
          (lesson.mindMap == null ? 0 : 1) +
          lesson.exercises.length;
      await progress.complete(lesson.id, finalStep, mastery: 80);

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightFor(youngLearner: false),
          home: LessonDetailScreen(
            lesson: lesson,
            progressController: progress,
            userDataController: UserDataController.inMemory(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(LessonDetailScreen)),
      );
      expect(progress.isCompleted(lesson.id), isTrue);
      final attempts = progress.attemptsFor(lesson.id);
      final xp = progress.totalXp;
      await tester.ensureVisible(
        find.byKey(const ValueKey('openAlfiyyaReading')),
      );
      await tester.tap(find.byKey(const ValueKey('openAlfiyyaReading')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.alfiyyaTitle), findsOneWidget);
      expect(find.text(l10n.alfiyyaOptional), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('openAlfiyyaGlossary')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.alfiyyaGlossaryTitle), findsOneWidget);
      await tester.enterText(
        find.byType(SearchBar),
        language == 'ar' ? 'هَاك' : 'hāka',
      );
      await tester.pumpAndSettle();
      expect(find.text('هاك'), findsOneWidget);
      await tester.tap(find.text('هاك'));
      await tester.pumpAndSettle();
      expect(find.text('«هاك حروف الجر»'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        find.text(language == 'ar' ? 'أقسام الكلمة' : 'Word classes'),
        findsOneWidget,
      );
      final verseBox = find.byKey(const ValueKey('alfiyya-verse-0'));
      expect(verseBox, findsOneWidget);
      expect(
        find.descendant(
          of: verseBox,
          matching: find.text(l10n.alfiyyaVerseLabel),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: verseBox,
          matching: find.textContaining('كلامنا لفظ مفيد'),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.alfiyyaExample), findsOneWidget);
      final workedExample = find.text(
        language == 'ar'
            ? 'في «ذهبَ الطالبُ إلى المدرسةِ»: «ذهب» فعل، و«الطالب» اسم، و«إلى» حرف.'
            : 'In ذهبَ الطالبُ إلى المدرسةِ: ذهب is a verb, الطالب a noun, and إلى a particle.',
      );
      expect(workedExample, findsOneWidget);
      expect(
        Directionality.of(tester.element(workedExample)),
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(
        tester
            .widget<Directionality>(
              find
                  .ancestor(
                    of: find.textContaining('كلامنا لفظ مفيد'),
                    matching: find.byType(Directionality),
                  )
                  .first,
            )
            .textDirection,
        TextDirection.rtl,
      );
      final prepositions = find.text(
        language == 'ar' ? 'حروف الجر' : 'Prepositions',
      );
      await tester.scrollUntilVisible(
        prepositions,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(prepositions);
      await tester.pumpAndSettle();
      await tester.tap(prepositions);
      await tester.pumpAndSettle();
      final advancedText = find.textContaining(
        language == 'ar' ? 'لغات عربية مخصوصة' : 'particular dialectal usages',
      );
      expect(advancedText, findsNothing);
      await tester.ensureVisible(find.text(l10n.alfiyyaMoreDetails));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.alfiyyaMoreDetails));
      await tester.pumpAndSettle();
      await tester.ensureVisible(advancedText);
      await tester.pumpAndSettle();
      expect(advancedText.hitTestable(), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(progress.masteryFor(lesson.id), 80);
      expect(progress.attemptsFor(lesson.id), attempts);
      expect(progress.totalXp, xp);
      expect(progress.stepFor(lesson.id), finalStep);
      expect(progress.isCompleted(lesson.id), isTrue);
    });
  }

  testWidgets('approved lessons expose reviewed Alfiyya readings', (
    tester,
  ) async {
    final lesson = _draftCatalog().lessons.singleWhere(
      (lesson) => lesson.id == 'lesson_07',
    );
    final progress = LessonProgressController.inMemory();
    await progress.prepareLesson(lesson);
    for (final exercise in lesson.exercises) {
      await progress.recordFirstAttempt(lesson.id, exercise.id, correct: true);
    }
    final finalStep =
        1 +
        lesson.sections.length +
        lesson.sections.fold<int>(
          0,
          (count, section) => count + section.examples.length,
        ) +
        (lesson.mindMap == null ? 0 : 1) +
        lesson.exercises.length;
    await progress.complete(lesson.id, finalStep, mastery: 80);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightFor(youngLearner: false),
        home: LessonDetailScreen(
          lesson: lesson,
          progressController: progress,
          userDataController: UserDataController.inMemory(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('openAlfiyyaReading')), findsOneWidget);
    expect(progress.isCompleted(lesson.id), isTrue);
  });

  testWidgets('Android internal access hides billing and Plus locks', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final controller = await SubscriptionController.configureFromEnvironment(
      configuration: const SubscriptionConfiguration(
        androidInternalTestAccess: true,
      ),
    );
    debugDefaultTargetPlatformOverride = null;
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        subscriptionController: controller,
        contentCatalog: _draftCatalog(),
      ),
    );
    await tester.tap(find.byTooltip('المزيد'));
    await tester.pumpAndSettle();
    expect(find.text('استعادة الاشتراكات'), findsNothing);
    await tester.tapAt(const Offset(10, 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الدروس'));
    await tester.pumpAndSettle();
    expect(find.textContaining('إعراب بلس'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Level 2 gates lesson tap on prerequisites and offers Plus via level card',
    (tester) async {
      final catalog = _draftCatalog();
      final progressController = LessonProgressController.inMemory();
      await tester.pumpWidget(
        ArabicGrammarApp(
          environment: const AppEnvironment(AppFlavor.production),
          localeController: LocaleController.inMemory(),
          lessonProgressController: progressController,
          contentCatalog: catalog,
        ),
      );

      await tester.tap(find.text('الدروس'));
      await tester.pumpAndSettle();
      final levelTwo = catalog.levels.firstWhere((level) => level.order == 2);
      final premiumLesson = catalog.lessons.firstWhere(
        (lesson) => lesson.id == levelTwo.lessonIds.first,
      );
      final premiumTitle = find.text(premiumLesson.title.ar);
      await tester.scrollUntilVisible(
        premiumTitle,
        120,
        scrollable: find.byType(Scrollable).last,
      );
      await Scrollable.ensureVisible(
        tester.element(premiumTitle),
        alignment: 0.25,
      );
      await tester.pumpAndSettle();

      // Prerequisite is unfinished, so tapping the lesson does not open the paywall.
      await tester.tap(premiumTitle);
      await tester.pumpAndSettle();
      expect(
        find.text('الاشتراكات غير متاحة حاليًّا. حاول لاحقًا.'),
        findsNothing,
      );

      // Tapping the Level 2 header card opens the Plus offer at any time.
      final levelTwoHeader = find.text(levelTwo.title.ar);
      await tester.scrollUntilVisible(
        levelTwoHeader,
        -120,
        scrollable: find.byType(Scrollable).last,
      );
      await Scrollable.ensureVisible(
        tester.element(levelTwoHeader),
        alignment: 0.25,
      );
      await tester.pumpAndSettle();
      await tester.tap(levelTwoHeader);
      await tester.pumpAndSettle();

      expect(find.text('إعراب بلس'), findsWidgets);
      expect(
        find.textContaining('وتُفتح الدروس بالتدريج عند إتقان كل درس سابق'),
        findsOneWidget,
      );
      expect(
        find.text('الاشتراكات غير متاحة حاليًّا. حاول لاحقًا.'),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.text('الاشتراكات غير متاحة حاليًّا. حاول لاحقًا.')),
      ).pop();
      await tester.pumpAndSettle();

      // Once prerequisites are mastered, tapping the premium lesson opens the Plus offer.
      for (final prereqId in premiumLesson.prerequisites) {
        await progressController.complete(prereqId, 0, mastery: 100);
      }
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(
        tester.element(premiumTitle),
        alignment: 0.25,
      );
      await tester.pumpAndSettle();
      expect(find.text('اشترك في إعراب بلس لفتح هذا المستوى.'), findsWidgets);
      await tester.tap(premiumTitle);
      await tester.pumpAndSettle();
      expect(
        find.text('الاشتراكات غير متاحة حاليًّا. حاول لاحقًا.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('offers purchase restore and explains when not configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.byTooltip('المزيد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('استعادة الاشتراكات'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('استعادة الاشتراكات غير مهيأة بعد.'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('home prioritizes learning in $brightness on a small phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var starts = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(1.4),
            ),
            child: Scaffold(
              body: HomeScreen(
                contentCatalog: _draftCatalog(),
                progressController: LessonProgressController.inMemory(),
                onStartLearning: () => starts++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('ابدأ التعلُّم'),
        100,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('ابدأ التعلُّم'), findsOneWidget);
      expect(find.text('تابع الدرس'), findsNothing);
      expect(find.textContaining('٠'), findsWidgets);
      await tester.ensureVisible(find.text('ابدأ التعلُّم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ابدأ التعلُّم'));
      expect(starts, 1);
      await tester.scrollUntilVisible(
        find.text('الطَّالِبُ مُجْتَهِدٌ'),
        200,
        scrollable: find.byType(Scrollable),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'switches between Arabic and English without changing lesson progress',
    (tester) async {
      final localeController = LocaleController.inMemory(const Locale('ar'));
      final progress = LessonProgressController.inMemory();
      await progress.complete('lesson_01', 0, mastery: 80);

      await tester.pumpWidget(
        ArabicGrammarApp(
          environment: const AppEnvironment(AppFlavor.production),
          localeController: localeController,
          lessonProgressController: progress,
          contentCatalog: _draftCatalog(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('إعراب'), findsOneWidget);
      expect(find.text('تعلَّم لماذا تتغيَّر أواخر الكلمات'), findsOneWidget);
      expect(find.text('الدروس'), findsOneWidget);
      expect(find.text('Learn why Arabic endings change'), findsNothing);
      expect(find.byTooltip('اللغة'), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_outlined), findsNothing);

      expect(
        tester
            .widget<Directionality>(find.byType(Directionality).first)
            .textDirection,
        TextDirection.rtl,
      );
      await tester.tap(find.byTooltip('اللغة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(localeController.locale, const Locale('en'));
      expect(find.text('Learn why Arabic endings change'), findsOneWidget);
      expect(find.text('Lessons'), findsOneWidget);
      expect(
        tester
            .widget<Directionality>(find.byType(Directionality).first)
            .textDirection,
        TextDirection.ltr,
      );
      expect(find.byIcon(Icons.volume_up_outlined), findsNothing);
      await tester.tap(find.byTooltip('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      expect(find.text('الدروس'), findsOneWidget);
      expect(progress.masteryFor('lesson_01'), 80);
    },
  );

  testWidgets('English screens and lesson analysis fit a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(const Locale('en')),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Learn why Arabic endings change'), findsOneWidget);
    for (final tab in ['Practice', 'Progress', 'Lessons']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await Scrollable.ensureVisible(
      tester.element(find.text('Why endings change')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Why endings change'));
    await tester.pumpAndSettle();
    expect(find.text('What you will learn'), findsOneWidget);
    for (var step = 0; step < 3; step++) {
      await tester.tap(find.byKey(const ValueKey('lessonNextStep')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('الطالبُ'));
    await tester.pumpAndSettle();
    expect(find.text('Role'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grammar glossary'));
    await tester.pump();
    await _waitForGlossary(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(SearchBar), 'mubtada');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ExpansionTile).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mixed review'));
    await tester.pumpAndSettle();
    expect(find.text('1/10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens lesson 1 from home', (tester) async {
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.ensureVisible(find.text('ابدأ التعلُّم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ التعلُّم'));
    await tester.pumpAndSettle();

    expect(find.text('المستوى الأول: أساس القراءة'), findsOneWidget);
    expect(find.text('لماذا تتغيَّر أواخر الكلمات؟'), findsOneWidget);

    await tester.tap(find.text('لماذا تتغيَّر أواخر الكلمات؟'));
    await tester.pumpAndSettle();

    expect(find.text('ماذا ستتعلَّم؟'), findsOneWidget);
    expect(find.text('تابع'), findsOneWidget);
  });

  testWidgets('continues directly to the last active lesson from home', (
    tester,
  ) async {
    final progress = LessonProgressController.inMemory();
    await progress.prepareLesson(_draftCatalog().lessons.first);
    await progress.saveStep('lesson_01', 1);

    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: progress,
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.ensureVisible(find.text('تابع الدرس'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تابع الدرس'));
    await tester.pumpAndSettle();

    expect(find.text('الخطوة ٢ من ١٧'), findsOneWidget);
    expect(find.text('تابع'), findsOneWidget);
  });

  testWidgets('continues a previously completed lesson from its saved step', (
    tester,
  ) async {
    final catalog = _draftCatalog();
    final value = catalog.lessons.first;
    final progress = LessonProgressController.inMemory();
    await progress.complete(value.id, 0, mastery: 100);
    await progress.restart(value.id);
    await progress.prepareLesson(value);
    await progress.saveStep(value.id, 1);

    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: progress,
        contentCatalog: catalog,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('تابع الدرس'));
    await tester.tap(find.text('تابع الدرس'));
    await tester.pumpAndSettle();

    expect(find.text('الخطوة ٢ من ١٧'), findsOneWidget);
  });

  testWidgets('shows curriculum sources and review status in About', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Arabic Grammar',
      packageName: 'com.ebaidllc.arabicgrammar',
      version: '0.1.0',
      buildNumber: '25',
      buildSignature: '',
    );
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.byTooltip('المزيد'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('عن التطبيق وشكر المساهمين'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عن التطبيق وشكر المساهمين'));
    await tester.pumpAndSettle();

    expect(find.text('عن التطبيق وشكر المساهمين'), findsOneWidget);
    expect(find.text('إصدار التطبيق'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
    expect(find.textContaining('البناء'), findsNothing);
    expect(
      find.textContaining('من الأمثلة إلى القراءة المستقلة'),
      findsOneWidget,
    );
    expect(find.textContaining('الأمثلة المشكولة'), findsNothing);
    expect(find.text('تطوير ونشر Ebaid LLC'), findsOneWidget);
    expect(find.textContaining('شركة إبيد'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('المرجع: الآجرومية'),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('المرجع: الآجرومية'), findsOneWidget);
    expect(find.textContaining('المؤلف: ابن آجروم'), findsOneWidget);
    expect(
      find.textContaining(
        'بيان المصدر: استند إعداد المنهج إلى مفاهيم نحوية مختارة',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('فأعدّتها Ebaid LLC، وهي مواد تعليمية أصلية'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('المعلّمون المراجعون'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('المعلّمون المراجعون'), findsOneWidget);
    expect(find.text('د. شريف محمد الصادق'), findsOneWidget);
    expect(
      find.text(
        'مدرس اللغويات بكلية الدراسات الإسلامية والعربية للبنين بالقاهرة جامعة الأزهر',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('ما زالت دروس النسخة التجريبية قيد المراجعة'),
      findsNothing,
    );
    expect(find.text('حالة المحتوى'), findsNothing);
    expect(find.textContaining('إصدار المنهج'), findsNothing);
    expect(
      find.textContaining('وسيلة تعليمية ولا يغني عن المعلّم'),
      findsNothing,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('الدعم والمعلومات القانونية'), findsNothing);
    expect(find.textContaining('ahmed@ebaidllc.com'), findsNothing);
    expect(
      find.textContaining('ahmed-ebaid.github.io/arabic-grammar'),
      findsNothing,
    );

    await tester.scrollUntilVisible(
      find.text('المرجع: الآجرومية'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('المرجع: الآجرومية'), findsOneWidget);
    expect(find.textContaining('ابن آجروم'), findsOneWidget);
  });

  testWidgets('Android About version multi-tap enables reviewer access', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    PackageInfo.setMockInitialValues(
      appName: 'Arabic Grammar',
      packageName: 'com.ebaidllc.arabicgrammar',
      version: '0.9.6',
      buildNumber: '83',
      buildSignature: '',
    );
    var enabled = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AboutScreen(
          contentCatalog: _draftCatalog(),
          onEnableReviewerAccess: () async {
            enabled = true;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var tap = 0; tap < 7; tap++) {
      await tester.tap(find.text('0.9.6'));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(enabled, isTrue);
    expect(
      find.text('Reviewer access enabled on this device.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('shows glossary examples and supports bookmarks', (tester) async {
    rootBundle.evict('assets/content/glossary.json');
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.byTooltip('المزيد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معجم النحو'));
    await tester.pump();
    await _waitForGlossary(tester);
    await tester.pumpAndSettle();

    expect(find.text('معجم النحو'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), 'mabni');
    await tester.pumpAndSettle();
    expect(find.text('المبني'), findsOneWidget);

    await tester.tap(find.text('المبني'));
    await tester.pumpAndSettle();
    expect(find.text('مثال'), findsOneWidget);
    expect(find.textContaining('سلّمتُ على هذا'), findsOneWidget);

    await tester.tap(find.byTooltip('حفظ').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('إزالة من المحفوظات'), findsOneWidget);

    final catalog = _draftCatalog();
    final firstLesson = catalog.lessons.firstWhere(
      (lesson) => lesson.id == 'lesson_01',
    );
    final lockedLesson = catalog.lessons.firstWhere(
      (lesson) => lesson.id == 'lesson_54',
    );
    final lockedTile = find.ancestor(
      of: find.text(lockedLesson.title.ar),
      matching: find.byType(ListTile),
    );
    expect(tester.widget<ListTile>(lockedTile).onTap, isNull);
    expect(find.text('مغلق حتى إتقان الدرس السابق'), findsWidgets);

    await tester.ensureVisible(find.text(firstLesson.title.ar));
    await tester.tap(find.text(firstLesson.title.ar));
    await tester.pumpAndSettle();
    expect(find.byType(LessonDetailScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(LessonDetailScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('المبني'), findsOneWidget);
  });

  testWidgets('glossary lesson links respect Plus access', (tester) async {
    rootBundle.evict('assets/content/glossary.json');
    final progress = LessonProgressController.inMemory();
    await progress.complete('lesson_53', 0, mastery: 70);
    final lesson = _draftCatalog().lessons.firstWhere(
      (lesson) => lesson.id == 'lesson_54',
    );
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: progress,
        contentCatalog: _draftCatalog(),
      ),
    );
    await tester.tap(find.byTooltip('المزيد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معجم النحو'));
    await tester.pump();
    await _waitForGlossary(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(SearchBar), 'mabni');
    await tester.pumpAndSettle();
    await tester.tap(find.text('المبني'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(lesson.title.ar));
    await tester.tap(find.text(lesson.title.ar));
    await tester.pumpAndSettle();
    expect(find.text('إعراب بلس'), findsWidgets);
    expect(find.byType(LessonDetailScreen), findsNothing);
  });

  for (final mode in ['مراجعة متنوعة', 'تقوية مواطن الضعف']) {
    testWidgets('can exit $mode without completing the session', (
      tester,
    ) async {
      final progress = LessonProgressController.inMemory();
      final userData = UserDataController.inMemory();
      final catalog = _draftCatalog();
      await tester.pumpWidget(
        ArabicGrammarApp(
          environment: const AppEnvironment(AppFlavor.production),
          localeController: LocaleController.inMemory(),
          lessonProgressController: progress,
          userDataController: userData,
          contentCatalog: catalog,
        ),
      );
      await tester.tap(find.text('التدريب'));
      await tester.pumpAndSettle();
      if (mode == 'تقوية مواطن الضعف') {
        await tester.scrollUntilVisible(
          find.text(mode),
          250,
          scrollable: find.byType(Scrollable).last,
        );
      }
      await tester.tap(find.text(mode));
      await tester.pumpAndSettle();
      expect(find.text('١/١٠'), findsOneWidget);
      await tester.tap(find.text('العودة إلى التدريبات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('متابعة التدريب'));
      await tester.pumpAndSettle();
      expect(find.text('١/١٠'), findsOneWidget);
      final choices = find.byType(ChoiceChip);
      final firstChoice = choices.evaluate().isNotEmpty
          ? choices.first
          : find.byType(OutlinedButton).first;
      await tester.ensureVisible(firstChoice);
      await tester.tap(firstChoice);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تحقَّق من الإجابة'));
      await tester.pumpAndSettle();
      final recorded = [
        for (final lesson in catalog.lessons)
          for (final exercise in [
            ...lesson.exercises,
            ...lesson.repeatExercises,
          ])
            if (userData.reviewStage(lesson.id, exercise.id) >= 0)
              (lesson.id, exercise.id),
      ];
      expect(recorded, hasLength(1));
      await tester.scrollUntilVisible(
        find.text('العودة إلى التدريبات'),
        -250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('العودة إلى التدريبات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العودة إلى التدريبات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الخروج'));
      await tester.pumpAndSettle();
      expect(find.text('مراجعة متنوعة'), findsOneWidget);
      expect(progress.practiceSessionsCompleted, 0);
      expect(progress.practiceTotalAnswered, 0);
      expect(userData.reviewStage(recorded.single.$1, recorded.single.$2), 0);
    });
  }

  testWidgets('starts a ten-question mixed practice session', (tester) async {
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.text('التدريب'));
    await tester.pumpAndSettle();

    expect(find.text('مراجعة متنوعة'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('تقوية مواطن الضعف'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('تقوية مواطن الضعف'), findsOneWidget);
    expect(find.text('٠ من ١٠ أسئلة'), findsOneWidget);

    await tester.ensureVisible(find.text('مراجعة متنوعة'));
    await tester.tap(find.text('مراجعة متنوعة'));
    await tester.pumpAndSettle();

    expect(find.text('١/١٠'), findsOneWidget);
    expect(find.text('لماذا تتغيَّر أواخر الكلمات؟'), findsOneWidget);
  });

  testWidgets('shows curriculum and practice metrics in Progress', (
    tester,
  ) async {
    final progress = LessonProgressController.inMemory();
    await progress.complete('lesson_01', 6, mastery: 80);
    await progress.recordPracticeSession(answered: 10, correct: 8);

    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: progress,
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.text('التقدم'));
    await tester.pumpAndSettle();

    expect(find.text('أتقنت ١ درسًا من أصل ٥٩'), findsOneWidget);
    expect(find.text('نجوم التدريب'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('التقدّم حسب المستوى'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('التقدّم حسب المستوى'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('المستوى الأول: أساس القراءة'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('المستوى الأول: أساس القراءة'), findsOneWidget);
    expect(find.text('١/٧'), findsOneWidget);
  });

  testWidgets('explains an incorrect answer and allows a retry', (
    tester,
  ) async {
    final userDataController = UserDataController.inMemory();
    await userDataController.setLearnerProfile(LearnerProfile.generalLearner);
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        userDataController: userDataController,
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.text('الدروس'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لماذا تتغيَّر أواخر الكلمات؟'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(find.text('تابع'));
      await tester.tap(find.text('تابع'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('الطالبُ'));
    await tester.pumpAndSettle();
    final endingMark = find.byType(HarakaGlyph);
    expect(endingMark, findsOneWidget);
    expect(tester.widget<HarakaGlyph>(endingMark).mark, '\u064F');
    await tester.ensureVisible(find.text('تابع'));
    await tester.tap(find.text('تابع'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('تابع'));
      await tester.tap(find.text('تابع'));
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.textContaining('الفتحة'));
    await tester.tap(find.textContaining('الفتحة'));
    await tester.pump();
    await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
    await tester.tap(find.text('تحقَّق من الإجابة'));
    await tester.pumpAndSettle();

    expect(find.text('ليس بعد'), findsOneWidget);
    expect(find.text('حاول مرة أخرى'), findsOneWidget);

    await tester.ensureVisible(find.text('حاول مرة أخرى'));
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('الضمة'));
    await tester.tap(find.textContaining('الضمة'));
    await tester.pump();
    await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
    await tester.tap(find.text('تحقَّق من الإجابة'));
    await tester.pumpAndSettle();

    expect(find.text('أحسنت!'), findsOneWidget);
    expect(find.textContaining('صحيح'), findsOneWidget);
    expect(find.text('أصبت! واصل التقدّم.'), findsNothing);
    expect(find.text('تابع'), findsOneWidget);
  });

  testWidgets('interactive questions record answers and support retry', (
    tester,
  ) async {
    final lesson = _draftCatalog().lessons.first;
    final progress = LessonProgressController.inMemory();
    await progress.prepareLesson(lesson);
    for (final exercise in lesson.exercises.take(8)) {
      await progress.recordFirstAttempt(lesson.id, exercise.id, correct: true);
    }
    final firstExerciseStep =
        1 +
        lesson.sections.length +
        lesson.sections.fold<int>(
          0,
          (sum, section) => sum + section.examples.length,
        ) +
        1;
    await progress.saveStep(lesson.id, firstExerciseStep + 8);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LessonDetailScreen(
          lesson: lesson,
          progressController: progress,
          userDataController: UserDataController.inMemory(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('interactiveChoice-word-2')));
    await tester.pump();
    await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
    await tester.tap(find.text('تحقَّق من الإجابة'));
    await tester.pumpAndSettle();
    expect(find.text('ليس بعد'), findsOneWidget);
    await tester.ensureVisible(find.text('حاول مرة أخرى'));
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('interactiveChoice-word-1')));
    await tester.pump();
    await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
    await tester.tap(find.text('تحقَّق من الإجابة'));
    await tester.pumpAndSettle();
    expect(find.text('أحسنت!'), findsOneWidget);
    await tester.ensureVisible(find.text('تابع'));
    await tester.tap(find.text('تابع'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('interactiveChoice-damma')));
    await tester.pump();
    final target = tester.widget<Text>(
      find.byKey(const ValueKey('vowelTarget')),
    );
    expect(target.data, 'القلمُ');
    await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
    await tester.tap(find.text('تحقَّق من الإجابة'));
    await tester.pumpAndSettle();
    expect(find.text('أحسنت!'), findsOneWidget);
    expect(
      progress.firstAttemptResult(lesson.id, lesson.exercises[8].id),
      isFalse,
    );
    expect(
      progress.firstAttemptResult(lesson.id, lesson.exercises[9].id),
      isTrue,
    );
  });

  for (final type in [ExerciseType.selectWord, ExerciseType.placeVowel]) {
    testWidgets('interactive $type works in practice', (tester) async {
      final source =
          jsonDecode(File('content/drafts/lesson_01.json').readAsStringSync())
              as Map<String, dynamic>;
      final lessons = source['lessons'] as List<dynamic>;
      final lesson = lessons.first as Map<String, dynamic>;
      final exercise = (lesson['exercises'] as List<dynamic>).firstWhere(
        (item) => item['type'] == type.name,
      );
      lesson['exercises'] = [exercise];
      lesson['repeatExercises'] = [exercise];
      source['lessons'] = [lesson];
      final catalog = ContentCatalog.fromJson(source);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightFor(youngLearner: false),
          home: Scaffold(
            body: PracticeScreen(
              contentCatalog: catalog,
              progressController: LessonProgressController.inMemory(),
              userDataController: UserDataController.inMemory(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('مراجعة متنوعة'));
      await tester.pumpAndSettle();
      final option = catalog.lessons.first.exercises.single.options.firstWhere(
        (option) => option.isCorrect,
      );
      await tester.tap(find.byKey(ValueKey('interactiveChoice-${option.id}')));
      await tester.pump();
      await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
      await tester.tap(find.text('تحقَّق من الإجابة'));
      await tester.pumpAndSettle();
      expect(find.text('أحسنت!'), findsOneWidget);
    });
  }

  testWidgets('navigates lesson steps and gates next on a solved question', (
    tester,
  ) async {
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: LessonProgressController.inMemory(),
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.text('الدروس'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لماذا تتغيَّر أواخر الكلمات؟'));
    await tester.pumpAndSettle();

    expect(_navEnabled(tester, 'lessonPreviousStep'), isFalse);
    expect(_navEnabled(tester, 'lessonNextStep'), isTrue);

    await tester.tap(find.byKey(const ValueKey('lessonNextStep')));
    await tester.pumpAndSettle();
    expect(find.text('الخطوة ٢ من ١٧'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lessonPreviousStep')));
    await tester.pumpAndSettle();
    expect(find.text('الخطوة ١ من ١٧'), findsOneWidget);
    expect(find.text('ماذا ستتعلَّم؟'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(find.text('تابع'));
      await tester.tap(find.text('تابع'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('الطالبُ'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('تابع'));
    await tester.tap(find.text('تابع'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('تابع'));
      await tester.tap(find.text('تابع'));
      await tester.pumpAndSettle();
    }

    expect(find.text('طبِّق القاعدة'), findsOneWidget);
    expect(_navEnabled(tester, 'lessonNextStep'), isFalse);

    await tester.ensureVisible(find.textContaining('الضمة'));
    await tester.tap(find.textContaining('الضمة'));
    await tester.pump();
    await tester.ensureVisible(find.text('تحقَّق من الإجابة'));
    await tester.tap(find.text('تحقَّق من الإجابة'));
    await tester.pumpAndSettle();

    expect(_navEnabled(tester, 'lessonNextStep'), isTrue);

    await tester.tap(find.byKey(const ValueKey('lessonNextStep')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lessonPreviousStep')));
    await tester.pumpAndSettle();

    expect(find.text('أحسنت!'), findsOneWidget);
    expect(_navEnabled(tester, 'lessonNextStep'), isTrue);
  });

  testWidgets('locks lesson 2 until lesson 1 reaches 70 percent', (
    tester,
  ) async {
    final progress = LessonProgressController.inMemory();
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: progress,
        contentCatalog: _draftCatalog(),
      ),
    );

    await tester.tap(find.text('الدروس'));
    await tester.pumpAndSettle();
    final secondLesson = find.text(_draftCatalog().lessons[1].title.ar);
    await tester.scrollUntilVisible(
      secondLesson,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    final secondNode = find.ancestor(
      of: secondLesson,
      matching: find.byType(InkWell),
    );
    expect(
      find.descendant(
        of: secondNode,
        matching: find.text('مغلق حتى إتقان الدرس السابق'),
      ),
      findsOneWidget,
    );

    await progress.complete('lesson_01', 0, mastery: 75);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: secondNode,
        matching: find.text('مغلق حتى إتقان الدرس السابق'),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.text('الإتقان: ٧٥%'),
      -100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('الإتقان: ٧٥%'), findsOneWidget);
    await progress.complete('lesson_01', 0, mastery: 0);
    await tester.pumpAndSettle();
    expect(find.text('الإتقان: ٠%'), findsOneWidget);
    await tester.scrollUntilVisible(
      secondLesson,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.descendant(
        of: secondNode,
        matching: find.text('مغلق حتى إتقان الدرس السابق'),
      ),
      findsNothing,
    );
  });

  testWidgets('updated badge clears after opening the lesson', (tester) async {
    final catalog = _draftCatalog();
    final first = catalog.lessons.first;
    final progress = LessonProgressController.inMemory();
    await progress.complete(first.id, 0, mastery: 80);
    await progress.initializeLessonUpdates(catalog.lessons);
    await tester.pumpWidget(
      ArabicGrammarApp(
        environment: const AppEnvironment(AppFlavor.production),
        localeController: LocaleController.inMemory(),
        lessonProgressController: progress,
        contentCatalog: catalog,
      ),
    );
    await tester.tap(find.text('الدروس'));
    await tester.pumpAndSettle();
    final badge = find.byKey(ValueKey('lessonUpdated-${first.id}'));
    expect(badge, findsOneWidget);
    final box = tester.widget<Container>(badge);
    expect((box.decoration! as BoxDecoration).color, const Color(0xFFB3261E));
    final label = tester.widget<Text>(
      find.descendant(of: badge, matching: find.text('محدَّث')),
    );
    expect(label.style?.color, Colors.white);
    expect(
      find.descendant(of: badge, matching: find.text('محدَّث')),
      findsOneWidget,
    );
    final circle = find
        .ancestor(
          of: find.byIcon(Icons.star_rounded).first,
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getRect(badge).overlaps(tester.getRect(circle)), isTrue);
    await tester.tap(find.text(first.title.ar));
    await tester.pumpAndSettle();
    expect(
      find.text('تجد في هذا الدرس محتوى محدَّثًا. استكشفه من جديد.'),
      findsOneWidget,
    );
    Navigator.of(tester.element(find.byType(LessonDetailScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('lessonUpdated-${first.id}')), findsNothing);
  });

  for (final language in ['ar', 'en']) {
    testWidgets('updated badge fits large text in $language', (tester) async {
      final catalog = _draftCatalog();
      final lesson = catalog.lessons.first;
      final progress = LessonProgressController.inMemory();
      await progress.complete(lesson.id, 0, mastery: 80);
      await progress.initializeLessonUpdates(catalog.lessons);
      final userData = UserDataController.inMemory();
      await userData.setTextScale(1.4);
      await tester.pumpWidget(
        ArabicGrammarApp(
          environment: const AppEnvironment(AppFlavor.production),
          localeController: LocaleController.inMemory(Locale(language)),
          lessonProgressController: progress,
          userDataController: userData,
          contentCatalog: catalog,
        ),
      );
      await tester.tap(find.text(language == 'ar' ? 'الدروس' : 'Lessons'));
      await tester.pumpAndSettle();

      final badge = find.byKey(ValueKey('lessonUpdated-${lesson.id}'));
      await tester.scrollUntilVisible(
        badge,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      final title = find.text(lesson.title.forLanguage(language));
      expect(badge, findsOneWidget);
      expect(title, findsOneWidget);
      expect(tester.getRect(badge).bottom, lessThan(tester.getRect(title).top));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'young learner profile is marked coming soon and cannot be selected',
    (tester) async {
      final userData = UserDataController.inMemory();

      await tester.pumpWidget(
        ArabicGrammarApp(
          environment: const AppEnvironment(AppFlavor.production),
          localeController: LocaleController.inMemory(const Locale('ar')),
          lessonProgressController: LessonProgressController.inMemory(),
          userDataController: userData,
          contentCatalog: _draftCatalog(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('المزيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تغيير نوع المتعلّم'));
      await tester.pumpAndSettle();

      expect(find.text('متعلّم صغير'), findsOneWidget);
      expect(find.text('قريبًا'), findsOneWidget);

      await tester.tap(find.text('متعلّم صغير'));
      await tester.pumpAndSettle();

      expect(find.text('نوع المتعلّم'), findsOneWidget);
      expect(userData.learnerProfile, LearnerProfile.generalLearner);

      await tester.tap(find.text('متعلّم عام'));
      await tester.pumpAndSettle();

      expect(userData.learnerProfile, LearnerProfile.generalLearner);
    },
  );

  testWidgets(
    'general learner mode hides Omar and Maryam mascots and speaker icons',
    (tester) async {
      final userData = UserDataController.inMemory();
      await userData.setLearnerProfile(LearnerProfile.generalLearner);

      await tester.pumpWidget(
        ArabicGrammarApp(
          environment: const AppEnvironment(AppFlavor.production),
          localeController: LocaleController.inMemory(const Locale('ar')),
          lessonProgressController: LessonProgressController.inMemory(),
          userDataController: userData,
          contentCatalog: _draftCatalog(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveHarakaPlayground), findsNothing);
      expect(find.byType(YoungLearnerMascot), findsNothing);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);

      await tester.tap(find.text('الدروس'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('لماذا تتغيَّر أواخر الكلمات؟'));
      await tester.pumpAndSettle();

      expect(find.byType(YoungLearnerMascot), findsNothing);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    },
  );
}

ContentCatalog _draftCatalog() {
  final source = File('content/drafts/lesson_01.json').readAsStringSync();
  return ContentCatalog.fromJson(jsonDecode(source));
}

Future<void> _waitForGlossary(WidgetTester tester) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (find.byType(SearchBar).evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  fail('Glossary did not finish loading');
}

bool _navEnabled(WidgetTester tester, String key) {
  final button = tester.widget<TextButton>(find.byKey(ValueKey(key)));
  return button.onPressed != null;
}
