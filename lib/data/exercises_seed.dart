import 'curriculum_seed.dart';
import 'models/exercise_models.dart';

/// Rich seed bank of Interactive Sentence Builder puzzles and Topic Grammar Drills
/// covering all 74 Headway topics across Books 1 to 6.
class ExercisesSeed {
  ExercisesSeed._();

  /// Curated core Sentence Builder puzzles across Books 1..6.
  static const List<SentenceExercise> _curatedSentences = [
    SentenceExercise(
      id: 's_1',
      topicId: 1,
      book: 1,
      promptUz: 'Mening ismim Aziz va men talabaman',
      expectedEn: 'My name is Aziz and I am a student',
      explanationUz: "I -> am, name -> is; birlikdagi kasb oldidan 'a' artikli qo'yiladi.",
    ),
    SentenceExercise(
      id: 's_2',
      topicId: 2,
      book: 1,
      promptUz: 'U shifokor va uning akasi muhandis',
      expectedEn: 'She is a doctor and her brother is an engineer',
      explanationUz: "Ayol uchun 'she' va egalik 'her', unli tovushdan oldin 'an' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_3',
      topicId: 3,
      book: 1,
      promptUz: 'Siz hozir uyda emasmisiz?',
      expectedEn: 'Are you at home right now',
      explanationUz: "So'roq gapda 'Are' egadan ('you') oldinga chiqadi.",
    ),
    SentenceExercise(
      id: 's_4',
      topicId: 4,
      book: 1,
      promptUz: 'Bizning katta uyimiz bor',
      expectedEn: 'We have a big house',
      explanationUz: "We bilan 'have' ishlatiladi, sifat ('big') otdan ('house') oldin keladi.",
    ),
    SentenceExercise(
      id: 's_5',
      topicId: 5,
      book: 1,
      promptUz: 'Men har kuni ertalab ingliz tilini o‘rganaman',
      expectedEn: 'I study English every morning',
      explanationUz: "Present Simple darak gapida I bilan fe'l o'zgarmaydi (study), vaqt iborasi gap oxirida keladi.",
    ),
    SentenceExercise(
      id: 's_6',
      topicId: 6,
      book: 1,
      promptUz: 'U har doim soat yettida uyg‘onadi',
      expectedEn: 'She always wakes up at seven',
      explanationUz: "He/She/It bilan fe'lga -s qo'shiladi (wakes up), 'always' asosiy fe'ldan oldin keladi.",
    ),
    SentenceExercise(
      id: 's_7',
      topicId: 8,
      book: 1,
      promptUz: 'Stol ustida ikkita kitob bor',
      expectedEn: 'There are two books on the table',
      explanationUz: "Ko'plikdagi narsalar uchun 'There are', ustida ma'nosi uchun 'on' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_8',
      topicId: 10,
      book: 1,
      promptUz: 'Kecha uy vazifangizni tugatdingizmi?',
      expectedEn: 'Did you finish your homework yesterday',
      explanationUz: "Past Simple so'roq gapida 'Did + Ega + V1' ishlatiladi (finished emas, finish).",
    ),
    SentenceExercise(
      id: 's_9',
      topicId: 11,
      book: 1,
      promptUz: 'U ingliz tilida ravon gapira oladi',
      expectedEn: 'He can speak English fluently',
      explanationUz: "'Can' dan keyin fe'lning asl shakli (speak) keladi, ravish (fluently) oxirida turadi.",
    ),
    SentenceExercise(
      id: 's_10',
      topicId: 12,
      book: 1,
      promptUz: 'Iltimos, menga biroz ko‘k choy bering',
      expectedEn: 'I would like some green tea please',
      explanationUz: "Muloyim iltimosda 'would like' va 'some' qo'llaniladi.",
    ),
    SentenceExercise(
      id: 's_11',
      topicId: 13,
      book: 1,
      promptUz: 'Hozir tashqarida yomg‘ir yog‘yapti',
      expectedEn: 'It is raining outside right now',
      explanationUz: "Ayni damdagi harakat uchun Present Continuous (is + raining) ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_12',
      topicId: 14,
      book: 1,
      promptUz: 'Men bu yozda sayohat qilmoqchiman',
      expectedEn: 'I am going to travel this summer',
      explanationUz: "Oldindan qilingan reja uchun 'am/is/are + going to + V1' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_13',
      topicId: 19,
      book: 2,
      promptUz: 'U kecha yig‘ilishga kela olmadi',
      expectedEn: 'She could not attend the meeting yesterday',
      explanationUz: "O'tmishdagi qobiliyatsizlik uchun 'could not + V1' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_14',
      topicId: 22,
      book: 2,
      promptUz: 'Bugun nechta yangi so‘z o‘rgandingiz?',
      expectedEn: 'How many new words did you learn today',
      explanationUz: "'Words' sanaladigan ko'plik ot bo'lgani uchun 'How many' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_15',
      topicId: 23,
      book: 2,
      promptUz: 'Bu yo‘l eskisidan tezroq',
      expectedEn: 'This road is faster than the old one',
      explanationUz: "Qisqa sifatning qiyosiy darajasi: fast + -er + than.",
    ),
    SentenceExercise(
      id: 's_16',
      topicId: 26,
      book: 2,
      promptUz: 'Siz hech Londonda bo‘lganmisiz?',
      expectedEn: 'Have you ever been to London',
      explanationUz: "Hayotiy tajribani so'rashda Present Perfect: 'Have you ever + V3?' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_17',
      topicId: 29,
      book: 3,
      promptUz: 'Men kitob o‘qiyotganimda telefon jiringladi',
      expectedEn: 'While I was reading a book the phone rang',
      explanationUz: "Davomiy fon harakati Past Continuous (was reading), qisqa harakat Past Simple (rang).",
    ),
    SentenceExercise(
      id: 's_18',
      topicId: 32,
      book: 3,
      promptUz: 'Men besh yildan beri Toshkentda yashayman',
      expectedEn: 'I have lived in Tashkent for five years',
      explanationUz: "Davomiylik ('five years') bilan 'for' va Present Perfect ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_19',
      topicId: 34,
      book: 3,
      promptUz: 'Siz har kuni inglizchani mashq qilishingiz kerak',
      expectedEn: 'You should practice English every day',
      explanationUz: "Maslahat berishda 'should + V1' konstruksiyasi ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_20',
      topicId: 36,
      book: 3,
      promptUz: 'Ingliz tilida butun dunyoda gaplashiladi',
      expectedEn: 'English is spoken all over the world',
      explanationUz: "Present Simple Passive: is/are + V3 (speak -> spoken).",
    ),
    SentenceExercise(
      id: 's_21',
      topicId: 38,
      book: 3,
      promptUz: 'Agar ertaga yomg‘ir yog‘sa uyda qolamiz',
      expectedEn: 'If it rains tomorrow we will stay home',
      explanationUz: "First Conditional: If + Present Simple (rains), will + V1 (will stay).",
    ),
    SentenceExercise(
      id: 's_22',
      topicId: 41,
      book: 4,
      promptUz: 'U har kuni erta uyg‘onishga o‘rganib qolgan',
      expectedEn: 'She is used to waking up early every day',
      explanationUz: "'be used to' dan keyin fe'l -ing (waking) shaklida keladi.",
    ),
    SentenceExercise(
      id: 's_23',
      topicId: 44,
      book: 4,
      promptUz: 'Men sotib olgan kitob juda foydali',
      expectedEn: 'The book that I bought is very useful',
      explanationUz: "Defining Relative Clause: narsalar uchun 'that' yoki 'which' ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_24',
      topicId: 47,
      book: 4,
      promptUz: 'Agar ertaroq chiqqanimda avtobusga ulgurardim',
      expectedEn: 'If I had left earlier I would have caught the bus',
      explanationUz: "Third Conditional: If + had V3, would have + V3.",
    ),
    SentenceExercise(
      id: 's_25',
      topicId: 49,
      book: 4,
      promptUz: '25-kunga kelib barcha darslarni yakunlab bo‘laman',
      expectedEn: 'By day 25 I will have finished all lessons',
      explanationUz: "Future Perfect: By + vaqt, Ega + will have + V3.",
    ),
    SentenceExercise(
      id: 's_26',
      topicId: 50,
      book: 4,
      promptUz: 'U mendan qayerda yashashimni so‘radi',
      expectedEn: 'He asked me where I lived',
      explanationUz: "Reported Question da so'roq emas, darak tartibi ('where I lived') va zamon surilishi ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_27',
      topicId: 54,
      book: 5,
      promptUz: 'Kutubxona soat nechada yopilishini bilasizmi?',
      expectedEn: 'Do you know what time the library closes',
      explanationUz: "Embedded question: 'Do you know' dan keyin darak tartibi keladi (does the library close EMAS).",
    ),
    SentenceExercise(
      id: 's_28',
      topicId: 60,
      book: 5,
      promptUz: 'Kecha tunda albatta yomg‘ir yog‘gan bo‘lsa kerak',
      expectedEn: 'It must have rained last night',
      explanationUz: "O'tmish haqida ishonchli taxmin: must + have + V3.",
    ),
    SentenceExercise(
      id: 's_29',
      topicId: 61,
      book: 5,
      promptUz: 'Qaniydi javobni bilganimda edi',
      expectedEn: 'I wish I knew the answer',
      explanationUz: "Hozirgi vaziyatdan afsuslanishda 'I wish + Past Simple' (knew) ishlatiladi.",
    ),
    SentenceExercise(
      id: 's_30',
      topicId: 66,
      book: 6,
      promptUz: 'Men noutbukimni kecha ta’mirlatdim',
      expectedEn: 'I had my laptop repaired yesterday',
      explanationUz: "Causative (boshqasiga qildirish): have/had + narsa + V3 (repaired).",
    ),
    SentenceExercise(
      id: 's_31',
      topicId: 68,
      book: 6,
      promptUz: 'Men hech qachon bunchalik chiroyli manzara ko‘rmaganman',
      expectedEn: 'Never have I seen such a beautiful view',
      explanationUz: "Inversion: 'Never' gap boshiga chiqqanda yordamchi fe'l egadan oldinga o'tadi ('Never have I seen').",
    ),
    SentenceExercise(
      id: 's_32',
      topicId: 71,
      book: 6,
      promptUz: 'Kuchli yomg‘irga qaramay ular o‘z vaqtida kelishdi',
      expectedEn: 'Despite the heavy rain they arrived on time',
      explanationUz: "'Despite' dan keyin ot birikmasi ('the heavy rain') keladi, to'liq gap emas.",
    ),
    SentenceExercise(
      id: 's_33',
      topicId: 72,
      book: 6,
      promptUz: 'Ikki tillilik xotirani kuchaytirishi keng e’tirof etiladi',
      expectedEn: 'It is widely believed that bilingualism boosts memory',
      explanationUz: "Distancing / Advanced Passive: It is + ravish + V3 + that...",
    ),
    SentenceExercise(
      id: 's_34',
      topicId: 74,
      book: 6,
      promptUz: 'U loyiha uchun ajoyib g‘oya o‘ylab topdi',
      expectedEn: 'She came up with a brilliant idea for the project',
      explanationUz: "'Come up with' phrasal verb — yangi g'oya yoki yechim o'ylab topmoq.",
    ),
  ];

