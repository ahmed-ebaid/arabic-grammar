// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'إعراب';

  @override
  String get alfiyyaTitle => 'أبيات من ألفية ابن مالك';

  @override
  String get alfiyyaGlossaryTitle => 'معجم الألفية';

  @override
  String get alfiyyaGlossaryDescription =>
      'ألفاظ وتعبيرات من الأبيات المختارة.';

  @override
  String get alfiyyaOpen => 'اقرأ أبياتًا من الألفية';

  @override
  String get alfiyyaOptional =>
      'قراءة اختيارية غير مُقيَّمة؛ لا تؤثر في درجتك أو فتح الدرس التالي.';

  @override
  String get alfiyyaVerseLabel => 'من الألفية';

  @override
  String get alfiyyaExample => 'مثال يربط البيت بالدرس';

  @override
  String get alfiyyaMoreDetails => 'للتوسع';

  @override
  String get alfiyyaSource => 'المصدر: ابن مالك، ألفية ابن مالك.';

  @override
  String get grammarStateRaf => 'الرفع';

  @override
  String get grammarStateNasb => 'النصب';

  @override
  String get grammarStateJarr => 'الجر';

  @override
  String get grammarStateJazm => 'الجزم';

  @override
  String get grammarStateIndeclinable => 'مبني';

  @override
  String get homeTab => 'الرئيسية';

  @override
  String get lessonsTab => 'الدروس';

  @override
  String get practiceTab => 'التدريب';

  @override
  String get progressTab => 'التقدم';

  @override
  String get welcomeTitle => 'تعلَّم لماذا تتغيَّر أواخر الكلمات';

  @override
  String get welcomeBody =>
      'ابنِ أساسًا نحويًّا يساعدك على قراءة العربية قراءة صحيحة، حتى عندما لا تُكتب الحركات.';

  @override
  String get exampleLabel => 'نظرة أولى';

  @override
  String get exampleSentence => 'الطَّالِبُ مُجْتَهِدٌ';

  @override
  String get exampleExplanation =>
      'انتهت الكلمتان بالضمة لأن هذه جملة اسمية بسيطة.';

  @override
  String get startLearning => 'ابدأ التعلُّم';

  @override
  String get pathContinueTitle => 'تابع مسارك';

  @override
  String get pathCompleteTitle => 'أتممت محطة من المسار';

  @override
  String pathMastery(String percent) {
    return 'إتقان بنسبة $percent٪';
  }

  @override
  String get pathContinueAction => 'تابع الدرس';

  @override
  String get moduleTitle => 'أساسيات المبتدئين';

  @override
  String get moduleSubtitle => '٥٨ درسًا إرشاديًّا';

  @override
  String get comingSoon => 'سيُضاف محتوى المنهج في المرحلة التالية.';

  @override
  String lessonNumber(String number) {
    return 'الدرس $number';
  }

  @override
  String estimatedMinutes(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String estimatedMinutesPlural(String minutes) {
    return '$minutes دقائق';
  }

  @override
  String get objectivesTitle => 'ماذا ستتعلَّم؟';

  @override
  String get mindMapTitle => 'خريطة ذهنية';

  @override
  String get mindMapIntro =>
      'راجِعْ كيف تترابط أفكار الدرس قبل أن تبدأ التمارين.';

  @override
  String get vocalizedLabel => 'بالحركات';

  @override
  String get unvocalizedLabel => 'دون حركات';

  @override
  String get wordAnalysisTitle => 'تحليل الكلمات';

  @override
  String get roleLabel => 'الوظيفة';

  @override
  String get stateLabel => 'الحالة';

  @override
  String get signLabel => 'العلامة';

  @override
  String get endingLabel => 'حركة الآخر';

  @override
  String get reasonLabel => 'السبب';

  @override
  String get lessonPracticeTitle => 'جرِّب';

  @override
  String get contentLoadError => 'تعذَّر تحميل الدرس.';

  @override
  String get continueLabel => 'تابع';

  @override
  String get checkAnswer => 'تحقَّق من الإجابة';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get quickCheckTitle => 'تحقُّق سريع';

  @override
  String get learningModeSimpleQuestionTitle => 'اختر إجابة';

  @override
  String get learningModeDetailedQuestionTitle => 'تحقَّق من القاعدة';

  @override
  String get learningModeAdultQuestionTitle => 'طبِّق القاعدة';

  @override
  String get learningModeDetailedQuestionHint =>
      'حدِّد وظيفة الكلمة وحركتها قبل أن تختار.';

  @override
  String get learningModeAdultQuestionHint =>
      'استخدم النحو وبنية الكلمة والسياق لتبرير القراءة الأرجح.';

  @override
  String get chooseTopicPrompt => 'أيُّ كلمة هي المبتدأ؟';

  @override
  String get correctAnswerTitle => 'أحسنت!';

  @override
  String get correctAnswerCelebration => 'أصبت! واصل التقدّم.';

  @override
  String get incorrectAnswerTitle => 'ليس بعد';

  @override
  String get exploreWordsTitle => 'استكشف الجملة';

  @override
  String get exploreWordsBody =>
      'اضغط على كل كلمة لترى وظيفتها وحالتها وعلامتها وحركة آخرها وسبب إعرابها.';

  @override
  String get lessonCompleteTitle => 'أتممت الدرس!';

  @override
  String get lessonCompleteBody =>
      'لاحظتَ كيف يمكن لحركة آخر الكلمة أن تدل على وظيفتها في الجملة.';

  @override
  String get restartLesson => 'تدرَّب مرة أخرى';

  @override
  String get returnToLessons => 'العودة إلى الدروس';

  @override
  String get previousStep => 'السابق';

  @override
  String get nextStep => 'التالي';

  @override
  String get nextStepLocked => 'أجب عن هذا السؤال للمتابعة';

  @override
  String stepProgress(String current, String total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get practiceTitle => 'التدريب';

  @override
  String get practiceSubtitle => 'ستُفتح التدريبات مع كل درس.';

  @override
  String get practiceFamilySubtitle =>
      'قوِّ مهارتك النحوية، واجمع النجوم، وافتح الشارات سؤالًا بعد سؤال.';

  @override
  String get practiceDailyGoalTitle => 'هدف اليوم';

  @override
  String practiceDailyGoalProgress(String current, String goal) {
    return '$current من $goal أسئلة';
  }

  @override
  String get practiceMixedTitle => 'مراجعة متنوعة';

  @override
  String get practiceMixedBody =>
      'راجع أسئلة متنوعة من الدروس التي فتحتها أو بدأت بها.';

  @override
  String get practiceWeakAreasTitle => 'تقوية مواطن الضعف';

  @override
  String get practiceWeakAreasBody =>
      'ابدأ بمراجعات اليوم، ثم بالدروس التي يقل إتقانها عن ٧٠٪ وبأنواع الأسئلة التي أخطأت فيها سابقًا.';

  @override
  String get practiceRewardsTitle => 'شاراتك';

  @override
  String get practiceBadgeFirstSteps => 'الخطوات الأولى';

  @override
  String get practiceBadgePerfect => 'عشرة كاملة';

  @override
  String get practiceBadgeHabit => 'عادة التدريب';

  @override
  String get practiceBadgeGrammarStar => 'نجم النحو';

  @override
  String get practiceCompleteTitle => 'أتممت التدريب!';

  @override
  String practiceScore(String correct, String total) {
    return '$correct إجابات صحيحة من $total';
  }

  @override
  String practiceStarsEarned(String stars) {
    return 'حصلت على $stars نجوم';
  }

  @override
  String get practiceAgain => 'تدرّب مرة أخرى';

  @override
  String get practiceExit => 'العودة إلى التدريبات';

  @override
  String get practiceExitConfirmTitle => 'الخروج من التدريب؟';

  @override
  String get practiceExitConfirmBody =>
      'لن يُحتسب هذا التدريب ضمن التدريبات المكتملة، وستبقى مراجعات إجاباتك المسجّلة.';

  @override
  String get practiceExitConfirm => 'الخروج';

  @override
  String get practiceExitCancel => 'متابعة التدريب';

  @override
  String get progressTitle => 'تقدُّمك';

  @override
  String get progressSubtitle => 'سيبقى تقدُّمك التعليمي على هذا الجهاز.';

  @override
  String progressCurriculumSummary(String mastered, String total) {
    return 'أتقنت $mastered درسًا من أصل $total';
  }

  @override
  String get progressLessonsStarted => 'الدروس التي بدأتها';

  @override
  String get progressPracticeStars => 'نجوم التدريب';

  @override
  String get progressDailyGoal => 'هدف اليوم';

  @override
  String get progressPracticeAccuracy => 'دقة التدريب';

  @override
  String get progressStreak => 'سلسلة الأيام';

  @override
  String get progressTotalXp => 'مجموع نقاط الخبرة';

  @override
  String get progressLevelsTitle => 'التقدّم حسب المستوى';

  @override
  String progressAverageMastery(String percent) {
    return 'متوسط الإتقان: $percent٪';
  }

  @override
  String progressNextLesson(String lesson) {
    return 'التالي: $lesson';
  }

  @override
  String get aboutTitle => 'عن التطبيق وشكر المساهمين';

  @override
  String get aboutAppVersionTitle => 'إصدار التطبيق';

  @override
  String aboutAppVersion(String version) {
    return '$version';
  }

  @override
  String get aboutAppVersionError => 'تعذّر تحميل إصدار التطبيق.';

  @override
  String get androidReviewerAccessEnabled =>
      'تم تفعيل وصول المراجع على هذا الجهاز.';

  @override
  String get aboutPurposeTitle => 'هدفنا';

  @override
  String get aboutPurposeBody =>
      'يعلّم تطبيق «إعراب» المتعلّم كيف يستدلّ بالنحو وبنية الكلمة والسياق على حركة آخرها. وتنتقل الدروس تدريجيًّا من الأمثلة إلى القراءة المستقلة دون حركات.';

  @override
  String get aboutCompanyTitle => 'تطوير ونشر Ebaid LLC';

  @override
  String get aboutCompanyBody =>
      'تطوّر Ebaid LLC تقنيات تعليمية عملية تجعل التعلّم المنظّم أيسر وصولًا. وقد أنشأت الشركة تطبيق «إعراب» وتنشره، بما في ذلك برمجياته الأصلية وشروح دروسه وأمثلته وترجماته وتعليقاته وتمارينه.';

  @override
  String get aboutResourcesTitle => 'المصادر ونسب الفضل';

  @override
  String get aboutResourceTitleLabel => 'المرجع';

  @override
  String get aboutResourceAuthorLabel => 'المؤلف';

  @override
  String get aboutResourceCitationLabel => 'بيان المصدر';

  @override
  String get aboutReviewersTitle => 'المعلّمون المراجعون';

  @override
  String get aboutReviewerName => 'د. شريف محمد الصادق';

  @override
  String get aboutReviewerCredentials =>
      'مدرس اللغويات بكلية الدراسات الإسلامية والعربية للبنين بالقاهرة جامعة الأزهر';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get close => 'إغلاق';

  @override
  String get restorePurchases => 'استعادة الاشتراكات';

  @override
  String get restorePurchasesChecking => 'جارٍ التحقق من المشتريات السابقة…';

  @override
  String get restorePurchasesSuccess => 'تمت استعادة الاشتراك.';

  @override
  String get restorePurchasesNoneFound =>
      'لم نعثر على اشتراك نشط لهذا الحساب في المتجر.';

  @override
  String get restorePurchasesUnavailable => 'استعادة الاشتراكات غير مهيأة بعد.';

  @override
  String get restorePurchasesError =>
      'تعذرت استعادة الاشتراك. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get plusTitle => 'إعراب بلس';

  @override
  String get plusDescription =>
      'واصل رحلتك في النحو بدراسة المستويات المتقدمة.';

  @override
  String get plusProgressiveUnlockNotice =>
      'يفتح اشتراك «إعراب بلس» المستوى الثاني وما بعده، وتُفتح الدروس بالتدريج عند إتقان كل درس سابق بنسبة ٧٠٪.';

  @override
  String get plusBenefitLessons => 'افتح دروس المستوى الثاني وما بعده.';

  @override
  String get plusBenefitPractice => 'تدرّب على موضوعات نحوية متنوعة.';

  @override
  String get plusBenefitExplanations => 'استفد من الشروح والأمثلة الموسّعة.';

  @override
  String get plusLevelNotice => 'يتطلب هذا المستوى اشتراك إعراب بلس.';

  @override
  String get plusRequired => 'اشترك في إعراب بلس لفتح هذا المستوى.';

  @override
  String get plusMonthly => 'اشتراك شهري';

  @override
  String get plusAnnual => 'اشتراك سنوي';

  @override
  String get plusPerMonth => 'يُجدَّد كل شهر';

  @override
  String get plusPerYear => 'يُجدَّد كل سنة';

  @override
  String get plusPurchaseAction => 'اشترك الآن';

  @override
  String get plusPurchaseSuccess => 'تم تفعيل إعراب بلس.';

  @override
  String get plusPurchaseCancelled => 'أُلغيت عملية الشراء.';

  @override
  String get plusPurchaseChecking => 'جارٍ التحقق من الاشتراك…';

  @override
  String get plusPurchaseError => 'تعذر إتمام الاشتراك. حاول مجددًا.';

  @override
  String get plusNotConfigured => 'الاشتراكات غير متاحة حاليًّا. حاول لاحقًا.';

  @override
  String get plusOfferingUnavailable => 'لا توجد باقات اشتراك متاحة حاليًّا.';

  @override
  String get plusOfferingError => 'تعذر تحميل باقات الاشتراك.';

  @override
  String get plusRenewalDisclosure =>
      'تُحصّل قيمة الاشتراك عبر متجر التطبيقات، ويتجدد تلقائيًّا ما لم يُلغَ من إعدادات اشتراكات المتجر قبل موعد التجديد.';

  @override
  String get plusPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get plusTermsOfUse => 'شروط الاستخدام';

  @override
  String get plusConfigurationError =>
      'تعذر إعداد الاشتراكات. حاول مجددًا لاحقًا.';

  @override
  String get plusExternalLinkError => 'تعذر فتح هذه الصفحة. حاول مجددًا.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get more => 'المزيد';

  @override
  String get glossaryTitle => 'معجم النحو';

  @override
  String get glossaryExampleLabel => 'مثال';

  @override
  String get glossarySearchHint =>
      'ابحث بالعربية أو الإنجليزية أو النقل الصوتي';

  @override
  String get glossaryNoResults => 'لا توجد مصطلحات نحوية مطابقة.';

  @override
  String glossaryLessonLinks(String count) {
    return 'مرتبط بـ $count دروس';
  }

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get bookmarksTitle => 'العناصر المحفوظة';

  @override
  String get bookmarksEmpty =>
      'احفظ درسًا أو مثالًا محللًا أو مصطلحًا لتجده هنا.';

  @override
  String get bookmarkedLessons => 'الدروس المحفوظة';

  @override
  String get bookmarkedExamples => 'الأمثلة المحفوظة';

  @override
  String get bookmarkedTerms => 'مصطلحات المعجم المحفوظة';

  @override
  String get addBookmark => 'حفظ';

  @override
  String get removeBookmark => 'إزالة من المحفوظات';

  @override
  String get listen => 'استمع';

  @override
  String get textSizeTitle => 'حجم النص';

  @override
  String get textSizeBody =>
      'اختر حجمًا مريحًا للقراءة. يسري هذا الإعداد على التطبيق كله.';

  @override
  String get textSizeSmall => 'صغير';

  @override
  String get textSizeDefault => 'افتراضي';

  @override
  String get textSizeLarge => 'كبير';

  @override
  String get textSizeLargest => 'الأكبر';

  @override
  String get learningModeTitle => 'أسلوب التعلّم';

  @override
  String get learningModeBody => 'اختر مقدار الشرح الذي تريده في الدروس.';

  @override
  String get learningModeSimple => 'مبسّط';

  @override
  String get learningModeDetailed => 'مفصّل';

  @override
  String get learningModeAdult => 'للكبار';

  @override
  String get learnerProfileTitle => 'نوع المتعلّم';

  @override
  String get learnerProfileBody =>
      'يساعدنا ذلك على تهيئة سرعة المسار وطريقة التشجيع المناسبة لتعلّمك.';

  @override
  String get learnerProfileYoung => 'متعلّم صغير';

  @override
  String get learnerProfileYoungSubtitle =>
      'خطوات مبسّطة وألوان مبهجة وتشجيع مستمر';

  @override
  String get learnerProfileGeneral => 'متعلّم عام';

  @override
  String get learnerProfileGeneralSubtitle =>
      'شروح نحوية أوفى وتطبيق مباشر للقواعد';

  @override
  String get comingSoonShort => 'قريبًا';

  @override
  String get learnerProfileChange => 'تغيير نوع المتعلّم';

  @override
  String get youngLearnerBanner => 'رحلة ممتعة خطوة بخطوة';

  @override
  String get youngLearnerQuestionHint =>
      'اقرأ المثال بهدوء ثم اختر الإجابة الصحيحة.';

  @override
  String get learningIllustrationLabel => 'بطاقة مبهجة لتعلّم العربية';

  @override
  String get celebrationIllustrationLabel => 'احتفال ملوّن بإنجاز نحوي';

  @override
  String homeStreakDays(String days) {
    return 'سلسلة $days يوم';
  }

  @override
  String homeTotalXp(String xp) {
    return '$xp نقطة خبرة';
  }

  @override
  String streakMilestoneTitle(String days) {
    return 'سلسلة $days يوم!';
  }

  @override
  String get streakMilestoneBody => 'واصل التقدّم. عُد غدًا لتطيل السلسلة.';

  @override
  String get perfectScoreMilestoneTitle => 'نتيجة كاملة!';

  @override
  String get perfectScoreMilestoneBody => 'أجبت عن كل الأسئلة إجابة صحيحة.';

  @override
  String practiceXpEarned(String xp) {
    return '+$xp نقطة خبرة';
  }

  @override
  String lessonUnlockRequirement(String percent) {
    return 'أتقن $percent من كل درس لفتح الدرس التالي.';
  }

  @override
  String get lessonLockedPrevious => 'مغلق حتى إتقان الدرس السابق';

  @override
  String lessonMastery(String percent) {
    return 'الإتقان: $percent';
  }

  @override
  String get lessonPracticeAgain => 'تدرَّب مرة أخرى';

  @override
  String get lessonUpdated => 'محدَّث';

  @override
  String get lessonUpdatedMessage =>
      'تجد في هذا الدرس محتوى محدَّثًا. استكشفه من جديد.';

  @override
  String lessonRetryBody(String percent) {
    return 'تحتاج إلى $percent لفتح الدرس التالي. الأخطاء جزء من التعلُّم، والمحاولة الجديدة بلا عقوبة.';
  }

  @override
  String get courseCompleteTitle => 'أتممت المنهج، أحسنت!';

  @override
  String get courseCompleteBody =>
      'خطوة مهمة في رحلتك مع العربية. واصل المراجعة لتثبيت ما تعلّمت.';

  @override
  String courseCompleteSummary(String count, String mastery) {
    return 'الدروس المكتملة: $count\nمتوسط الإتقان: $mastery';
  }

  @override
  String get courseReviewAction => 'راجع ما تعلّمت';

  @override
  String get rateAppTitle => 'قيّم التطبيق';

  @override
  String get rateAppSubtitle =>
      'هل تستمتع بتطبيق «إعراب»؟ شاركنا تقييمك ليساعد الآخرين على اكتشافه.';

  @override
  String get rateAppUnavailable =>
      'تعذّر فتح نافذة التقييم الآن. حاول مجددًا لاحقًا.';
}
