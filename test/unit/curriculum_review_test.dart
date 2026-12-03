import 'dart:io';

import 'package:arabic_grammar/core/content/content_decoder.dart';
import 'package:arabic_grammar/core/content/content_repository.dart';
import 'package:arabic_grammar/core/models/content_models.dart';
import 'package:arabic_grammar/features/lessons/alfiyya_glossary.dart';
import 'package:arabic_grammar/features/lessons/alfiyya_readings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = ContentDecoder.decode(
    File('content/drafts/lesson_01.json').readAsStringSync(),
  );
  Lesson lesson(int number) => catalog.lessons[number - 1];

  test('diptote lesson explains the sign and correct governing word', () {
    final diptote = lesson(59);
    final introduction = diptote.sections.singleWhere(
      (section) => section.id == 'what-diptote-means',
    );
    expect(introduction.body.ar, contains('جَاءَ أَحْمَدُ'));
    final forms = diptote.sections.singleWhere(
      (section) => section.id == 'recognize-common-forms',
    );
    expect(forms.body.ar, contains('العَلَمية ووزن الفعل'));
    expect(forms.body.en, contains('alif followed by two letters'));
    expect(forms.examples, hasLength(6));
    final variedExamples = forms.examples
        .where((example) => example.tokens.single.text != 'مساجد')
        .toList();
    expect(
      variedExamples.map((example) => example.tokens.single.text),
      containsAll(['إبراهيم', 'فاطمة', 'أحمر', 'عطشان', 'مصابيح']),
    );
    for (final example in variedExamples) {
      expect(example.tokens.single.grammarState, GrammarState.jarr);
      expect(
        example.tokens.single.grammaticalSign.ar,
        'الفتحة نيابة عن الكسرة',
        reason: example.id,
      );
    }
    expect(diptote.review.contentVersion, '0.1.2');
    expect(diptote.review.status, ReviewStatus.pendingReview);
    final question = diptote.exercises.singleWhere(
      (exercise) => exercise.id == 'lesson-59-ending-07',
    );
    expect(question.prompt.ar, contains('إلى أحمد'));
    expect(
      question.options.singleWhere((option) => option.isCorrect).label.ar,
      'أَحْمَدَ',
    );
    expect(
      question.options.singleWhere((option) => option.isCorrect).feedback.ar,
      contains('«إلى»'),
    );
    final brokenPlural = lesson(
      10,
    ).sections.singleWhere((section) => section.id == 'broken-plural');
    expect(brokenPlural.body.ar, contains('ممنوع من الصرف'));
    expect(brokenPlural.body.en, contains('fatha in jarr'));
  });

  test('clarifications distinguish case, subject and building signs', () {
    final signs = lesson(
      1,
    ).sections.singleWhere((section) => section.id == 'states-and-signs');
    expect(signs.body.ar, contains('مقدَّرة'));
    final past = lesson(
      4,
    ).sections.singleWhere((section) => section.id == 'verbal-or-nominal');
    expect(past.body.ar, contains('كتبْتُ'));
    expect(past.body.en, contains('building sign can differ'));
    final implied = lesson(
      17,
    ).sections.singleWhere((section) => section.id == 'implied-doer');
    expect(implied.body.ar, contains('كتبَ الدرسَ الطالبُ'));
    expect(implied.body.ar, contains('ضمير متصل'));
    final hal = lesson(
      30,
    ).sections.singleWhere((section) => section.id == 'hal-intro');
    expect(hal.body.ar, contains('مفعول به وصاحب الحال'));
    expect(hal.body.en, contains('the object'));
    final firstClause = lesson(41).mindMap!.branches.singleWhere(
      (branch) => branch.label.en == 'First clause',
    );
    expect(firstClause.detail!.ar, contains('«المدارسُ» فاعل'));
    expect(firstClause.detail!.ar, contains('«العامَ» مفعول به'));
  });

  test('pause feedback pronounces the consonant without a following vowel', () {
    final pause = lesson(48);
    for (final bank in [pause.exercises, pause.repeatExercises]) {
      final relevant = bank.where(
        (exercise) =>
            exercise.id.endsWith('expanded-06') ||
            exercise.id.endsWith('expanded-08'),
      );
      expect(relevant, hasLength(2));
      for (final exercise in relevant) {
        for (final option in exercise.options) {
          expect(
            option.feedback.en,
            matches(RegExp(r'(without a|with no) following vowel')),
          );
          expect(option.feedback.en, isNot(contains('silent')));
        }
      }
    }
    final reading = alfiyyaReadings['lesson_50']!.singleWhere(
      (item) => item.lessonId == 'lesson_48',
    );
    expect(
      reading.details!.en,
      contains(previewUnreviewedContent ? 'no following vowel' : 'silent ha'),
    );
  });

  test('Alfiyya glossary entries refer to the displayed verses', () {
    final readings = alfiyyaReadings.values.expand((items) => items);
    expect(
      alfiyyaGlossary.map((entry) => entry.word).toSet(),
      hasLength(alfiyyaGlossary.length),
    );
    for (final entry in alfiyyaGlossary) {
      expect(entry.meaning.ar, isNotEmpty);
      expect(entry.meaning.en, isNotEmpty);
      expect(
        readings.any(
          (reading) =>
              reading.lessonId == entry.lessonId &&
              reading.verse.contains(entry.excerpt),
        ),
        isTrue,
        reason: entry.word,
      );
    }
  });

  test('English prompts follow revised Arabic examples without extra cues', () {
    Exercise exercise(String id) => catalog.lessons
        .expand((lesson) => [...lesson.exercises, ...lesson.repeatExercises])
        .singleWhere((exercise) => exercise.id == id);
    final pauseQuestion = exercise('lesson-48-state-02').prompt;
    expect(pauseQuestion.en, contains('طالب مجتهد في الفصل'));
    expect(pauseQuestion.ar, contains('طالب مجتهد في الفصل'));
    final subjectQuestion = exercise('lesson-39-repeat-read-04').prompt;
    expect(subjectQuestion.en, contains('كلمت سلمى ليلى'));
    expect(subjectQuestion.ar, contains('كلمت سلمى ليلى'));
    final restrictionQuestion = exercise('lesson-49-repeat-state-01').prompt;
    expect(restrictionQuestion.en, contains('إنما العدل أساس الملك'));
    expect(restrictionQuestion.ar, contains('إنما العدل أساس الملك'));
    expect(exercise('lesson-21-recognize-01').prompt.en, isNot(contains('أن')));
    expect(exercise('lesson-24-read-03').prompt.en, isNot(contains('تتأخروا')));
    final prohibition = exercise('lesson-24-repeat-read-03-pedreview1').prompt;
    expect(prohibition.en, contains('لا ... بالنار'));
    expect(prohibition.ar, contains('لا ... بالنار'));
  });

  test('dual reading asks for the ending without displaying it', () {
    final exercise = lesson(
      10,
    ).exercises.singleWhere((exercise) => exercise.id == 'lesson-10-read-01');
    expect(exercise.prompt.ar, contains('المهندس...'));
    expect(exercise.prompt.ar, isNot(contains('مهندسَيْنِ')));
    expect(exercise.prompt.en, contains('exactly two'));
    expect(
      exercise.options.singleWhere((option) => option.isCorrect).id,
      'dual-nasb',
    );
  });

  test(
    'revised questions include their own sentence or verse in both locales',
    () {
      const contexts = {
        'lesson-01-state-02': 'الطالب مجتهد',
        'lesson-03-repeat-ending-04': 'الجو بارد',
        'lesson-07-object-03': 'أكل الولد التفاحة',
        'lesson-13-state-03': 'هذا الكتاب جديد',
        'lesson-15-state-02': 'هذه مدرسة كبيرة',
        'lesson-15-repeat-state-02': 'هذا بيت جميل',
        'lesson-30-role-03': 'دخل الطالب ضاحكا',
        'lesson-30-repeat-role-03': 'خرج الرجل مسرعا',
        'lesson-37-state-02': 'قرأت عنوان مقالة الجريدة',
        'lesson-37-repeat-state-02': 'سمعت خبر نجاح الفريق',
        'lesson-40-rule-03': 'أعلنت الجامعة أنّ الطلاب الذين نجحوا سيكافأون',
        'lesson-40-repeat-rule-03':
            'قالت الوزارة إنّ العمال الذين اجتهدوا سيكرمون',
        'lesson-43-repeat-state-02': 'من الذي في مكتبه؟',
        'lesson-45-repeat-state-03': 'ما فاز إلا الصابر',
        'lesson-51-state-02': 'كلامنا لفظ مفيد كاستقم',
        'lesson-51-rule-03': 'كلامنا لفظ مفيد كاستقم',
        'lesson-51-repeat-state-02': 'كلامنا لفظ مفيد كاستقم',
        'lesson-51-repeat-rule-03': 'كلامنا لفظ مفيد كاستقم',
        'lesson-52-recognize-01': 'بالجر والتنوين والندا وأل',
        'lesson-52-state-02': 'بالجر والتنوين والندا وأل',
        'lesson-52-role-03': 'بالجر والتنوين والندا وأل',
        'lesson-52-repeat-recognize-01': 'بالجر والتنوين والندا وأل',
        'lesson-52-repeat-state-02': 'بالجر والتنوين والندا وأل',
        'lesson-52-repeat-role-03': 'بالجر والتنوين والندا وأل',
        'lesson-53-recognize-01': 'بتا فعلت وأتت ويا افعلي',
        'lesson-53-role-02': 'بتا فعلت وأتت ويا افعلي',
        'lesson-53-state-03': 'بتا فعلت وأتت ويا افعلي',
        'lesson-53-repeat-recognize-01': 'بتا فعلت وأتت ويا افعلي',
        'lesson-53-repeat-role-02': 'بتا فعلت وأتت ويا افعلي',
        'lesson-53-repeat-state-03': 'بتا فعلت وأتت ويا افعلي',
        'lesson-54-state-03': 'واسم وفعل ثم حرف الكلم',
        'lesson-54-repeat-state-03': 'واسم وفعل ثم حرف الكلم',
        'lesson-55-role-01': 'نكرة قابل أل مؤثرا',
        'lesson-55-state-02': 'نكرة قابل أل مؤثرا',
        'lesson-55-rule-03': 'نكرة قابل أل مؤثرا',
        'lesson-55-repeat-role-01': 'نكرة قابل أل مؤثرا',
        'lesson-55-repeat-state-02': 'نكرة قابل أل مؤثرا',
        'lesson-55-repeat-rule-03': 'نكرة قابل أل مؤثرا',
        'lesson-56-repeat-role-01': 'مبتدأ زيد وعاذر خبر',
        'lesson-56-repeat-role-03-v2': 'مبتدأ زيد وعاذر خبر',
        'lesson-57-state-04': 'بتا فعلت وأتت ويا افعلي',
        'lesson-57-repeat-state-04': 'بتا فعلت وأتت ويا افعلي',
        'lesson-58-rule-04': 'كلامنا لفظ مفيد',
      };
      final exercises = {
        for (final item in catalog.lessons)
          for (final exercise in [...item.exercises, ...item.repeatExercises])
            exercise.id: exercise,
      };
      for (final entry in contexts.entries) {
        final prompt = exercises[entry.key]!.prompt;
        expect(prompt.ar, contains(entry.value), reason: entry.key);
        expect(prompt.en, contains(entry.value), reason: entry.key);
      }
    },
  );

  test('clarifies passive readings and corrects misleading answer wording', () {
    Exercise exercise(String id) => catalog.lessons
        .expand((lesson) => [...lesson.exercises, ...lesson.repeatExercises])
        .singleWhere((exercise) => exercise.id == id);
    for (final (id, verb) in [
      ('lesson-35-role-02', 'كُتِبَ'),
      ('lesson-35-state-03', 'كُتِبَ'),
      ('lesson-35-read-04', 'نُشِرَ'),
      ('lesson-35-repeat-role-02', 'فُتِحَ'),
      ('lesson-35-repeat-state-03', 'فُتِحَ'),
      ('lesson-35-repeat-read-04', 'بُنِيَ'),
    ]) {
      expect(exercise(id).prompt.ar, contains(verb));
      expect(exercise(id).prompt.en, contains(verb));
    }
    final particle = exercise('lesson-54-repeat-recognize-01');
    final answer = particle.options.singleWhere((option) => option.isCorrect);
    expect(answer.label.ar, contains('عدم قبول'));
    expect(answer.label.en, contains('neither'));
    expect(exercise('lesson-54-read-04').prompt.ar, contains('القسم'));
    expect(exercise('lesson-56-role-01').prompt.en, isNot(contains('second')));
    final nominal = exercise('lesson-58-rule-04');
    expect(
      nominal.options.singleWhere((option) => option.isCorrect).label.ar,
      contains('في هذين المثالين'),
    );
  });

  test('Alfiyya readings cover each level-ending lesson', () {
    expect(
      alfiyyaReadings.keys.toSet(),
      catalog.levels.map((level) => level.lessonIds.last).toSet(),
    );
    for (final entry in alfiyyaReadings.entries) {
      final readings = entry.value;
      final endLesson = catalog.lessons.singleWhere(
        (lesson) => lesson.id == entry.key,
      );
      expect(readings.length, greaterThanOrEqualTo(5));
      for (final reading in readings) {
        expect(reading.verse, contains('\n'));
        final relatedLesson = catalog.lessons.singleWhere(
          (lesson) => lesson.id == reading.lessonId,
        );
        expect(relatedLesson.order, lessThanOrEqualTo(endLesson.order));
        expect(reading.topic.ar, isNotEmpty);
        expect(reading.topic.en, isNotEmpty);
        expect(reading.explanation.ar, isNotEmpty);
        expect(reading.explanation.en, isNotEmpty);
        expect(reading.example.ar, isNotEmpty);
        expect(reading.example.en, isNotEmpty);
        if (reading.details case final details?) {
          expect(details.ar, isNotEmpty);
          expect(details.en, isNotEmpty);
        }
      }
    }
  });

  test(
    'expanded Alfiyya selections retain context and correct lesson mapping',
    () {
      AlfiyyaReading reading(String ending, String topic) =>
          alfiyyaReadings[ending]!.singleWhere(
            (reading) => reading.topic.ar == topic,
          );

      expect(
        reading('lesson_15', 'أسماء الإشارة').verse,
        contains('بذي وذه تي تا على الأنثى اقتصر'),
      );
      expect(
        reading('lesson_15', 'بناء الضمائر').verse,
        contains('وكل مضمر له البنا يجب'),
      );
      expect(
        reading('lesson_07', 'حروف الجر').details!.ar,
        contains('لغات عربية مخصوصة'),
      );
      expect(
        reading('lesson_24', 'الفعل المتعدي').details!.ar,
        contains('سياق «أعلم وأرى»'),
      );
      expect(
        reading('lesson_33', 'الاستثناء بإلّا').verse,
        contains('إتباع ما اتصل'),
      );
      expect(reading('lesson_41', 'نائب الفاعل').lessonId, 'lesson_35');
      expect(
        reading('lesson_41', 'اسم الفاعل واسم المفعول').lessonId,
        'lesson_36',
      );
      expect(
        reading('lesson_50', 'الأفعال المعتلة').verse,
        isNot(contains('المصطفى')),
      );
      expect(
        reading('lesson_50', 'الوصل والوقف').details!.ar,
        contains('التاء المربوطة'),
      );
      expect(
        reading('lesson_50', 'حذف المبتدأ أو الخبر').details!.ar,
        contains('خبر الكون العام'),
      );
    },
  );

  test('inflection and fixed endings are explained in both lessons', () {
    final first = lesson(1);
    final demonstratives = lesson(13);
    final intro = first.sections.first.body;
    for (final example in ['الطالبُ', 'الطالبَ', 'الطالبِ']) {
      expect(intro.ar, contains(example));
      expect(intro.en, contains(example));
    }
    for (final body in [intro, demonstratives.sections.first.body]) {
      for (final example in ['جاءَ هذا', 'رأيتُ هذا', 'سلّمتُ على هذا']) {
        expect(body.ar, contains(example));
        expect(body.en, contains(example));
      }
      for (final position in ['رفع', 'نصب', 'جر']) {
        expect(body.ar, contains('محل $position'));
      }
      for (final position in ['raf', 'nasb', 'jarr']) {
        expect(body.en, contains(position));
      }
    }
    expect(demonstratives.review.status, ReviewStatus.approved);
    expect(demonstratives.review.reviewer, 'Sherif');
    expect(demonstratives.review.reviewedAt, isNotNull);
    expect(demonstratives.sections.length, greaterThanOrEqualTo(2));
    expect(first.sections, hasLength(3));
  });

  test('mastery prompts do not reveal the case of عدد in the question', () {
    final project = lesson(41);
    final prompts = [...project.exercises, ...project.repeatExercises].where(
      (exercise) =>
          exercise.id == 'lesson-41-state-02' ||
          exercise.id == 'lesson-41-repeat-state-02',
    );
    expect(prompts, hasLength(2));
    for (final exercise in prompts) {
      expect(exercise.prompt.ar, contains('«عدد»'));
      expect(exercise.prompt.ar, isNot(contains('عددَ')));
      expect(exercise.prompt.en, contains('عدد in'));
      expect(
        exercise.options.singleWhere((option) => option.isCorrect).id,
        'nasb',
      );
    }
  });

  test('token display does not repeat letters already in an ending', () {
    const cases = [
      ('الطالب', 'ُ', 'الطالبُ'),
      ('الطالبان', 'َانِ', 'الطالبَانِ'),
      ('مجتهدان', 'َانِ', 'مجتهدَانِ'),
      ('المعلمون', 'ُونَ', 'المعلمُونَ'),
      ('معلموها', 'ُو', 'معلمُوها'),
      ('زاروا', 'وا', 'زاروا'),
      ('موسى', 'ى', 'موسى'),
      ('كتابا', 'ًا', 'كتابًا'),
      ('كتاب', 'ًا', 'كتابًا'),
      ('إن', 'َّ', 'إنَّ'),
    ];
    for (final (text, ending, expected) in cases) {
      final token = GrammarToken(
        text: text,
        start: 0,
        end: text.length,
        role: const LocalizedText(en: 'Topic', ar: 'مبتدأ'),
        grammarState: GrammarState.raf,
        grammaticalSign: const LocalizedText(en: 'Damma', ar: 'الضمة'),
        ending: ending,
        reason: const LocalizedText(en: 'Example', ar: 'مثال'),
      );
      expect(token.displayText, expected, reason: '$text + $ending');
    }
  });

  test('passive analysis preserves the vowels within the verb', () {
    for (final path in [
      'content/drafts/lesson_01.json',
      'assets/content/catalog.json',
    ]) {
      final source = ContentDecoder.decode(File(path).readAsStringSync());
      final example = source.lessons
          .singleWhere((lesson) => lesson.id == 'lesson_35')
          .sections
          .singleWhere((section) => section.id == 'report-was-written')
          .examples
          .single;
      expect(example.tokens.first.displayText, 'كُتِبَ');
      expect(example.tokens.last.displayText, 'أمسِ');
    }
  });

  test(
    'every analysis token preserves its original letters when displayed',
    () {
      final marks = RegExp(r'[\u064B-\u065F\u0670]');
      for (final item in catalog.lessons) {
        for (final section in item.sections) {
          for (final example in section.examples) {
            for (final token in example.tokens) {
              expect(
                token.displayText.replaceAll(marks, ''),
                token.text,
                reason: '${item.id}: ${token.text} + ${token.ending}',
              );
            }
          }
        }
      }
    },
  );

  test('case and ending prompts do not reveal answers with vowel marks', () {
    final marks = RegExp(r'[\u064B-\u065F\u0670]');
    const allowedContext = {
      'lesson-35-state-03': ['كُتِبَ'],
      'lesson-35-repeat-state-03': ['فُتِحَ'],
      'lesson-40-state-01': ['أنّ'],
      'lesson-40-repeat-state-01': ['إنّ'],
      'lesson-41-state-02': ['أنّ'],
      'lesson-41-repeat-state-02': ['إنّ'],
      'lesson-23-state-03-pedreview1': ['عَلَّمَ'],
      'lesson-23-object-08-pedreview1': ['عَلَّمَ'],
      'lesson-26-repeat-state-02-pedreview1': ['لكنَّ'],
    };
    for (final item in catalog.lessons) {
      for (final exercise in [...item.exercises, ...item.repeatExercises]) {
        if (exercise.type != ExerciseType.identifyState &&
            exercise.type != ExerciseType.chooseEnding) {
          continue;
        }
        for (final (language, text) in [
          ('Arabic', exercise.prompt.ar),
          ('English', exercise.prompt.en),
        ]) {
          var question = text;
          for (final context in allowedContext[exercise.id] ?? <String>[]) {
            question = question.replaceAll(context, '');
          }
          expect(
            question,
            isNot(matches(marks)),
            reason: '${item.id}/${exercise.id} $language prompt',
          );
        }
      }
    }

    final predicate = alfiyyaReadings['lesson_41']!.singleWhere(
      (reading) => reading.topic.ar == 'الخبر وأنواعه',
    );
    expect(
      predicate.verse,
      'والخبر الجزء المتم الفائدة\n'
      'كالله بر والأيادي شاهدة\n'
      'ومفردا يأتي ويأتي جملة\n'
      'حاوية معنى الذي سيقت له',
    );
    expect(
      alfiyyaReadings['lesson_33']!
          .singleWhere((reading) => reading.topic.ar == 'العدد والمعدود')
          .verse,
      'ثلاثة بالتاء قل للعشرة\n'
      'في عد ما آحاده مذكرة\n'
      'في الضد جرد والمميز اجرر\n'
      'جمعا بلفظ قلة في الأكثر',
    );
    expect(
      alfiyyaReadings['lesson_24']!
          .singleWhere((reading) => reading.topic.ar == 'الفعل المتعدي')
          .verse,
      'علامة الفعل المعدى أن تصل\n'
      'هاء ضمير غير مصدر به نحو عمل',
    );
  });

  test('case prompts do not reveal answers through written case endings', () {
    const formerCueByExercise = {
      'lesson-10-state-02': ['الطالبان', 'مجتهدان'],
      'lesson-10-repeat-state-02': ['البنتان', 'مجتهدتان'],
      'lesson-19-state-03': ['كتابا'],
      'lesson-19-repeat-state-03': ['قلما'],
      'lesson-25-state-02': ['باردا'],
      'lesson-25-repeat-state-02': ['ناجحا'],
      'lesson-30-state-02': ['ضاحكا'],
      'lesson-30-repeat-state-02': ['مسرعا'],
      'lesson-31-state-02': ['واحدا'],
      'lesson-31-repeat-state-02': ['اثنين'],
      'lesson-33-state-01': ['باردا'],
      'lesson-33-repeat-state-01': ['معتدلا'],
      'lesson-41-repeat-state-01': ['فرعا'],
      'lesson-42-state-03': ['كتابا'],
      'lesson-42-repeat-state-03': ['ما الحالة الإعرابية لكلمة «رسالة»؟'],
      'lesson-42-rule-01': ['كِتَابًا'],
      'lesson-42-repeat-rule-01': ['رِسَالَةً'],
    };
    final exercises = [
      for (final item in catalog.lessons) ...item.exercises,
      for (final item in catalog.lessons) ...item.repeatExercises,
    ];

    for (final exercise in exercises) {
      final formerCues = formerCueByExercise[exercise.id];
      if (formerCues == null) continue;
      for (final cue in formerCues) {
        expect(
          exercise.prompt.ar,
          isNot(contains(cue)),
          reason: '${exercise.id} Arabic prompt',
        );
        expect(
          exercise.prompt.en,
          isNot(contains(cue)),
          reason: '${exercise.id} English prompt',
        );
      }
    }

    for (final id in ['lesson-42-rule-01', 'lesson-42-repeat-rule-01']) {
      final exercise = exercises.singleWhere((item) => item.id == id);
      final answer = exercise.options.singleWhere((option) => option.isCorrect);
      expect(answer.label.ar, contains('مفعول به مقدّم'));
      expect(answer.label.ar, isNot(contains('حركة')));
    }
  });

  test('indefiniteness question tests acceptance of the article', () {
    final exercise = lesson(8).repeatExercises[2];
    expect(exercise.prompt.ar, contains('تنكير'));
    expect(
      exercise.options.singleWhere((o) => o.isCorrect).label.ar,
      'أنها تقبل «الـ»',
    );
    expect(
      exercise.options.singleWhere((o) => o.isCorrect).feedback.ar,
      contains('المؤثرة في التعريف'),
    );
  });

  test('article notation omits hamza in prose but preserves quoted verses', () {
    expect(lesson(8).objectives.first.ar, contains('«الـ»'));
    expect(lesson(12).objectives[1].ar, contains('«الـ»'));
    final bookTokens = lesson(19).sections
        .firstWhere((section) => section.id == 'teacher-gave-book')
        .examples
        .single
        .tokens;
    expect(bookTokens[1].grammaticalSign.ar, contains('«الـ» التعريف'));
    expect(bookTokens[2].grammaticalSign.ar, contains('«الـ» التعريف'));
    expect(bookTokens[1].grammaticalSign.ar, isNot(contains('«أل»')));
    expect(lesson(52).objectives.first.ar, contains('«الـ» التعريف'));
    expect(
      lesson(55).objectives[1].ar,
      'أن تتعرّف على الاختبار الثاني في البيت: وقوع الكلمة موقع ما يقبل «ال» مؤثرة.',
    );
    final indefiniteExercise = lesson(
      55,
    ).exercises.firstWhere((exercise) => exercise.id == 'lesson-55-rule-03');
    expect(
      indefiniteExercise.options.first.label.ar,
      contains('«الـ» المؤثرة'),
    );
    final idafaToken = lesson(57).sections[1].examples.first.tokens.firstWhere(
      (token) => token.text == 'اسم',
    );
    expect(idafaToken.role.ar, contains('«الـ» التعريف'));
    expect(
      lesson(52).sections[1].body.ar,
      contains('«بِالْجَرِّ وَالتَّنْوِينِ وَالنِّدَا وَأَلْ'),
    );
    expect(
      lesson(55).sections[1].examples.single.unvocalized,
      'نكرة قابل أل مؤثرا أو واقع موقع ما قد ذكرا',
    );
    expect(lesson(52).sections[1].examples.single.tokens[3].text, 'أل');
  });

  test('dual formation is distinct from its actual case sign', () {
    final tokens = lesson(10).sections[1].examples.single.tokens;
    expect(tokens.map((t) => t.grammaticalSign.ar), everyElement('الألف'));
    expect(tokens.map((t) => t.grammaticalSign.en), everyElement('Alif'));
    expect(tokens.map((t) => t.displayText), ['الطالبَانِ', 'مجتهدَانِ']);
    expect(lesson(10).sections.first.body.ar, contains('ينصب ويجر بالياء'));
    final dualReading = lesson(
      10,
    ).exercises.singleWhere((exercise) => exercise.id == 'lesson-10-read-01');
    final answer = dualReading.options.singleWhere((o) => o.isCorrect);
    expect(answer.label.ar, 'المهندسَيْنِ');
    expect(answer.feedback.ar, contains('منصوب بالياء'));
    expect(dualReading.options.map((o) => o.label.ar).toSet(), hasLength(3));
  });

  test('level 1 lessons have mind maps and ten-question banks', () {
    for (var order = 1; order <= 7; order++) {
      final item = lesson(order);
      expect(item.mindMap?.branches.length, greaterThanOrEqualTo(3));
      expect(item.exercises, hasLength(10), reason: item.id);
      expect(item.repeatExercises, hasLength(10), reason: item.id);
      for (final bank in [item.exercises, item.repeatExercises]) {
        expect(
          bank.map((exercise) => exercise.type),
          contains(ExerciseType.selectWord),
        );
        expect(
          bank.map((exercise) => exercise.type),
          contains(ExerciseType.placeVowel),
        );
      }
    }
  });

  test('lessons have mind maps and complete exercise banks', () {
    const pendingOrders = {
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      10,
      12,
      16,
      17,
      23,
      25,
      30,
      41,
      44,
      48,
      51,
    };
    for (var order = 1; order <= 58; order++) {
      final item = lesson(order);
      expect(
        item.review.status,
        pendingOrders.contains(order)
            ? ReviewStatus.pendingReview
            : ReviewStatus.approved,
        reason: item.id,
      );
      expect(item.mindMap, isNotNull, reason: item.id);
      expect(
        item.mindMap!.branches.length,
        greaterThanOrEqualTo(2),
        reason: item.id,
      );
      for (final bank in [item.exercises, item.repeatExercises]) {
        expect(bank, hasLength(10), reason: item.id);
        expect(
          bank.any(
            (e) =>
                e.type == ExerciseType.selectWord ||
                e.type == ExerciseType.placeVowel,
          ),
          isTrue,
          reason: '${item.id} needs interactive practice',
        );
      }
    }
  });

  test('number lesson maps every plural type and tests the broken plural', () {
    final number = lesson(10);
    final branches = number.mindMap!.branches.map((b) => b.label.ar).toList();
    expect(
      branches,
      containsAll([
        'المثنى',
        'جمع المذكر السالم',
        'جمع المؤنث السالم',
        'جمع التكسير',
      ]),
    );
    expect(number.sections.map((s) => s.id), contains('broken-plural'));
    expect(number.exercises, hasLength(10));
    expect(number.repeatExercises, hasLength(10));
    final trap = number.exercises.singleWhere(
      (exercise) => exercise.id == 'lesson-10-trap-05',
    );
    expect(trap.options.singleWhere((o) => o.isCorrect).label.ar, 'الأبياتَ');
  });

  test('level 2 lessons have interactive practice', () {
    for (final order in [8, 9, 10]) {
      final item = lesson(order);
      expect(
        item.review.status,
        order == 10 ? ReviewStatus.pendingReview : ReviewStatus.approved,
      );
      expect(item.mindMap!.branches.length, greaterThanOrEqualTo(3));
      for (final bank in [item.exercises, item.repeatExercises]) {
        expect(bank, hasLength(10));
        expect(
          bank.map((exercise) => exercise.type),
          contains(ExerciseType.selectWord),
        );
        expect(
          bank.map((exercise) => exercise.type),
          contains(ExerciseType.placeVowel),
        );
      }
    }
    final name = lesson(
      8,
    ).exercises.singleWhere((exercise) => exercise.id == 'lesson-08-name-06');
    expect(
      name.options.singleWhere((option) => option.isCorrect).label.ar,
      contains('معرفة'),
    );
  });

  test(
    'diptote draft follows idafa in Level 2 without changing release order',
    () {
      final diptote = catalog.lessons.singleWhere(
        (item) => item.id == 'lesson_59',
      );
      final levelTwo = catalog.levels.singleWhere(
        (level) => level.id == 'level_02',
      );

      expect(diptote.order, 59);
      expect(diptote.prerequisites, ['lesson_12']);
      expect(diptote.review.status, ReviewStatus.pendingReview);
      expect(diptote.review.reviewer, isNull);
      expect(diptote.review.reviewedAt, isNull);
      expect(diptote.exercises, hasLength(10));
      expect(diptote.repeatExercises, hasLength(10));
      expect(diptote.mindMap!.branches.length, greaterThanOrEqualTo(3));
      expect(
        diptote.sections.first.body.en,
        contains('not an unchanging word'),
      );
      expect(
        diptote.sections.first.body.ar,
        contains('ليس اسمًا لا يتغير آخره'),
      );
      expect(
        levelTwo.lessonIds.indexOf('lesson_59'),
        levelTwo.lessonIds.indexOf('lesson_12') + 1,
      );

      final jarrExample = diptote.sections.first.examples.first;
      expect(jarrExample.tokens.single.grammarState, GrammarState.jarr);
      expect(
        jarrExample.tokens.single.grammaticalSign.en,
        'Fatha in place of kasra',
      );
    },
  );

  test('semantic idafa is qualified rather than overgeneralized', () {
    final addition = lesson(12);
    expect(addition.objectives[1].ar, contains('إلا في بعض المسائل'));
    expect(addition.objectives[1].en, contains('semantic idafa'));
    expect(addition.sections.first.body.ar, contains('تعريفًا'));
    expect(addition.sections.first.body.ar, contains('تخصيصًا'));
    expect(addition.sections.first.body.en, contains('verbal idafa'));
    expect(addition.sections[2].body.ar, contains('طَالِبٍ'));
    expect(addition.sections[2].body.en, contains('without identifying'));
    final firstExercise = addition.exercises.first;
    expect(
      firstExercise.options.map((option) => option.label.ar),
      isNot(contains(contains('المحضة'))),
    );
    final token = addition.sections[1].examples.single.tokens.first;
    expect(token.role.ar, 'مبتدأ وهو مضاف');
    expect(token.grammaticalSign.ar, contains('بلا تنوين'));
    expect(addition.sections.first.body.ar, contains('الإضافة اللفظية'));
  });

  test('demonstrative and substitute have separate grammatical roles', () {
    final demonstratives = lesson(13);
    final tokens = demonstratives.sections[1].examples.single.tokens;
    expect(tokens.first.role.ar, contains('في محل رفع مبتدأ'));
    expect(tokens[1].role.ar, 'بدل');
    expect(tokens[1].role.en, 'Substitute (badal)');
    for (final bank in [
      demonstratives.exercises,
      demonstratives.repeatExercises,
    ]) {
      for (final exercise in bank.skip(2).take(2)) {
        final answer = exercise.options.singleWhere((o) => o.isCorrect);
        expect(answer.feedback.ar, contains('بدل مرفوع'));
        expect(answer.feedback.en, contains('substitute in raf'));
      }
    }
  });

  test('noun before verb is a topic, not the verbal subject', () {
    for (final number in [16, 46]) {
      final examples = lesson(
        number,
      ).sections.expand((section) => section.examples);
      final token = examples.first.tokens.first;
      expect(token.role.ar, 'مبتدأ');
      expect(token.role.en, 'Topic (mubtada)');
      expect(token.reason.ar, contains('الجملة الفعلية'));
    }
    final weakVerb = lesson(46).sections[1].examples[1].tokens.last;
    expect(weakVerb.text, 'الولد');
    expect(weakVerb.role.ar, 'فاعل');
  });

  test('number example has a delayed topic and distinct case options', () {
    final numbers = lesson(32);
    final token = numbers.sections[1].examples.single.tokens.first;
    expect(token.role.ar, contains('مبتدأ مؤخر'));
    expect(token.reason.ar, contains('في الصف'));
    for (final bank in [numbers.exercises, numbers.repeatExercises]) {
      final exercise = bank[3];
      expect(exercise.options.map((o) => o.label.ar).toSet(), hasLength(3));
      expect(exercise.options[1].label.ar, endsWith('ٌ'));
      expect(exercise.options[1].feedback.ar, contains('لا مرفوع'));
    }
  });

  test(
    'Alfiyya adjective and pre-verbal topic analyses agree with answers',
    () {
      expect(
        lesson(51).exercises[1].options.first.feedback.ar,
        contains('نعت مرفوع'),
      );
      expect(
        lesson(51).exercises[1].options.first.feedback.en,
        contains('adjective'),
      );
      final topic = lesson(57).sections[1].examples.first.tokens.last;
      expect(topic.text, 'تمييز');
      expect(topic.role.ar, 'مبتدأ مؤخر');
      final exercise = lesson(57).exercises[1];
      expect(exercise.prompt.ar, contains('المبتدأ'));
      expect(exercise.prompt.en, contains('topic'));
      expect(exercise.options.first.label.ar, 'تمييز');
      expect(exercise.options.first.feedback.en, contains('topic'));
    },
  );

  test('newer imperative and basic triliteral material is preserved', () {
    expect(lesson(16).title.en, contains('imperative'));
    expect(lesson(16).sections.any((s) => s.title.ar == 'فعل الأمر'), isTrue);
    expect(lesson(23).sections.first.body.ar, contains('فَعَلَ'));
    expect(lesson(23).sections.first.body.ar, contains('فَعِلَ'));
    expect(lesson(23).sections.first.body.ar, contains('فَعُلَ'));
    for (final number in [16, 23]) {
      expect(
        lesson(number).repeatExercises,
        hasLength(lesson(number).exercises.length),
      );
    }
  });

  test('grammar explanations distinguish rules from exceptions', () {
    final pronouns = lesson(14).sections.first.body;
    expect(pronouns.ar, contains('الضمير المنفصل ظاهر'));
    expect(pronouns.ar, isNot(contains('مبتدأ أو فاعلًا مستترًا')));

    final derived = lesson(23).sections[1].body;
    for (final term in ['التعدية', 'التكثير', 'المطاوعة', 'السياق']) {
      expect(derived.ar, contains(term));
    }
    expect(derived.en, contains('depend on the verb and context'));

    final relatives = lesson(27).sections.first.body;
    for (final form in ['اللذان', 'اللتان', 'اللذين', 'اللتين']) {
      expect(relatives.ar, contains(form));
    }
    expect(relatives.ar, contains('إعراب المثنى'));
    expect(lesson(42).sections.first.body.ar, contains('بالترتيب والسياق'));
    expect(lesson(47).sections.first.body.ar, contains('معنى خاص'));
    expect(lesson(48).sections.first.body.ar, contains('«كتابًا»'));
    expect(lesson(48).sections.first.body.ar, contains('ألف عوض'));
    for (final bank in [lesson(48).exercises, lesson(48).repeatExercises]) {
      expect(bank.first.prompt.ar, isNot(contains('ً')));
    }
  });

  test(
    'applies the five clarified author passages from the updated review',
    () {
      expect(lesson(14).sections.first.body.ar, contains('الاسم أو الفعل'));
      expect(lesson(15).exercises[2].prompt.ar, contains('المدرسة…… مجتهدون'));
      expect(
        lesson(15).exercises[2].options.first.feedback.ar,
        contains('(معلموها) مبتدأ مرفوع بالواو'),
      );
      expect(
        lesson(39).exercises.first.options[1].feedback.ar,
        contains('يرفع فاعلًا وينصب مفعولًا'),
      );
      expect(lesson(48).objectives.first.ar, contains('ألف العوض'));
      final article = lesson(52).sections[1].examples.single.tokens[3];
      expect(article.role.ar, 'معطوف مجرور');
      expect(article.role.ar, isNot(contains('حرف تعريف')));
      expect(
        lesson(2).exercises[3].prompt.ar,
        'اختر العلامة المناسبة على آخر كلمة (البيت) في جملة: الطفل في البيت.',
      );
    },
  );

  test('removes headlines lesson, renumbers, and applies new author updates', () {
    expect(catalog.lessons, hasLength(59));
    expect(lesson(35).title.ar, 'المبني للمجهول');
    expect(lesson(35).prerequisites, ['lesson_34']);
    expect(lesson(37).title.ar, 'تعدد الإضافة');
    expect(
      lesson(42).sections[1].examples.single.vocalized,
      'كِتَابًا قَرَأْتُ',
    );
    expect(
      lesson(42).exercises[1].options.first.label.ar,
      'تاء الفاعل في (قرأت)',
    );
    expect(
      lesson(43).sections[1].examples.single.vocalized,
      'مَنِ الكَرِيمُ؟ مُحَمَّدٌ',
    );
    expect(lesson(43).exercises.first.options.first.label.ar, 'الخبر (كريم)');
    expect(lesson(54).sections.first.title.ar, 'قسم ثالث بطريق الاستبعاد');
    expect(
      lesson(54).sections[1].body.ar,
      contains('سواهما الحرف كهل وفي ولم'),
    );
    expect(
      lesson(54).sections[1].examples.single.tokens.first.role.ar,
      'خبر مقدم لـ(الكلم)',
    );
    expect(
      lesson(54).exercises[1].options[2].feedback.ar,
      'لا؛ لأن الفعل هو القسم الثاني.',
    );
    expect(
      lesson(20).objectives.first.ar,
      'أن تميّز بين أدوات نفي الحاضر والمستقبل (لا / لن) وأدوات نفي الماضي (ما / لم).',
    );
  });
}