  /// Generates full list of sentence exercises covering all 74 topics by combining
  /// curated puzzles with every topic's authentic cheat-sheet examples.
  static List<SentenceExercise> get allSentences {
    final result = <SentenceExercise>[..._curatedSentences];
    final coveredTopics = _curatedSentences.map((e) => e.topicId).toSet();

    for (final topic in CurriculumSeed.topics) {
      if (!coveredTopics.contains(topic.id) && topic.examples.isNotEmpty) {
        final ex = topic.examples.first;
        final cleanedEn = ex.en
            .replaceAll(RegExp(r'[.?!,;:"—]'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        result.add(
          SentenceExercise(
            id: 's_auto_${topic.id}',
            topicId: topic.id,
            book: topic.book,
            promptUz: ex.uz,
            expectedEn: cleanedEn,
            explanationUz: topic.grammarSummaryUz,
          ),
        );
      }
    }
    return result;
  }

  /// Returns sentence exercises prioritized for a specific topic or book.
  static List<SentenceExercise> sentencesFor({int? topicId, int? book}) {
    final all = allSentences;
    if (topicId != null) {
      final exact = all.where((e) => e.topicId == topicId).toList();
      final topic = CurriculumSeed.byId(topicId);
      final sameBook = all
          .where((e) => e.book == topic.book && e.topicId != topicId)
          .take(5)
          .toList();
      return [...exact, ...sameBook];
    }
    if (book != null && book > 0) {
      return all.where((e) => e.book == book).toList();
    }
    return all;
  }

  /// Curated Grammar Drills (Fill-in-the-blank, Multiple Choice, Spot-the-Error)
  /// covering all major Headway grammar rules from Book 1 to Book 6.
  static const List<GrammarExercise> allGrammarDrills = [
    // Book 1
    GrammarExercise(
      id: 'g_1',
      topicId: 1,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'My sister and I ___ students at the same university.',
      options: ['am', 'is', 'are', 'be'],
      correctIndex: 2,
      explanationUz: "'My sister and I' = We (ko'plik), shuning uchun 'are' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_2',
      topicId: 2,
      book: 1,
      type: GrammarDrillType.multipleChoice,
      question: 'This is Dilshod. ___ job is very interesting.',
      options: ['He', 'His', 'Him', 'Her'],
      correctIndex: 1,
      explanationUz: "Otdan ('job') oldin erkak kishi uchun egalik olmoshi 'His' qo'yiladi.",
    ),
    GrammarExercise(
      id: 'g_3',
      topicId: 3,
      book: 1,
      type: GrammarDrillType.spotTheError,
      question: 'Qaysi gapda grammatik XATO bor?',
      options: [
        'Are they from Bukhara?',
        'She is not busy today.',
        'Is you ready for the lesson?',
        'We are happy to be here.',
      ],
      correctIndex: 2,
      explanationUz: "'You' bilan 'Is' emas, har doim 'Are' ishlatiladi: Are you ready?",
    ),
    GrammarExercise(
      id: 'g_4',
      topicId: 4,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'My friend ___ a very fast electric bicycle.',
      options: ['have', 'has', 'is have', 'having'],
      correctIndex: 1,
      explanationUz: "'My friend' (he/she) 3-shaxs birlik bo'lgani uchun 'has' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_5',
      topicId: 5,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'I want to become ___ architect in the future.',
      options: ['a', 'an', 'the', 'any'],
      correctIndex: 1,
      explanationUz: "'Architect' unli tovush bilan boshlangani uchun 'an' artikli qo'yiladi.",
    ),
    GrammarExercise(
      id: 'g_6',
      topicId: 6,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: '___ your brother work on weekends?',
      options: ['Do', 'Does', 'Is', 'Are'],
      correctIndex: 1,
      explanationUz: "Present Simple da 'your brother' (he) bilan so'roq 'Does' yordamida tuziladi.",
    ),
    GrammarExercise(
      id: 'g_7',
      topicId: 7,
      book: 1,
      type: GrammarDrillType.multipleChoice,
      question: 'Do you know Malika? Yes, I see ___ every morning.',
      options: ['she', 'her', 'hers', 'him'],
      correctIndex: 1,
      explanationUz: "Fe'ldan ('see') keyin to'ldiruvchi olmosh 'her' keladi.",
    ),
    GrammarExercise(
      id: 'g_8',
      topicId: 8,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: '___ three parks and a big library in our district.',
      options: ['There is', 'There are', 'It is', 'They have'],
      correctIndex: 1,
      explanationUz: "'Three parks' ko'plik bo'lgani uchun 'There are' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_9',
      topicId: 9,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'Where ___ you at eight o‘clock last night?',
      options: ['was', 'were', 'did', 'are'],
      correctIndex: 1,
      explanationUz: "'To be' ning o'tgan zamonida 'you' bilan 'were' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_10',
      topicId: 10,
      book: 1,
      type: GrammarDrillType.spotTheError,
      question: 'Qaysi Past Simple gapi NOTO‘G‘RI tuzilgan?',
      options: [
        'We visited Samarkand last autumn.',
        'Did she buy a new phone?',
        'He did not went to the office.',
        'They watched an English film.',
      ],
      correctIndex: 2,
      explanationUz: "'Did not' dan keyin fe'lning 1-shakli keladi: 'did not go' (went emas).",
    ),
    GrammarExercise(
      id: 'g_11',
      topicId: 11,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'She plays the piano very ___.',
      options: ['good', 'well', 'careful', 'quick'],
      correctIndex: 1,
      explanationUz: "Fe'lni ('plays') tasvirlash uchun ravish kerak. 'Good' ning ravishi — 'well'.",
    ),
    GrammarExercise(
      id: 'g_12',
      topicId: 12,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'Would you like ___ coffee before we start?',
      options: ['any', 'some', 'many', 'a'],
      correctIndex: 1,
      explanationUz: "Muloyim taklif ('Would you like...?') gaplarida 'some' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_13',
      topicId: 13,
      book: 1,
      type: GrammarDrillType.fillInBlank,
      question: 'Be quiet, please! The baby ___.',
      options: ['sleeps', 'is sleeping', 'slept', 'sleep'],
      correctIndex: 1,
      explanationUz: "Ayni shu lahzada sodir bo'layotgan harakat uchun Present Continuous ('is sleeping') qo'llaniladi.",
    ),
    GrammarExercise(
      id: 'g_14',
      topicId: 14,
      book: 1,
      type: GrammarDrillType.multipleChoice,
      question: 'Look at those dark clouds! It ___ rain soon.',
      options: ['goes to', 'is going to', 'going to', 'rained'],
      correctIndex: 1,
      explanationUz: "Aniq ko'rinib turgan dalilga asoslangan bashorat uchun 'be going to' ishlatiladi.",
    ),

    // Book 2
    GrammarExercise(
      id: 'g_15',
      topicId: 19,
      book: 2,
      type: GrammarDrillType.fillInBlank,
      question: 'When I was six, I ___ ride a bike without help.',
      options: ['can', 'could', 'must', 'am able'],
      correctIndex: 1,
      explanationUz: "O'tmishdagi qobiliyatni ('When I was six') bildirish uchun 'could' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_16',
      topicId: 21,
      book: 2,
      type: GrammarDrillType.fillInBlank,
      question: 'Our English club meets ___ Fridays ___ 6:30 pm.',
      options: ['in / at', 'on / at', 'at / on', 'on / in'],
      correctIndex: 1,
      explanationUz: "Hafta kunlari bilan 'on' (on Fridays), aniq soat bilan 'at' (at 6:30 pm) qo'yiladi.",
    ),
    GrammarExercise(
      id: 'g_17',
      topicId: 22,
      book: 2,
      type: GrammarDrillType.fillInBlank,
      question: 'How ___ information did you find for the report?',
      options: ['many', 'much', 'few', 'a'],
      correctIndex: 1,
      explanationUz: "'Information' ingliz tilida sanalmaydigan ot, shuning uchun 'How much' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_18',
      topicId: 23,
      book: 2,
      type: GrammarDrillType.fillInBlank,
      question: 'This laptop is ___ than my old computer.',
      options: ['more fast', 'faster', 'fastest', 'most fast'],
      correctIndex: 1,
      explanationUz: "'Fast' bir bo'g'inli sifat bo'lgani uchun qiyosiy darajasi 'faster' bo'ladi.",
    ),
    GrammarExercise(
      id: 'g_19',
      topicId: 26,
      book: 2,
      type: GrammarDrillType.fillInBlank,
      question: 'Have you finished Book 2 ___?',
      options: ['just', 'already', 'yet', 'ever'],
      correctIndex: 2,
      explanationUz: "Present Perfect so'roq va inkor gaplari oxirida 'yet' ('hali') ishlatiladi.",
    ),

    // Book 3
    GrammarExercise(
      id: 'g_20',
      topicId: 29,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'While we ___ dinner, the power suddenly went out.',
      options: ['had', 'were having', 'have', 'are having'],
      correctIndex: 1,
      explanationUz: "'While' dan keyin o'tmishda davom etayotgan harakat — Past Continuous ('were having') keladi.",
    ),
    GrammarExercise(
      id: 'g_21',
      topicId: 31,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'I really enjoy ___ English podcasts in the morning.',
      options: ['listen', 'to listen', 'listening', 'listened'],
      correctIndex: 2,
      explanationUz: "'Enjoy' fe'lidan keyin har doim Gerund (V-ing -> listening) keladi.",
    ),
    GrammarExercise(
      id: 'g_22',
      topicId: 32,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'She has worked at this company ___ 2021.',
      options: ['for', 'since', 'ago', 'from'],
      correctIndex: 1,
      explanationUz: "Aniq boshlanish nuqtasi (2021) bilan 'since', davomiylik bilan 'for' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_23',
      topicId: 34,
      book: 3,
      type: GrammarDrillType.multipleChoice,
      question: 'Entrance is free today, so you ___ buy a ticket.',
      options: ['mustn’t', "don't have to", 'shouldn’t', 'cannot'],
      correctIndex: 1,
      explanationUz: "Majburiyat yo'qligi ('shart emas') uchun 'don't have to' ishlatiladi; 'mustn't' taqiqni bildiradi.",
    ),
    GrammarExercise(
      id: 'g_24',
      topicId: 35,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'By the time we arrived at the airport, the plane ___.',
      options: ['took off', 'has taken off', 'had already taken off', 'was taking off'],
      correctIndex: 2,
      explanationUz: "O'tmishdagi boshqa voqeadan ('arrived') oldin bo'lib o'tgan ish uchun Past Perfect ('had taken off') ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_25',
      topicId: 36,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'Millions of messages ___ every minute worldwide.',
      options: ['send', 'are sent', 'are sending', 'were send'],
      correctIndex: 1,
      explanationUz: "Present Simple Passive: ko'plik ('messages') + are + V3 (sent).",
    ),
    GrammarExercise(
      id: 'g_26',
      topicId: 37,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'I ___ for three hours, and I still have two units left.',
      options: ['am studying', 'have been studying', 'studied', 'study'],
      correctIndex: 1,
      explanationUz: "O'tmishda boshlanib hozirgacha davom etayotgan jarayon ('for three hours') uchun Present Perfect Continuous ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_27',
      topicId: 38,
      book: 3,
      type: GrammarDrillType.fillInBlank,
      question: 'If I ___ more free time, I would learn a third language.',
      options: ['have', 'had', 'will have', 'would have'],
      correctIndex: 1,
      explanationUz: "Second Conditional (noreal hozirgi holat): If + Past Simple ('had'), would + V1.",
    ),

    // Book 4
    GrammarExercise(
      id: 'g_28',
      topicId: 40,
      book: 4,
      type: GrammarDrillType.fillInBlank,
      question: 'Please take another street; the bridge ___ right now.',
      options: ['is repairing', 'is being repaired', 'repaired', 'has repaired'],
      correctIndex: 1,
      explanationUz: "Hozirgi davomiy majhul nisbat (Present Continuous Passive): is/are + being + V3.",
    ),
    GrammarExercise(
      id: 'g_29',
      topicId: 41,
      book: 4,
      type: GrammarDrillType.spotTheError,
      question: 'Qaysi gapda XATO bor?',
      options: [
        'I used to play football every day.',
        'She is used to working late.',
        'He is used to wake up at five.',
        'We got used to the cold weather.',
      ],
      correctIndex: 2,
      explanationUz: "'Be used to' dan keyin fe'l -ing shaklida kelishi shart: 'is used to waking up'.",
    ),
    GrammarExercise(
      id: 'g_30',
      topicId: 44,
      book: 4,
      type: GrammarDrillType.fillInBlank,
      question: 'That is the developer ___ app reached one million downloads.',
      options: ['who', 'which', 'whose', 'whom'],
      correctIndex: 2,
      explanationUz: "Egalikni ('uning ilovasi') bog'lash uchun 'whose' nisbiy olmoshi ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_31',
      topicId: 46,
      book: 4,
      type: GrammarDrillType.multipleChoice,
      question: 'He stopped ___ coffee because it kept him awake at night.',
      options: ['to drink', 'drinking', 'drink', 'drank'],
      correctIndex: 1,
      explanationUz: "Biror odatni butunlay tashlash/to'xtatish ma'nosida 'stop + V-ing' ('stopped drinking') ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_32',
      topicId: 47,
      book: 4,
      type: GrammarDrillType.fillInBlank,
      question: 'If she had checked the map, she ___ lost.',
      options: ['would not get', 'will not get', 'would not have got', 'had not got'],
      correctIndex: 2,
      explanationUz: "Third Conditional: If + had V3, would (not) have + V3.",
    ),
    GrammarExercise(
      id: 'g_33',
      topicId: 49,
      book: 4,
      type: GrammarDrillType.fillInBlank,
      question: 'By the end of this month, we ___ all 74 lessons.',
      options: ['complete', 'will complete', 'will have completed', 'are completing'],
      correctIndex: 2,
      explanationUz: "'By + kelasi vaqt' iborasi bilan Future Perfect ('will have + V3') qo'llaniladi.",
    ),
    GrammarExercise(
      id: 'g_34',
      topicId: 50,
      book: 4,
      type: GrammarDrillType.fillInBlank,
      question: 'She asked me if I ___ speak English.',
      options: ['can', 'could', 'will', 'am'],
      correctIndex: 1,
      explanationUz: "Reported Speech da o'tgan zamon ('asked') sababli 'can' -> 'could' ga o'tadi.",
    ),

    // Book 5
    GrammarExercise(
      id: 'g_35',
      topicId: 54,
      book: 5,
      type: GrammarDrillType.multipleChoice,
      question: 'Qaysi bilvosita savol (Embedded Question) TO‘G‘RI?',
      options: [
        'Could you tell me where is the nearest bank?',
        'Could you tell me where the nearest bank is?',
        'Could you tell me where does the bank is?',
        'Could you tell me is where the nearest bank?',
      ],
      correctIndex: 1,
      explanationUz: "Bilvosita savollarda ikkinchi qism darak tartibida yoziladi: 'where the nearest bank is'.",
    ),
    GrammarExercise(
      id: 'g_36',
      topicId: 56,
      book: 5,
      type: GrammarDrillType.fillInBlank,
      question: 'Unfortunately, there is very ___ time left before the exam.',
      options: ['few', 'a few', 'little', 'many'],
      correctIndex: 2,
      explanationUz: "'Time' sanalmaydigan ot va 'unfortunately' salbiy ma'no bergani uchun 'little' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_37',
      topicId: 57,
      book: 5,
      type: GrammarDrillType.fillInBlank,
      question: 'You ___ printed all those pages — we only need the PDF!',
      options: ["didn't need", "needn't have", "mustn't", "shouldn't"],
      correctIndex: 1,
      explanationUz: "Qilish shart emas edi, lekin behuda qilingan ish uchun 'needn't have + V3' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_38',
      topicId: 58,
      book: 5,
      type: GrammarDrillType.fillInBlank,
      question: '___ in 1420, the observatory amazed medieval astronomers.',
      options: ['Building', 'Built', 'To build', 'Having build'],
      correctIndex: 1,
      explanationUz: "Majhul ma'nodagi Participle Clause V3 ('Built') bilan boshlanadi.",
    ),
    GrammarExercise(
      id: 'g_39',
      topicId: 60,
      book: 5,
      type: GrammarDrillType.fillInBlank,
      question: 'He ___ forgotten the meeting; he always sets two alarms.',
      options: ["must have", "can't have", "should have", "needn't have"],
      correctIndex: 1,
      explanationUz: "O'tmishda bo'lishi mumkin emas degan kuchli inkor taxmin uchun 'can't have + V3' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_40',
      topicId: 61,
      book: 5,
      type: GrammarDrillType.fillInBlank,
      question: 'If I had taken that course last year, I ___ fluent now.',
      options: ['would have been', 'would be', 'will be', 'am'],
      correctIndex: 1,
      explanationUz: "Mixed Conditional (o'tmish sharti -> hozirgi natija): If + had V3, would + V1 ('would be now').",
    ),
    GrammarExercise(
      id: 'g_41',
      topicId: 62,
      book: 5,
      type: GrammarDrillType.fillInBlank,
      question: '___ of the two answers is correct; please try again.',
      options: ['Both', 'Neither', 'All', 'Every'],
      correctIndex: 1,
      explanationUz: "Ikkalasidan hech biri to'g'ri emas + birlik fe'l ('is') -> 'Neither'.",
    ),

    // Book 6
    GrammarExercise(
      id: 'g_42',
      topicId: 65,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: 'I look forward to ___ your team in London next week.',
      options: ['meet', 'meeting', 'met', 'be meet'],
      correctIndex: 1,
      explanationUz: "'Look forward to' iborasidagi 'to' predlog bo'lgani uchun undan keyin V-ing ('meeting') keladi.",
    ),
    GrammarExercise(
      id: 'g_43',
      topicId: 66,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: 'We are going to have our office ___ next month.',
      options: ['redecorate', 'redecorating', 'redecorated', 'to redecorate'],
      correctIndex: 2,
      explanationUz: "Causative formula: have + object ('our office') + V3 ('redecorated').",
    ),
    GrammarExercise(
      id: 'g_44',
      topicId: 67,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: '"I have never tried skydiving." — "___."',
      options: ['So have I', 'Neither have I', 'Neither do I', 'So did I'],
      correctIndex: 1,
      explanationUz: "Inkor gapga ('never') qo'shilishda 'Neither + yordamchi fe'l (have) + I' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_45',
      topicId: 68,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: 'Not only ___ the exam, but she also got the highest score.',
      options: ['she passed', 'did she pass', 'she did pass', 'passed she'],
      correctIndex: 1,
      explanationUz: "'Not only' gap boshida kelganda Inversion (so'roq tartibi: 'did she pass') talab qilinadi.",
    ),
    GrammarExercise(
      id: 'g_46',
      topicId: 69,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: "It's high time we ___ a final decision on the launch date.",
      options: ['make', 'made', 'will make', 'have made'],
      correctIndex: 1,
      explanationUz: "'It's high time + Ega' dan keyin noreal o'tgan zamon (Past Simple: 'made') keladi.",
    ),
    GrammarExercise(
      id: 'g_47',
      topicId: 70,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: '___ all the data, the team published its findings.',
      options: ['Analyzed', 'Having analyzed', 'Analyze', 'Been analyzing'],
      correctIndex: 1,
      explanationUz: "Bir ish to'liq tugagach keyingisi boshlangani uchun Perfect Participle ('Having analyzed') ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_48',
      topicId: 71,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: '___ the tight deadline, the engineers delivered zero bugs.',
      options: ['Although', 'Even though', 'Despite', 'However'],
      correctIndex: 2,
      explanationUz: "Ot birikmasi ('the tight deadline') oldidan 'Despite' ishlatiladi ('Although' dan keyin to'liq gap keladi).",
    ),
    GrammarExercise(
      id: 'g_49',
      topicId: 72,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: 'The ancient city is thought ___ over 2,500 years ago.',
      options: ['to build', 'to be built', 'to have been built', 'having built'],
      correctIndex: 2,
      explanationUz: "O'tmishdagi majhul harakatni uzoqlashtirish (Advanced Passive): 'to have been + V3'.",
    ),
    GrammarExercise(
      id: 'g_50',
      topicId: 73,
      book: 6,
      type: GrammarDrillType.fillInBlank,
      question: 'I ___ text you when my phone suddenly ran out of battery.',
      options: ['am about to', 'was about to', 'will be about to', 'have been to'],
      correctIndex: 1,
      explanationUz: "Future in the Past: o'tmishda ayni bajarilmoqchi bo'lgan ish uchun 'was about to + V1' ishlatiladi.",
    ),
    GrammarExercise(
      id: 'g_51',
      topicId: 74,
      book: 6,
      type: GrammarDrillType.multipleChoice,
      question: 'The experiment was complex; ___, the results were remarkably clear.',
      options: ['moreover', 'nevertheless', 'consequently', 'furthermore'],
      correctIndex: 1,
      explanationUz: "Qarama-qarshi natijani bog'lash uchun 'nevertheless' ('shunga qaramay') ishlatiladi.",
    ),
  ];

  /// Returns grammar drills prioritized for a specific topic or book.
  static List<GrammarExercise> grammarFor({int? topicId, int? book}) {
    if (topicId != null) {
      final exact = allGrammarDrills.where((g) => g.topicId == topicId).toList();
      final topic = CurriculumSeed.byId(topicId);
      final sameBook = allGrammarDrills
          .where((g) => g.book == topic.book && g.topicId != topicId)
          .toList();
      final combined = [...exact, ...sameBook];
      if (combined.length < 5) {
        for (final extra in allGrammarDrills) {
          if (!combined.contains(extra)) combined.add(extra);
          if (combined.length >= 8) break;
        }
      }
      return combined;
    }
    if (book != null && book > 0) {
      return allGrammarDrills.where((g) => g.book == book).toList();
    }
    return allGrammarDrills;
  }
}
