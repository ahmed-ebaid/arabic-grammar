import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/config/app_environment.dart';
import 'core/content/content_repository.dart';
import 'core/localization/locale_controller.dart';
import 'core/progress/lesson_progress_controller.dart';
import 'core/storage/storage_keys.dart';
import 'core/subscriptions/subscription_controller.dart';
import 'core/user/user_data_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox<dynamic>(StorageKeys.settingsBox);
  final progressBox = await Hive.openBox<dynamic>(StorageKeys.progressBox);
  final contentCatalog = await const ContentRepository().load();
  final subscriptionController =
      await SubscriptionController.configureFromEnvironment(
        settingsBox: settingsBox,
      );
  final progressController = LessonProgressController(progressBox);
  await progressController.initializeLessonUpdates(contentCatalog.lessons);

  runApp(
    ArabicGrammarApp(
      environment: AppEnvironment.fromDefines(),
      localeController: LocaleController(settingsBox),
      lessonProgressController: progressController,
      userDataController: UserDataController(settingsBox),
      subscriptionController: subscriptionController,
      contentCatalog: contentCatalog,
    ),
  );
}
