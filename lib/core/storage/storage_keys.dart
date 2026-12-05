abstract final class StorageKeys {
  static const settingsBox = 'settings';
  static const progressBox = 'progress';
  static const locale = 'locale';
  static const textScale = 'accessibility.textScale';
  static const learningMode = 'learning.mode';
  static const learnerProfile = 'learner.profile';
  static const androidReviewerAccess = 'android.reviewerAccess';
  static const bookmarkPrefix = 'bookmark.';
  static const reviewPrefix = 'review.';

  static String lessonStep(String lessonId) => 'lesson.$lessonId.step';
  static String lessonCompleted(String lessonId) =>
      'lesson.$lessonId.completed';

  static String lessonMastery(String lessonId) => 'lesson.$lessonId.mastery';

  static String lessonAttempts(String lessonId) => 'lesson.$lessonId.attempts';

  static String lessonStructure(String lessonId) =>
      'lesson.$lessonId.structure';

  static String lessonExerciseBank(String lessonId) =>
      'lesson.$lessonId.exerciseBank';

  static String lessonAttemptFinished(String lessonId) =>
      'lesson.$lessonId.attemptFinished';

  static const lessonUpdatesInitialized = 'lessonUpdates.initialized';
  static String lessonContentRevision(String lessonId) =>
      'lesson.$lessonId.contentRevision';

  static String lessonAnswer(String lessonId, String exerciseId) =>
      'lesson.$lessonId.answer.$exerciseId';

  static String lessonSolved(String lessonId, String exerciseId) =>
      'lesson.$lessonId.solved.$exerciseId';

  static const practiceTotalAnswered = 'practice.totalAnswered';
  static const practiceTotalCorrect = 'practice.totalCorrect';
  static const practiceSessionsCompleted = 'practice.sessionsCompleted';
  static const practiceBestScore = 'practice.bestScore';
  static const practiceTotalStars = 'practice.totalStars';
  static const practiceDailyDate = 'practice.dailyDate';
  static const practiceDailyAnswered = 'practice.dailyAnswered';
  static const streakCount = 'streak.count';
  static const streakDate = 'streak.date';
  static const totalXp = 'xp.total';
  static const lastActiveLessonId = 'lesson.lastActiveId';
  static const reviewPromptLearningDays = 'review_prompt_learning_days';
  static const reviewPromptLastAttempt = 'review_prompt_last_attempt';

  static String bookmark(String type, String id) => '$bookmarkPrefix$type.$id';

  static String reviewStage(String lessonId, String exerciseId) =>
      '$reviewPrefix$lessonId.$exerciseId.stage';

  static String reviewDue(String lessonId, String exerciseId) =>
      '$reviewPrefix$lessonId.$exerciseId.due';
}
