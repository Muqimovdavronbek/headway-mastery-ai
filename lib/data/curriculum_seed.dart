import 'models/topic_model.dart';

/// Complete 25-Day, 74-Topic Headway Curriculum (Books 1 to 6: Beginner to Advanced)
/// with exact YouTube lesson IDs and Uzbek grammar cheat-sheets.
class CurriculumSeed {
  CurriculumSeed._();

  static const int totalDays = 25;
  static const int totalTopics = 74;

  static const List<TopicModel> topics = [
    // ======================== DAY 1 (BOOK 1) ========================
    TopicModel(
      id: 1,
      day: 1,
      book: 1,
      unit: 1,
      titleUz: "am/is/are, my/your, sonlar, ko'plik",
      videoIds: ['XrubUxqWjF8', 'n-uTwzzVnsg', '9MBizZIpoR0', 'BzAVs2BWZKw'],
      grammarSummaryUz:
          "'To be' fe'li hozirgi zamonda I -> am, He/She/It -> is, You/We/They -> are shaklida ishlatiladi. Egalik olmoshlari (my, your) otdan oldin keladi. Ko'plik yasash uchun ot oxiriga -s/-es qo'shiladi.",
      formulas: [
        'I am / You are / He-She-It is',
        'my + ot (my name), your + ot (your book)',
        'Birlik + -s / -es -> Ko‘plik (book -> books, bus -> buses)',
      ],
      examples: [
        TopicExample(
          en: 'My name is Aziz and I am a student.',
          uz: 'Mening ismim Aziz va men talabaman.',
        ),
        TopicExample(
          en: 'There are three books on your desk.',
          uz: 'Stolingizda uchta kitob bor.',
        ),
      ],
    ),
    TopicModel(
      id: 2,
      day: 1,
      book: 1,
      unit: 2,
      titleUz: 'he/she/they, his/her',
      videoIds: ['tZ0dsRxBFq0', 'xvsKg5ZoZM8'],
      grammarSummaryUz:
          "Uchinchi shaxs kishilik olmoshlari: erkak uchun 'he' (egalik: his), ayol uchun 'she' (egalik: her), ko'plik uchun 'they' (egalik: their) ishlatiladi.",
      formulas: [
        'He is ... / His name is ...',
        'She is ... / Her job is ...',
        'They are from Uzbekistan.',
      ],
      examples: [
        TopicExample(
          en: 'She is a doctor and her brother is an engineer.',
          uz: 'U shifokor va uning akasi muhandis.',
        ),
        TopicExample(
          en: 'They are students from Tashkent.',
          uz: 'Ular Toshkentlik talabalar.',
        ),
      ],
    ),
    TopicModel(
      id: 3,
      day: 1,
      book: 1,
      unit: 3,
      titleUz: "to be inkor va so'roq shakllari",
      videoIds: ['AECVjd6IFnI', 'nE6gUj8bl6M'],
      grammarSummaryUz:
          "Inkor gapda am/is/are dan keyin 'not' qo'shiladi (I'm not, isn't, aren't). So'roq gapda am/is/are egadan oldinga chiqadi.",
      formulas: [
        'Inkor: Ega + am/is/are + not',
        'So‘roq: Am/Is/Are + Ega + ...?',
        'Qisqa javob: Yes, I am. / No, he isn‘t.',
      ],
      examples: [
        TopicExample(
          en: 'Are you tired? No, I am not.',
          uz: 'Charchadingizmi? Yo‘q, charchamadim.',
        ),
        TopicExample(
          en: 'He is not at home right now.',
          uz: 'U hozir uyda emas.',
        ),
      ],
    ),

    // ======================== DAY 2 (BOOK 1) ========================
    TopicModel(
      id: 4,
      day: 2,
      book: 1,
      unit: 4,
      titleUz: "Egalik 's, our/their, have/has",
      videoIds: ['SMa1b7fCY2Q', 'uMqXFe73XmU'],
      grammarSummaryUz:
          "Egalik qo'shimchasi 's odam yoki jonivorlarga egalikni bildiradi (Ali's car). 'Have' (I/you/we/they) va 'has' (he/she/it) egalik qilish ma'nosini beradi.",
      formulas: [
        "Ega + 's + ot (Laylo's phone)",
        'I/You/We/They + have',
        'He/She/It + has',
      ],
      examples: [
        TopicExample(
          en: "My sister's husband has a small cafe.",
          uz: 'Opamning turmush o‘rtog‘ining kichik kafesi bor.',
        ),
        TopicExample(
          en: 'We have a big house and our garden is green.',
          uz: 'Bizning katta uyimiz bor va bog‘imiz yashil.',
        ),
      ],
    ),
    TopicModel(
      id: 5,
      day: 2,
      book: 1,
      unit: 5,
      titleUz: 'Present Simple (I/you/we/they), a/an',
      videoIds: ['xWakS5Q2qTs', 'q0zpQnG9xo4', 'IL_008MAgwQ'],
      grammarSummaryUz:
          "Present Simple odatiy va takrorlanuvchi harakatlar uchun ishlatiladi. I/you/we/they bilan fe'l o'zgarmaydi, inkor 'don't', so'roq 'Do...?' bilan yasaladi. Undosh tovush oldidan 'a', unli tovush oldidan 'an' qo'yiladi.",
      formulas: [
        'Darak: I/You/We/They + V1',
        "Inkor: I/You/We/They + don't + V1",
        'So‘roq: Do + I/you/we/they + V1?',
      ],
      examples: [
        TopicExample(
          en: 'I drink coffee and eat an apple every morning.',
          uz: 'Men har kuni ertalab qahva ichaman va olma yeyman.',
        ),
        TopicExample(
          en: 'Do you live in an apartment?',
          uz: 'Siz kvartirada yashaysizmi?',
        ),
      ],
    ),
    TopicModel(
      id: 6,
      day: 2,
      book: 1,
      unit: 6,
      titleUz: 'Present Simple (he/she/it), always/never, soat',
      videoIds: ['POFb6jRY6GI', 'vZZC9Sb-ewU', 'yppuo2JDwfc'],
      grammarSummaryUz:
          "He/She/It bilan darak gapda fe'lga -s/-es qo'shiladi. Inkor 'doesn't + V1', so'roq 'Does + ega + V1?'. Takrorlanish ravishlari (always, usually, sometimes, never) asosiy fe'ldan oldin keladi.",
      formulas: [
        'He/She/It + V1-s/-es',
        "He/She/It + doesn't + V1",
        'Ega + always/usually/never + V1',
      ],
      examples: [
        TopicExample(
          en: 'She always wakes up at seven o‘clock.',
          uz: 'U har doim soat yettida uyg‘onadi.',
        ),
        TopicExample(
          en: 'Does he work on Saturdays? No, he never works then.',
          uz: 'U shanba kunlari ishlaydimi? Yo‘q, u hech qachon ishlamaydi.',
        ),
      ],
    ),

    // ======================== DAY 3 (BOOK 1) ========================
    TopicModel(
      id: 7,
      day: 3,
      book: 1,
      unit: 7,
      titleUz: "Savol so'zlari (Wh-), this/that, me/him/her",
      videoIds: ['ul34EYgoFgk', '-d0qQy06NRE', 'k6hHU2cSvWE'],
      grammarSummaryUz:
          "Wh- savollari (What, Where, Who, When, Why, How) gap boshida keladi. Yaqin narsa uchun this/these, uzoq uchun that/those. To'ldiruvchi olmoshlar (me, you, him, her, us, them) fe'l yoki predlogdan keyin keladi.",
      formulas: [
        'Wh- + do/does/is/are + Ega + ...?',
        'This/That (birlik) • These/Those (ko‘plik)',
        'Fe‘l + me / him / her / us / them',
      ],
      examples: [
        TopicExample(
          en: 'Where do you buy this bread? I love it.',
          uz: 'Bu nonni qayerdan olasiz? Menga u juda yoqadi.',
        ),
        TopicExample(
          en: 'Please call me when you see him.',
          uz: 'Uni ko‘rganingizda menga qo‘ng‘iroq qiling.',
        ),
      ],
    ),
    TopicModel(
      id: 8,
      day: 3,
      book: 1,
      unit: 8,
      titleUz: 'There is/are, in/on/under/next to',
      videoIds: ['txdV0wBBsMU', 'tn1Z5WsDhZY', '1RFniJ4qaMc'],
      grammarSummaryUz:
          "Biror joyda narsa borligini aytish uchun birlikda 'There is', ko'plikda 'There are' qo'llaniladi. Joy predloglari: in (ichida), on (ustida), under (tagida), next to (yonida).",
      formulas: [
        'There is + a/an + birlik ot',
        'There are + ko‘plik ot',
        'in / on / under / next to / between',
      ],
      examples: [
        TopicExample(
          en: 'There is a laptop on the table next to the lamp.',
          uz: 'Stol ustida chiroqning yonida noutbuk bor.',
        ),
        TopicExample(
          en: 'There are two chairs under the window.',
          uz: 'Deraza tagida ikkita stul bor.',
        ),
      ],
    ),
    TopicModel(
      id: 9,
      day: 3,
      book: 1,
      unit: 9,
      titleUz: "was/were va noto'g'ri fe'llarga kirish",
      videoIds: ['gYSkMwDBNLk', 'YUiQNv3ihT4'],
      grammarSummaryUz:
          "'To be' ning o'tgan zamoni: I/He/She/It -> was, You/We/They -> were. Noto'g'ri fe'llar o'tgan zamonda -ed olmaydi, maxsus 2-shaklga o'tadi (go -> went, see -> saw, have -> had).",
      formulas: [
        'I/He/She/It + was / wasn‘t',
        'You/We/They + were / weren‘t',
        'go -> went, buy -> bought, make -> made',
      ],
      examples: [
        TopicExample(
          en: 'I was in Samarkand last weekend.',
          uz: 'Men o‘tgan dam olish kuni Samarqandda edim.',
        ),
        TopicExample(
          en: 'We went to the museum and saw ancient art.',
          uz: 'Biz muzeyga bordik va qadimiy san’atni ko‘rdik.',
        ),
      ],
    ),

    // ======================== DAY 4 (BOOK 1) ========================
    TopicModel(
      id: 10,
      day: 4,
      book: 1,
      unit: 10,
      titleUz: "Past Simple (darak, inkor, so'roq)",
      videoIds: ['hrMjAkIN0s8', '-wfCl-wM_fI', 'yZnU1NCXJW4'],
      grammarSummaryUz:
          "Past Simple tugallangan o'tgan ish-harakatni bildiradi. Darakda V2 (to'g'ri fe'llarga -ed), inkorda 'didn't + V1', so'roqda 'Did + Ega + V1?' ishlatiladi.",
      formulas: [
        'Darak: Ega + V2 (worked / went)',
        "Inkor: Ega + didn't + V1",
        'So‘roq: Did + Ega + V1?',
      ],
      examples: [
        TopicExample(
          en: 'Did you finish your homework yesterday?',
          uz: 'Kecha uy vazifangizni tugatdingizmi?',
        ),
        TopicExample(
          en: "She didn't watch TV; she studied English.",
          uz: 'U televizor ko‘rmadi; ingliz tilini o‘rgandi.',
        ),
      ],
    ),
    TopicModel(
      id: 11,
      day: 4,
      book: 1,
      unit: 11,
      titleUz: "can/can't, sifat va ravishlar",
      videoIds: ['rsGYTr6ciIQ', 'wHfh7Dwll_0', 'ZUpKo1TP_dM'],
      grammarSummaryUz:
          "'Can' qobiliyat va ruxsatni bildiradi, barcha shaxslar bilan o'zgarmaydi va undan keyin V1 keladi. Sifat (adjective) otni, ravish (adverb, ko'pincha -ly) fe'lni tasvirlaydi.",
      formulas: [
        "Ega + can / can't + V1",
        'Sifat + ot (a fast car)',
        'Fe‘l + ravish (drive carefully, speak well)',
      ],
      examples: [
        TopicExample(
          en: 'He can speak English fluently, but he cannot drive.',
          uz: 'U ingliz tilida ravon gapira oladi, lekin mashina hayday olmaydi.',
        ),
        TopicExample(
          en: 'She sings very well and writes clearly.',
          uz: 'U juda yaxshi kuylaydi va aniq yozadi.',
        ),
      ],
    ),
    TopicModel(
      id: 12,
      day: 4,
      book: 1,
      unit: 12,
      titleUz: 'some/any, would like',
      videoIds: ['GgVo2MVbQ4M', 'R-3JUtsc72c'],
      grammarSummaryUz:
          "'Some' darak gaplarda va muloyim taklif/iltimoslarda, 'any' esa inkor va oddiy so'roq gaplarda ishlatiladi. 'Would like' (I'd like) xushmuomala tarzda xohlashni bildiradi.",
      formulas: [
        'Darak: some • Inkor/So‘roq: any',
        "I'd like + ot / to + V1",
        'Would you like some tea?',
      ],
      examples: [
        TopicExample(
          en: "I'd like some green tea, please.",
          uz: 'Iltimos, menga biroz ko‘k choy bering.',
        ),
        TopicExample(
          en: "We don't have any sugar left in the kitchen.",
          uz: 'Oshxonada hech qanday shakar qolmadi.',
        ),
      ],
    ),

    // ======================== DAY 5 (BOOK 1 -> BOOK 2) ========================
    TopicModel(
      id: 13,
      day: 5,
      book: 1,
      unit: 13,
      titleUz: 'Present Continuous, Simple vs Continuous',
      videoIds: ['MsrT1z4EuOg', 'jK2soe7d1ZM'],
      grammarSummaryUz:
          "Present Continuous (am/is/are + V-ing) ayni damda davom etayotgan harakatni, Present Simple esa doimiy odat va faktlarni bildiradi.",
      formulas: [
        'Ega + am/is/are + V-ing (now, at the moment)',
        'Simple = odat (every day) vs Continuous = hozir (right now)',
      ],
      examples: [
        TopicExample(
          en: 'I usually wear jeans, but today I am wearing a suit.',
          uz: 'Odatda jinsi kiyaman, lekin bugun kostyum kiyib olganman.',
        ),
        TopicExample(
          en: 'Look! It is raining outside.',
          uz: 'Qarang! Tashqarida yomg‘ir yog‘yapti.',
        ),
      ],
    ),
    TopicModel(
      id: 14,
      day: 5,
      book: 1,
      unit: 14,
      titleUz: 'Kelasi rejalar (be going to)',
      videoIds: ['aDAfkVNIXig', 'sNIoCNU2EKE'],
      grammarSummaryUz:
          "'Be going to + V1' oldindan rejalashtirilgan kelajakdagi niyat va rejalar hamda aniq dalilga asoslangan bashorat uchun ishlatiladi.",
      formulas: [
        'Ega + am/is/are + going to + V1',
        'Are you going to travel this summer?',
      ],
      examples: [
        TopicExample(
          en: 'I am going to complete all 74 Headway lessons.',
          uz: 'Men barcha 74 ta Headway darsini yakunlamoqchiman.',
        ),
        TopicExample(
          en: 'Look at the dark clouds — it is going to rain.',
          uz: 'Qora bulutlarga qarang — yomg‘ir yog‘moqchi.',
        ),
      ],
    ),
    TopicModel(
      id: 15,
      day: 5,
      book: 2,
      unit: 1,
      titleUz: 'to be, egalik, kundalik suhbat',
      videoIds: ['gmtfKg0HHp8', 'nE6gUj8bl6M'],
      grammarSummaryUz:
          "2-kitob (Elementary) boshlanishi: 'to be', egalik olmoshlari (my/your/his/her/our/their) va kundalik tanishuv iboralarini mustahkamlash.",
      formulas: [
        'Nice to meet you. / How are you doing?',
        'Egalik: my, your, his, her, its, our, their',
      ],
      examples: [
        TopicExample(
          en: 'Nice to meet you! What is your phone number?',
          uz: 'Tanishganimdan xursandman! Telefon raqamingiz nechchi?',
        ),
        TopicExample(
          en: 'Our office is near the city center.',
          uz: 'Bizning ofisimiz shahar markaziga yaqin.',
        ),
      ],
    ),

    // ======================== DAY 6 (BOOK 2) ========================
    TopicModel(
      id: 16,
      day: 6,
      book: 2,
      unit: 2,
      titleUz: 'Present Simple (he/she/it, kasblar)',
      videoIds: ['q4wRkhHfVu8', 'POFb6jRY6GI'],
      grammarSummaryUz:
          "Kasblar va kundalik ish tartibini tasvirlashda 3-shaxs birlikda fe'l oxiriga -s/-es/-ies qo'shilish qoidalari (study -> studies, watch -> watches).",
      formulas: [
        'What does he/she do? -> He/She is a ...',
        'work -> works, teach -> teaches, fly -> flies',
      ],
      examples: [
        TopicExample(
          en: 'My uncle flies airplanes and travels around the world.',
          uz: 'Amakim samolyot boshqaradi va dunyo bo‘ylab sayohat qiladi.',
        ),
        TopicExample(
          en: 'She teaches English at a modern university.',
          uz: 'U zamonaviy universitetda ingliz tilidan dars beradi.',
        ),
      ],
    ),
    TopicModel(
      id: 17,
      day: 6,
      book: 2,
      unit: 3,
      titleUz: "Present Simple (savol/inkor, bo'sh vaqt)",
      videoIds: ['xWakS5Q2qTs', 'vZZC9Sb-ewU'],
      grammarSummaryUz:
          "Bo'sh vaqt mashg'ulotlari haqida so'rash va javob berish: do/does yordamchi fe'llari, like/love/hate + V-ing konstruksiyalari.",
      formulas: [
        'What do you do in your free time?',
        'Ega + like / love / enjoy + V-ing',
      ],
      examples: [
        TopicExample(
          en: 'I love reading tech blogs in my free time.',
          uz: 'Bo‘sh vaqtimda texnologiya bloglarini o‘qishni yaxshi ko‘raman.',
        ),
        TopicExample(
          en: "He doesn't like waking up early on Sundays.",
          uz: 'U yakshanba kunlari erta uyg‘onishni yoqtirmaydi.',
        ),
      ],
    ),
    TopicModel(
      id: 18,
      day: 6,
      book: 2,
      unit: 4,
      titleUz: 'There is/are, some/any, artikllar',
      videoIds: ['Wn6VTK7rfa4', 'UY6oRh4cC_4', 'TwPbhZHqIXo'],
      grammarSummaryUz:
          "Aniq narsa uchun 'the', noma'lum birlik ot uchun 'a/an', ko'plik yoki sanalmaydigan otlar uchun 'some/any' ishlatiladi.",
      formulas: [
        'a/an (birinchi marta) -> the (aniq, takroran)',
        'Is there any ...? / Are there any ...?',
      ],
      examples: [
        TopicExample(
          en: 'There is a park nearby. The park has a small lake.',
          uz: 'Yaqin atrofda bog‘ bor. Bog‘da kichik ko‘l bor.',
        ),
        TopicExample(
          en: 'Are there any supermarkets on this street?',
          uz: 'Bu ko‘chada biror supermarket bormi?',
        ),
      ],
    ),

    // ======================== DAY 7 (BOOK 2) ========================
    TopicModel(
      id: 19,
      day: 7,
      book: 2,
      unit: 5,
      titleUz: "can/can't, was/were, could/couldn't",
      videoIds: ['nL8MI_B6sVY', 'YpE9rBTHZgY'],
      grammarSummaryUz:
          "'Could' — 'can' fe'lining o'tgan zamon shakli bo'lib, o'tmishdagi qobiliyatni bildiradi. 'Was/were' o'tmishdagi holatni ko'rsatadi.",
      formulas: [
        "Hozir: can / can't + V1",
        "O'tmish: could / couldn't + V1",
      ],
      examples: [
        TopicExample(
          en: 'When I was five, I could swim very well.',
          uz: 'Besh yoshimda juda yaxshi suza olardim.',
        ),
        TopicExample(
          en: "She couldn't attend the meeting yesterday.",
          uz: 'U kecha yig‘ilishga qatnasha olmadi.',
        ),
      ],
    ),
    TopicModel(
      id: 20,
      day: 7,
      book: 2,
      unit: 6,
      titleUz: "Past Simple (to'g'ri va noto'g'ri fe'llar)",
      videoIds: ['6A7n5RKFa2c', '8DObk8LFwKA'],
      grammarSummaryUz:
          "To'g'ri fe'llarga -ed qo'shiladi (/t/, /d/, /ɪd/ talaffuzi). Noto'g'ri fe'llarning 2-shaklini yodlash zarur (take -> took, write -> wrote, speak -> spoke).",
      formulas: [
        'Regular: work -> worked, study -> studied, stop -> stopped',
        'Irregular: write -> wrote, meet -> met, begin -> began',
      ],
      examples: [
        TopicExample(
          en: 'He wrote an email and sent it an hour ago.',
          uz: 'U bir soat oldin xat yozdi va jo‘natdi.',
        ),
        TopicExample(
          en: 'We studied hard and passed the exam.',
          uz: 'Biz qattiq o‘qidik va imtihondan o‘tdik.',
        ),
      ],
    ),
    TopicModel(
      id: 21,
      day: 7,
      book: 2,
      unit: 7,
      titleUz: "Past Simple (inkor/so'roq), in/at/on",
      videoIds: ['-wfCl-wM_fI', 'UR-5WGOz6BQ'],
      grammarSummaryUz:
          "Vaqt predloglari: 'at' aniq soat bilan (at 8:00, at night), 'on' kun va sanalar bilan (on Monday, on May 5), 'in' oy, yil, fasllar bilan (in 2026, in June).",
      formulas: [
        'at + soat (at 7 pm) | on + kun (on Friday) | in + oy/yil (in 2025)',
        "Did + Ega + V1? / Ega + didn't + V1",
      ],
      examples: [
        TopicExample(
          en: 'Did they arrive on Monday morning at nine?',
          uz: 'Ular dushanba kuni ertalab soat to‘qqizda yetib kelishdimi?',
        ),
        TopicExample(
          en: 'I started learning English in January.',
          uz: 'Men yanvar oyida ingliz tilini o‘rganishni boshladim.',
        ),
      ],
    ),

    // ======================== DAY 8 (BOOK 2) ========================
    TopicModel(
      id: 22,
      day: 8,
      book: 2,
      unit: 8,
      titleUz: 'Sanaladigan/sanalmaydigan otlar, much/many',
      videoIds: ['QW8mUz-vQJw', 'RCC6J4wlw9Q', 'TloXXwIeSMo'],
      grammarSummaryUz:
          "Sanaladigan otlar bilan 'many' (How many books?), sanalmaydigan otlar (water, money, time, information) bilan 'much' (How much water?) ishlatiladi.",
      formulas: [
        'How many + ko‘plik sanaladigan ot?',
        'How much + sanalmaydigan ot?',
        'a lot of -> ikkala tur bilan ham ishlatiladi',
      ],
      examples: [
        TopicExample(
          en: 'How much time do we have before the train leaves?',
          uz: 'Poyezd jo‘nashidan oldin qancha vaqtimiz bor?',
        ),
        TopicExample(
          en: 'How many new words did you learn today?',
          uz: 'Bugun nechta yangi so‘z o‘rgandingiz?',
        ),
      ],
    ),
    TopicModel(
      id: 23,
      day: 8,
      book: 2,
      unit: 9,
      titleUz: "Sifat darajalari, have got, yo'l so'rash",
      videoIds: ['S3Z4isHW-CQ', '4-afuqA10t4', 'OocSpXAP3fk'],
      grammarSummaryUz:
          "Qiyosiy daraja: qisqa sifat + -er than (bigger than), uzun sifat: more + sifat + than. Orttirma daraja: the + -est / the most + sifat. Istisnolar: good -> better -> the best.",
      formulas: [
        'fast -> faster -> the fastest',
        'expensive -> more expensive -> the most expensive',
        'have got / has got = have / has',
      ],
      examples: [
        TopicExample(
          en: 'This road is faster than the old one.',
          uz: 'Bu yo‘l eskisidan tezroq.',
        ),
        TopicExample(
          en: 'Have you got a map? Turn right at the corner.',
          uz: 'Sizda xarita bormi? Burchakdan o‘ngga buriling.',
        ),
      ],
    ),
    TopicModel(
      id: 24,
      day: 8,
      book: 2,
      unit: 10,
      titleUz: 'Present Continuous vs Present Simple',
      videoIds: ['8Me9_nmsK5Q', 'jK2soe7d1ZM'],
      grammarSummaryUz:
          "Vaqtinchalik jarayonlar va hozirgi harakatlar uchun Present Continuous, holat fe'llari (know, want, believe, love) va odatlar uchun Present Simple qo'llaniladi.",
      formulas: [
        'Vaqtinchalik: I am staying at a hotel this week.',
        'Doimiy: I live in Tashkent.',
      ],
      examples: [
        TopicExample(
          en: 'She speaks three languages and is learning a fourth now.',
          uz: 'U uchta tilda gapiradi va hozir to‘rtinchisini o‘rganyapti.',
        ),
        TopicExample(
          en: 'I know the answer, so I am raising my hand.',
          uz: 'Men javobni bilaman, shuning uchun qo‘limni ko‘taryapman.',
        ),
      ],
    ),

    // ======================== DAY 9 (BOOK 2 END) ========================
    TopicModel(
      id: 25,
      day: 9,
      book: 2,
      unit: 11,
      titleUz: 'be going to va kelasi zamon',
      videoIds: ['lRr_M2LNgEg', 'aDAfkVNIXig'],
      grammarSummaryUz:
          "'be going to' rejalarni bildirsa, maqsad ifodalashda 'infinitive of purpose' (to + V1) qo'llaniladi: I'm going to London to study English.",
      formulas: [
        'Ega + am/is/are + going to + V1',
        'Maqsad: ... to + V1 (nimadir qilish uchun)',
      ],
      examples: [
        TopicExample(
          en: 'We are going to visit Bukhara to see the historic sites.',
          uz: 'Biz tarixiy obidalarni ko‘rish uchun Buxoroga bormoqchimiz.',
        ),
        TopicExample(
          en: 'He is going to buy a new laptop next month.',
          uz: 'U kelasi oy yangi noutbuk sotib olmoqchi.',
        ),
      ],
    ),
    TopicModel(
      id: 26,
      day: 9,
      book: 2,
      unit: 12,
      titleUz: 'Present Perfect (ever/never/yet/just)',
      videoIds: ['qteyWMVWkuQ', 'Wm-nn9KxcM0'],
      grammarSummaryUz:
          "Present Perfect (have/has + V3) hayotiy tajriba (ever/never) va hozir bilan bog'liq natijani (just/already/yet) bildiradi.",
      formulas: [
        'Ega + have/has + V3 (past participle)',
        'Have you ever + V3? / I have never + V3',
        'just (hozirgina) • yet (hali, inkor/so‘roqda)',
      ],
      examples: [
        TopicExample(
          en: 'Have you ever been to London?',
          uz: 'Siz hech Londonda bo‘lganmisiz?',
        ),
        TopicExample(
          en: 'I have just finished Book 2 of Headway!',
          uz: 'Men hozirgina Headway 2-kitobini tugatdim!',
        ),
      ],
    ),

    // ======================== DAY 10 (BOOK 3 — PRE-INTERMEDIATE) ========================
    TopicModel(
      id: 27,
      day: 10,
      book: 3,
      unit: 1,
      titleUz: 'Zamonlarni takrorlash, savol turlari',
      videoIds: ['SVctuM55B2A', '80XEEXmkT-E'],
      grammarSummaryUz:
          "3-kitobga kirish: Present, Past va Future zamonlarda savol tuzish tartibi (QUASM: Question word + Auxiliary + Subject + Main verb).",
      formulas: [
        'Wh- + yordamchi fe‘l + Ega + asosiy fe‘l?',
        'Ega savoli (Who called you?) -> yordamchi fe‘l shart emas',
      ],
      examples: [
        TopicExample(
          en: 'Where were you born and what do you do now?',
          uz: 'Qayerda tug‘ilgansiz va hozir nima ish qilasiz?',
        ),
        TopicExample(
          en: 'Who helped you prepare for the interview?',
          uz: 'Intervyuga tayyorlanishda sizga kim yordam berdi?',
        ),
      ],
    ),
    TopicModel(
      id: 28,
      day: 10,
      book: 3,
      unit: 2,
      titleUz: 'Present Simple vs Continuous, have/have got',
      videoIds: ['3_-U78SzHVI', '4-afuqA10t4'],
      grammarSummaryUz:
          "Harakat fe'llari (work, study) Continuous bo'la oladi, lekin holat fe'llari (belong, prefer, understand) odatda Simple shaklida qo'llaniladi. 'Have got' faqat egalikda ishlatiladi, harakatlarda (have breakfast) emas.",
      formulas: [
        'Egalik: I have / I have got a car',
        'Harakat: I have lunch at 1 pm (have got EMAS)',
      ],
      examples: [
        TopicExample(
          en: 'I have breakfast at seven, and I have got a busy schedule.',
          uz: 'Men soat yettida nonushta qilaman va jadvalim tig‘iz.',
        ),
        TopicExample(
          en: 'Do you understand what she is explaining right now?',
          uz: 'U hozir tushuntirayotgan narsani tushunyapsizmi?',
        ),
      ],
    ),
    TopicModel(
      id: 29,
      day: 10,
      book: 3,
      unit: 3,
      titleUz: 'Past Continuous va Past Simple (when/while)',
      videoIds: ['Fz5oGfLsCC0', 't_7oBHw-k-o'],
      grammarSummaryUz:
          "Past Continuous (was/were + V-ing) o'tmishda davom etib turgan fon harakatini, Past Simple esa uni bo'lib qo'ygan qisqa harakatni ifodalaydi.",
      formulas: [
        'While + Past Continuous, Past Simple',
        'Past Continuous + when + Past Simple',
      ],
      examples: [
        TopicExample(
          en: 'While I was reading a book, the phone rang.',
          uz: 'Men kitob o‘qib o‘tirganimda telefon jiringladi.',
        ),
        TopicExample(
          en: 'They were walking home when it started to snow.',
          uz: 'Ular uyga piyoda ketayotganda qor yog‘a boshladi.',
        ),
      ],
    ),

    // ======================== DAY 11 (BOOK 3) ========================
    TopicModel(
      id: 30,
      day: 11,
      book: 3,
      unit: 4,
      titleUz: "Miqdor so'zlari, artikllar (a/an/the)",
      videoIds: ['slMCEjZbnoI', 'QW8mUz-vQJw'],
      grammarSummaryUz:
          "Miqdor so'zlari: some, any, much, many, a lot of, a few (sanaladigan), a little (sanalmaydigan). Artiklsiz (zero article) umumiy tushunchalar bilan ishlatiladi (Life is beautiful).",
      formulas: [
        'a few + ko‘plik ot | a little + sanalmaydigan ot',
        'Zero article: I love music. / Books are useful.',
      ],
      examples: [
        TopicExample(
          en: 'I have a few questions and a little time left.',
          uz: 'Menda bir nechta savol va ozgina vaqt qoldi.',
        ),
        TopicExample(
          en: 'The sun rises in the east every morning.',
          uz: 'Quyosh har kuni ertalab sharqdan chiqadi.',
        ),
      ],
    ),
    TopicModel(
      id: 31,
      day: 11,
      book: 3,
      unit: 5,
      titleUz: 'Gerund (-ing) / Infinitive (to), kelasi zamon',
      videoIds: ['igc2i2Dd4kw', 'lRr_M2LNgEg'],
      grammarSummaryUz:
          "Ba'zi fe'llardan keyin Gerund (enjoy, finish, mind + V-ing), boshqalaridan keyin Infinitive (want, decide, hope + to V1) keladi. Kelasi zamon: will (qaror/va'da), going to (reja), Present Continuous (aniq uchrashuv).",
      formulas: [
        'enjoy / finish / avoid + V-ing',
        'want / decide / promise + to + V1',
        'will (tezkor qaror) vs going to (reja)',
      ],
      examples: [
        TopicExample(
          en: 'She decided to apply for the scholarship.',
          uz: 'U grantga hujjat topshirishga qaror qildi.',
        ),
        TopicExample(
          en: 'I enjoy listening to English podcasts while walking.',
          uz: 'Sayr qilayotganda inglizcha podkastlar tinglashni yoqtiraman.',
        ),
      ],
    ),
    TopicModel(
      id: 32,
      day: 11,
      book: 3,
      unit: 6,
      titleUz: 'Present Perfect (for/since) vs Past Simple',
      videoIds: ['qteyWMVWkuQ', 'jeqx0lT5ubQ'],
      grammarSummaryUz:
          "'For' davomiylikni (for 3 years), 'since' boshlanish nuqtasini (since 2022) ko'rsatadi. Aniq o'tgan vaqt (yesterday, in 2020) bo'lsa faqat Past Simple ishlatiladi.",
      formulas: [
        'Present Perfect + for (davomiylik) / since (boshlanish vaqti)',
        'Past Simple + ago / yesterday / last year / in 2020',
      ],
      examples: [
        TopicExample(
          en: 'I have lived in Tashkent for five years.',
          uz: 'Men besh yildan beri Toshkentda yashayman.',
        ),
        TopicExample(
          en: 'We moved to this neighborhood in 2021.',
          uz: 'Biz bu mahallaga 2021-yilda ko‘chib keldik.',
        ),
      ],
    ),

    // ======================== DAY 12 (BOOK 3) ========================
    TopicModel(
      id: 33,
      day: 12,
      book: 3,
      unit: 7,
      titleUz: 'Sifat va ravish darajalari (as...as)',
      videoIds: ['5tgLgaBrpc8', 'XTLcstoeESo'],
      grammarSummaryUz:
          "Teng qiyoslash uchun 'as + sifat/ravish + as', tengsizlik uchun 'not as ... as' ishlatiladi. Kuchaytiruvchilar: much faster, a bit cheaper.",
      formulas: [
        'as + adj/adv + as (xuddi ... kabi)',
        'not as + adj + as (... chalik emas)',
        'much / far / a lot + comparative',
      ],
      examples: [
        TopicExample(
          en: 'Today is not as cold as yesterday.',
          uz: 'Bugun kechagichalik sovuq emas.',
        ),
        TopicExample(
          en: 'This solution is much simpler than the previous one.',
          uz: 'Bu yechim avvalgisidan ancha oddiyroq.',
        ),
      ],
    ),
    TopicModel(
      id: 34,
      day: 12,
      book: 3,
      unit: 8,
      titleUz: "Modal fe'llar: have to, must, should",
      videoIds: ['dE0mo2SKpVs', 'YX7Dl8ddX_k'],
      grammarSummaryUz:
          "'Must' kuchli shaxsiy majburiyat, 'have to' tashqi qoida/majburiyat, 'don't have to' shart emas, 'mustn't' qat'iy taqiq, 'should' maslahat bildiradi.",
      formulas: [
        'must / have to + V1 (majburiyat)',
        "mustn't (taqiq) ≠ don't have to (shart emas)",
        "should / shouldn't + V1 (maslahat)",
      ],
      examples: [
        TopicExample(
          en: 'You should practice speaking for 15 minutes every day.',
          uz: 'Siz har kuni 15 daqiqa gapirishni mashq qilishingiz kerak.',
        ),
        TopicExample(
          en: "You don't have to pay; the library is free.",
          uz: 'To‘lash shart emas; kutubxona bepul.',
        ),
      ],
    ),
    TopicModel(
      id: 35,
      day: 12,
      book: 3,
      unit: 9,
      titleUz: 'Past Perfect va hikoya zamonlari',
      videoIds: ['2gLU14D5IpU', 'c-1kgDeUXgk'],
      grammarSummaryUz:
          "Past Perfect (had + V3) o'tmishdagi boshqa bir voqeadan OLDIN sodir bo'lib tugagan harakatni ko'rsatadi.",
      formulas: [
        'Ega + had + V3 (before / by the time + Past Simple)',
        'After + Past Perfect, Past Simple',
      ],
      examples: [
        TopicExample(
          en: 'When we reached the station, the train had already left.',
          uz: 'Biz vokzalga yetib borganimizda poyezd allaqachon ketib bo‘lgandi.',
        ),
        TopicExample(
          en: 'She felt confident because she had prepared well.',
          uz: 'U o‘zini ishonchli his qildi, chunki yaxshi tayyorlangan edi.',
        ),
      ],
    ),

    // ======================== DAY 13 (BOOK 3) ========================
    TopicModel(
      id: 36,
      day: 13,
      book: 3,
      unit: 10,
      titleUz: 'Passive Voice (Majhul nisbat)',
      videoIds: ['iCPI-qYF_uA', '1D8zP73lGyI'],
      grammarSummaryUz:
          "Harakatni kim bajargani emas, balki harakatning o'zi yoki obyekti muhim bo'lganda Passive Voice (be + V3) ishlatiladi.",
      formulas: [
        'Present Passive: am/is/are + V3',
        'Past Passive: was/were + V3',
        'Future Passive: will be + V3',
      ],
      examples: [
        TopicExample(
          en: 'English is spoken in more than sixty countries.',
          uz: 'Ingliz tilida oltmishdan ortiq mamlakatda gaplashiladi.',
        ),
        TopicExample(
          en: 'This bridge was built in 1998.',
          uz: 'Bu ko‘prik 1998-yilda qurilgan.',
        ),
      ],
    ),
    TopicModel(
      id: 37,
      day: 13,
      book: 3,
      unit: 11,
      titleUz: 'Present Perfect Continuous vs Simple',
      videoIds: ['Q0N0os25TTo', 'tuVjUbwrSeo'],
      grammarSummaryUz:
          "Present Perfect Continuous (have/has been + V-ing) harakatning davomiyligi va jarayoniga, Present Perfect Simple (have/has + V3) esa natija va miqdorga urg'u beradi.",
      formulas: [
        'Jarayon (How long?): have/has + been + V-ing',
        'Natija (How many?): have/has + V3',
      ],
      examples: [
        TopicExample(
          en: 'I have been studying for two hours.',
          uz: 'Men ikki soatdan beri dars qilyapman.',
        ),
        TopicExample(
          en: 'I have completed three chapters so far.',
          uz: 'Hozirgacha uchta bobni yakunladim.',
        ),
      ],
    ),
    TopicModel(
      id: 38,
      day: 13,
      book: 3,
      unit: 12,
      titleUz: 'First & Second Conditional',
      videoIds: ['GYhA7sYHI3g', 'dTRiW1ArBdg'],
      grammarSummaryUz:
          "First Conditional real kelajak ehtimoli (If + Present Simple, will + V1). Second Conditional xayoliy/noreal hozirgi holat (If + Past Simple, would + V1).",
      formulas: [
        '1st: If + Present Simple, will + V1',
        '2nd: If + Past Simple (were), would + V1',
      ],
      examples: [
        TopicExample(
          en: 'If it rains tomorrow, we will stay indoors.',
          uz: 'Agar ertaga yomg‘ir yog‘sa, biz uyda qolamiz.',
        ),
        TopicExample(
          en: 'If I were you, I would start practicing today.',
          uz: 'Agar sizning o‘rningizda bo‘lsam, mashqni bugun boshlardim.',
        ),
      ],
    ),

    // ======================== DAY 14 (BOOK 4 — INTERMEDIATE) ========================
    TopicModel(
      id: 39,
      day: 14,
      book: 4,
      unit: 1,
      titleUz: "Zamonlar tizimi va yordamchi fe'llar",
      videoIds: ['SVctuM55B2A', 'VV8h7-wAI6Y'],
      grammarSummaryUz:
          "Ingliz tilidagi 3 asosiy yordamchi fe'l: be (Continuous va Passive), do (Simple savol/inkor), have (Perfect). Qisqa javoblar va urg'u berishda ishlatiladi.",
      formulas: [
        'be -> Continuous / Passive',
        'have -> Perfect zamonlar',
        'do/does/did -> Simple savol, inkor va urg‘u',
      ],
      examples: [
        TopicExample(
          en: 'Have you seen the new update? Yes, I have.',
          uz: 'Yangi yangilanishni ko‘rdingizmi? Ha, ko‘rdim.',
        ),
        TopicExample(
          en: 'I really do appreciate your help!',
          uz: 'Yordamingizni chindan ham juda qadrlayman!',
        ),
      ],
    ),
    TopicModel(
      id: 40,
      day: 14,
      book: 4,
      unit: 2,
      titleUz: 'Present zamonlar va Present Passive',
      videoIds: ['cq_iWQ-gyHs', 'Ogu8XEbzAQs'],
      grammarSummaryUz:
          "Present Simple, Present Continuous va ularning majhul shakllari: Present Simple Passive (is/are + V3) va Present Continuous Passive (is/are being + V3).",
      formulas: [
        'Simple Passive: is/are + V3',
        'Continuous Passive: is/are + being + V3',
      ],
      examples: [
        TopicExample(
          en: 'Fresh bread is baked here every morning.',
          uz: 'Bu yerda har kuni ertalab yangi non yopiladi.',
        ),
        TopicExample(
          en: 'The highway is being repaired this week.',
          uz: 'Ushbu hafta avtomobil yo‘li ta’mirlanmoqda.',
        ),
      ],
    ),
    TopicModel(
      id: 41,
      day: 14,
      book: 4,
      unit: 3,
      titleUz: 'Hikoya zamonlari, used to / be used to',
      videoIds: ['5Bww5IjYZDI', '19E1KN2IvQ4'],
      grammarSummaryUz:
          "'Used to + V1' o'tmishdagi, lekin hozir yo'q odatni bildiradi. 'Be used to + V-ing/ot' esa biror narsaga o'rganib qolganlikni ifodalaydi.",
      formulas: [
        'used to + V1 (ilgari qilardim, hozir emas)',
        'be/get used to + V-ing / ot (ko‘nikkan bo‘lish)',
      ],
      examples: [
        TopicExample(
          en: 'I used to drink a lot of soda, but now I drink water.',
          uz: 'Men ilgari ko‘p gazli ichimlik ichardim, hozir esa suv ichaman.',
        ),
        TopicExample(
          en: 'She is used to waking up at six every day.',
          uz: 'U har kuni soat oltida uyg‘onishga o‘rganib qolgan.',
        ),
      ],
    ),

    // ======================== DAY 15 (BOOK 4) ========================
    TopicModel(
      id: 42,
      day: 15,
      book: 4,
      unit: 4,
      titleUz: 'Majburiyat va ruxsat modallari',
      videoIds: ['GcmjPSzbmgg', 'Lta1sfBIXCY'],
      grammarSummaryUz:
          "Ruxsat (can, may, be allowed to), majburiyat (must, have to, be supposed to) va taqiq (mustn't, can't, not allowed to) modallari orasidagi nozik farqlar.",
      formulas: [
        'be allowed to + V1 (ruxsat berilgan)',
        'be supposed to + V1 (kutilgan/belgilangan)',
        'had to + V1 (must/have to ning o‘tgan zamoni)',
      ],
      examples: [
        TopicExample(
          en: 'Visitors are not allowed to take flash photos inside.',
          uz: 'Tashrif buyuruvchilarga ichkarida chaqnoq bilan rasmga olish taqiqlanadi.',
        ),
        TopicExample(
          en: 'We had to reschedule the flight due to fog.',
          uz: 'Tuman sababli reysni boshqa vaqtga ko‘chirishga majbur bo‘ldik.',
        ),
      ],
    ),
    TopicModel(
      id: 43,
      day: 15,
      book: 4,
      unit: 5,
      titleUz: 'Kelasi zamonlar (Future Simple/Continuous)',
      videoIds: ['kbbjbWiAmu0', 'Ws06f4l-970'],
      grammarSummaryUz:
          "Future Continuous (will be + V-ing) kelajakdagi aniq bir paytda davom etayotgan bo'ladigan harakatni bildiradi.",
      formulas: [
        'Future Simple: will + V1',
        'Future Continuous: will be + V-ing (this time tomorrow)',
      ],
      examples: [
        TopicExample(
          en: 'This time tomorrow I will be flying to Istanbul.',
          uz: 'Ertaga shu paytda men Istanbulga uchayotgan bo‘laman.',
        ),
        TopicExample(
          en: "Don't worry, I'll send you the notes tonight.",
          uz: 'Xavotir olmang, bugun kechqurun qaydlarimni yuboraman.',
        ),
      ],
    ),
    TopicModel(
      id: 44,
      day: 15,
      book: 4,
      unit: 6,
      titleUz: 'Relative Clauses (who/which/that/whose)',
      videoIds: ['HTXTkIClexc', 'PUSsEM3mJ-E'],
      grammarSummaryUz:
          "Aniqlovchi ergash gaplar: odamlar uchun who/that, narsalar uchun which/that, egalik uchun whose, joy uchun where. Non-defining gaplarda vergul qo'yiladi va 'that' ishlatilmaydi.",
      formulas: [
        'Defining: The book that/which I bought is great.',
        'Non-defining: My brother, who lives in Berlin, is a designer.',
      ],
      examples: [
        TopicExample(
          en: 'That is the engineer whose app won first place.',
          uz: 'Ilovasi birinchi o‘rinni olgan muhandis ana o‘sha.',
        ),
        TopicExample(
          en: 'Samarkand, which is famous for Registan, attracts many tourists.',
          uz: 'Registoni bilan mashhur bo‘lgan Samarqand ko‘plab sayyohlarni jalb qiladi.',
        ),
      ],
    ),

    // ======================== DAY 16 (BOOK 4) ========================
    TopicModel(
      id: 45,
      day: 16,
      book: 4,
      unit: 7,
      titleUz: 'Present Perfect Simple vs Continuous va Passive',
      videoIds: ['v5T8FzPg_G8'],
      grammarSummaryUz:
          "Present Perfect Passive (have/has been + V3) yaqinda bajarilgan va natijasi ko'rinib turgan majhul harakatni bildiradi.",
      formulas: [
        'Present Perfect Passive: have/has + been + V3',
        'Continuous: have/has + been + V-ing',
      ],
      examples: [
        TopicExample(
          en: 'All the tickets have already been sold.',
          uz: 'Barcha chiptalar allaqachon sotib bo‘lingan.',
        ),
        TopicExample(
          en: 'She has been working on this research since March.',
          uz: 'U mart oyidan beri ushbu tadqiqot ustida ishlamoqda.',
        ),
      ],
    ),
    TopicModel(
      id: 46,
      day: 16,
      book: 4,
      unit: 8,
      titleUz: 'Verb patterns (Gerund vs Infinitive)',
      videoIds: ['8yN5T4Pla58', 'JxYq0JpDk4c'],
      grammarSummaryUz:
          "Remember, forget, stop, try kabi fe'llar Gerund yoki Infinitive olishiga qarab ma'nosini o'zgartiradi (stop smoking = chekishni tashlash; stop to smoke = chekish uchun to'xtash).",
      formulas: [
        'stop + V-ing (odatni to‘xtatish) vs stop + to V1 (maqsad)',
        'remember + V-ing (o‘tmishni eslash) vs remember + to V1 (unutmang)',
      ],
      examples: [
        TopicExample(
          en: 'Remember to lock the door before leaving.',
          uz: 'Chiqishdan oldin eshikni qulflashni unutmang.',
        ),
        TopicExample(
          en: 'I remember meeting her at the conference last year.',
          uz: 'Uni o‘tgan yilgi konferensiyada uchratganimni eslayman.',
        ),
      ],
    ),
    TopicModel(
      id: 47,
      day: 16,
      book: 4,
      unit: 9,
      titleUz: 'Conditionals (0, 1, 2, 3-turlar)',
      videoIds: ['j77ClxVUqw8', 'RR6CNkI6MyM'],
      grammarSummaryUz:
          "0-tur: doimiy haqiqat. 1-tur: real kelajak. 2-tur: noreal hozirgi holat. 3-tur (If + had V3, would have V3): o'tmishdagi afsus va o'zgarmas holat.",
      formulas: [
        '0: If + Present, Present',
        '3rd: If + had + V3, would have + V3',
      ],
      examples: [
        TopicExample(
          en: 'If you heat ice, it melts.',
          uz: 'Agar muzni isitsangiz, u eriydi.',
        ),
        TopicExample(
          en: 'If I had left earlier, I would have caught the bus.',
          uz: 'Agar ertaroq chiqqanimda, avtobusga ulgurgan bo‘lardim.',
        ),
      ],
    ),

    // ======================== DAY 17 (BOOK 4) ========================
    TopicModel(
      id: 48,
      day: 17,
      book: 4,
      unit: 10,
      titleUz: 'Taxmin modallari va Past Perfect Continuous',
      videoIds: ['NidQPWHtnqc', 'dE0mo2SKpVs'],
      grammarSummaryUz:
          "Hozirgi taxmin: must be (shubhasiz), might/may/could be (ehtimol), can't be (bo'lishi mumkin emas). Past Perfect Continuous (had been + V-ing) o'tmishdagi nuqtagacha davom etgan harakatni ko'rsatadi.",
      formulas: [
        "Taxmin: must / might / can't + be / V1",
        'Past Perfect Continuous: had been + V-ing',
      ],
      examples: [
        TopicExample(
          en: 'He has worked for 12 hours — he must be exhausted.',
          uz: 'U 12 soat ishladi — albatta juda charchagan bo‘lsa kerak.',
        ),
        TopicExample(
          en: 'They had been waiting for an hour before the doors opened.',
          uz: 'Eshiklar ochilishidan oldin ular bir soat davomida kutib turishgandi.',
        ),
      ],
    ),
    TopicModel(
      id: 49,
      day: 17,
      book: 4,
      unit: 11,
      titleUz: 'Future Perfect & Future Perfect Continuous',
      videoIds: ['o86r62SMHRk', 'fusUBL0jP1w'],
      grammarSummaryUz:
          "Future Perfect (will have + V3) kelajakdagi aniq vaqtgacha (by tomorrow, by 2030) yakunlanib bo'ladigan ishni, Future Perfect Continuous esa davomiyligini bildiradi.",
      formulas: [
        'by + kelasi vaqt + will have + V3',
        'by + kelasi vaqt + will have been + V-ing',
      ],
      examples: [
        TopicExample(
          en: 'By Day 25, I will have mastered all six Headway books.',
          uz: '25-kunga kelib men barcha oltita Headway kitobini o‘zlashtirib bo‘laman.',
        ),
        TopicExample(
          en: 'By December, she will have been living here for three years.',
          uz: 'Dekabrga kelib uning bu yerda yashayotganiga uch yil to‘ladi.',
        ),
      ],
    ),
    TopicModel(
      id: 50,
      day: 17,
      book: 4,
      unit: 12,
      titleUz: "Reported Speech (O'zlashtirma gap)",
      videoIds: ['fJWyI8lnXOU', '5l8GEaY2Xe8'],
      grammarSummaryUz:
          "Birovning gapini o'tgan zamonda yetkazganda zamon bir qadam orqaga suriladi (Present -> Past, will -> would, can -> could) va olmoshlar o'zgaradi.",
      formulas: [
        'say (that) ... / tell + odam + (that) ...',
        'So‘roq: He asked if/whether + Ega + Fe‘l (darak tartibi)',
      ],
      examples: [
        TopicExample(
          en: 'She told me that she was preparing for IELTS.',
          uz: 'U menga IELTS ga tayyorlanayotganini aytdi.',
        ),
        TopicExample(
          en: 'He asked me where I lived.',
          uz: 'U mendan qayerda yashashimni so‘radi.',
        ),
      ],
    ),

    // ======================== DAY 18 (BOOK 5 — UPPER-INTERMEDIATE) ========================
    TopicModel(
      id: 51,
      day: 18,
      book: 5,
      unit: 1,
      titleUz: 'Barcha zamonlar sharhi va norasmiy nutq',
      videoIds: ['ywU6vog1FXA', 'iCPI-qYF_uA'],
      grammarSummaryUz:
          "5-kitob (Upper-Intermediate): barcha 12 zamonning faol va majhul shakllarini tabiiy kontekstda ajratish hamda og'zaki nutqdagi qisqartmalar (ellipsis: 'Got a minute?').",
      formulas: [
        'Simple (fakt) • Continuous (jarayon) • Perfect (bog‘liqlik)',
        'Norasmiy ellipsis: (Have you) Seen my keys?',
      ],
      examples: [
        TopicExample(
          en: 'Been waiting long? Sorry I got stuck in traffic.',
          uz: 'Uzoq kutdingizmi? Uzr, tirbandlikda qolib ketdim.',
        ),
        TopicExample(
          en: 'The report will have been reviewed by Friday afternoon.',
          uz: 'Hisobot juma tushdan keyinga qadar ko‘rib chiqilgan bo‘ladi.',
        ),
      ],
    ),
    TopicModel(
      id: 52,
      day: 18,
      book: 5,
      unit: 2,
      titleUz: 'Present Perfect Simple/Continuous (chuqur)',
      videoIds: ['Q0N0os25TTo', 'qteyWMVWkuQ'],
      grammarSummaryUz:
          "Tugallangan natija vs hali davom etayotgan yoki yaqinda tugab iz qoldirgan harakat: 'Who has eaten my cake?' (qolmadi) vs 'Who has been eating my cake?' (bir qismi yeyilgan).",
      formulas: [
        'Natija/tugallanish -> Simple (have/has + V3)',
        'Jarayon/iz -> Continuous (have/has been + V-ing)',
      ],
      examples: [
        TopicExample(
          en: 'Why are your hands covered in paint? I have been painting the room.',
          uz: 'Nega qo‘lingiz bo‘yoq? Men xonani bo‘yayotgan edim.',
        ),
        TopicExample(
          en: 'I have painted two walls already.',
          uz: 'Men allaqachon ikkita devorni bo‘yab bo‘ldim.',
        ),
      ],
    ),
    TopicModel(
      id: 53,
      day: 18,
      book: 5,
      unit: 3,
      titleUz: 'Narrative tenses (hikoya zamonlari)',
      videoIds: ['19E1KN2IvQ4', 'QAM5ZJBv27A'],
      grammarSummaryUz:
          "Jonli hikoya aytishda 4 zamon uyg'unligi: Past Simple (asosiy voqealar), Past Continuous (fon), Past Perfect (oldingi voqea), Past Perfect Continuous (oldingi davomiy jarayon).",
      formulas: [
        'Fon: Past Continuous | Asosiy voqea: Past Simple',
        'Oldingi sabab: Past Perfect / Past Perfect Continuous',
      ],
      examples: [
        TopicExample(
          en: 'It was raining heavily and I had been driving for hours when I finally saw the hotel.',
          uz: 'Kuchli yomg‘ir yog‘ayotgandi va men soatlab mashina haydab kelayotganimda nihoyat mehmonxonani ko‘rdim.',
        ),
        TopicExample(
          en: 'He realized he had forgotten his passport at home.',
          uz: 'U pasportini uyda unutib qoldirganini tushundi.',
        ),
      ],
    ),

    // ======================== DAY 19 (BOOK 5) ========================
    TopicModel(
      id: 54,
      day: 19,
      book: 5,
      unit: 4,
      titleUz: 'Embedded Questions, Question Tags, Indirect',
      videoIds: ['OQqyOhgTlCY', 'ZgJWtnoSlE0', 'Dulmfmwp0N8'],
      grammarSummaryUz:
          "Muloyim bilvosita savollarda (Could you tell me..., Do you know...) ikkinchi qism darak tartibida yoziladi. Question Tags tasdiq so'rashda darak -> inkor, inkor -> darak qoidasiga bo'ysunadi.",
      formulas: [
        'Could you tell me where the station is? (is the station EMAS)',
        "You speak English, don't you? / She hasn't called, has she?",
      ],
      examples: [
        TopicExample(
          en: 'Do you know what time the library closes?',
          uz: 'Kutubxona soat nechada yopilishini bilasizmi?',
        ),
        TopicExample(
          en: "That was an inspiring talk, wasn't it?",
          uz: 'Bu juda ilhomlantiruvchi nutq bo‘ldi, shunday emasmi?',
        ),
      ],
    ),
    TopicModel(
      id: 55,
      day: 19,
      book: 5,
      unit: 5,
      titleUz: 'Barcha kelasi zamon shakllari',
      videoIds: ['o86r62SMHRk', 'ehpiRohjRuM'],
      grammarSummaryUz:
          "Kelajakni ifodalovchi 6 usul: Present Simple (jadval), Present Continuous (kelishuv), be going to (niyat), will (qaror/bashorat), Future Continuous (jarayon), Future Perfect (natija).",
      formulas: [
        'Jadval: The train leaves at 6:30.',
        'Kelishuv: I am meeting my mentor tomorrow.',
        'Bashorat: Technology will transform education.',
      ],
      examples: [
        TopicExample(
          en: 'Our flight departs at 9:15 and lands before noon.',
          uz: 'Reys 9:15 da uchadi va tushdan oldin qo‘nadi.',
        ),
        TopicExample(
          en: "I'm seeing the dentist at three o'clock this afternoon.",
          uz: 'Bugun tushdan keyin soat uchda tish shifokori qabulidaman.',
        ),
      ],
    ),
    TopicModel(
      id: 56,
      day: 19,
      book: 5,
      unit: 6,
      titleUz: 'Miqdor ifodalari (few/a few/little/a little)',
      videoIds: ['hHKZlMmjHko', 'iFTrQy_3-O8'],
      grammarSummaryUz:
          "'a few' / 'a little' — ijobiy (oz bo'lsa-da, yetarli). 'few' / 'little' (artiklsiz) — salbiy (juda kam, deyarli yo'q).",
      formulas: [
        'a few (biroz bor, ijobiy) vs few (juda kam, salbiy)',
        'a little (ozgina bor) vs little (deyarli yo‘q)',
      ],
      examples: [
        TopicExample(
          en: 'I have a few close friends who always support me.',
          uz: 'Meni doim qo‘llab-quvvatlaydigan bir nechta yaqin do‘stlarim bor.',
        ),
        TopicExample(
          en: 'There is little hope of finishing without a clear plan.',
          uz: 'Aniq rejasiz tugatishga umid juda kam.',
        ),
      ],
    ),

    // ======================== DAY 20 (BOOK 5) ========================
    TopicModel(
      id: 57,
      day: 20,
      book: 5,
      unit: 7,
      titleUz: "Modal fe'llar va ekvivalentlari (needn't have)",
      videoIds: ['aM9ysuix5W4', 'kX8ZfCXVdKA'],
      grammarSummaryUz:
          "'Didn't need to + V1' — shart emas edi (va qilinmadi). 'Needn't have + V3' — shart emas edi, lekin behudaga qilib qo'yildi!",
      formulas: [
        "needn't have + V3 (qilish shart emas edi, lekin qildingiz)",
        "didn't need to + V1 (shart emas edi)",
      ],
      examples: [
        TopicExample(
          en: "You needn't have brought an umbrella — it's sunny all day!",
          uz: 'Soyabon olib kelishingiz shart emas edi — kun bo‘yi quyoshli!',
        ),
        TopicExample(
          en: "We didn't need to wait because we booked online.",
          uz: 'Onlayn band qilganimiz uchun kutishimizga hojat qolmadi.',
        ),
      ],
    ),
    TopicModel(
      id: 58,
      day: 20,
      book: 5,
      unit: 8,
      titleUz: 'Relative Clauses va Participle Clauses',
      videoIds: ['r4TiUSvrZUw', '4OXATc8iQpE'],
      grammarSummaryUz:
          "Participle Clauses gapni ixcham va akademik qiladi: faol ma'noda V-ing (Sitting by the window...), majhul ma'noda V3 (Built in 1920...).",
      formulas: [
        'Faol qisqartirish: The man sitting over there is my boss.',
        'Majhul qisqartirish: The email sent yesterday was urgent.',
      ],
      examples: [
        TopicExample(
          en: 'Written in clear English, the guide is easy to follow.',
          uz: 'Tushunarli ingliz tilida yozilgan bu qo‘llanmaga amal qilish oson.',
        ),
        TopicExample(
          en: 'Students practicing daily make much faster progress.',
          uz: 'Har kuni mashq qiladigan talabalar ancha tez o‘sishga erishadilar.',
        ),
      ],
    ),
    TopicModel(
      id: 59,
      day: 20,
      book: 5,
      unit: 9,
      titleUz: 'Odatlarni ifodalash (used to/would/be used to)',
      videoIds: ['5Bww5IjYZDI', 'z_gZh4bqGwU'],
      grammarSummaryUz:
          "O'tmishdagi takroriy harakatlar uchun 'used to' va 'would' ishlatiladi, lekin holat fe'llari (live, be, love) bilan faqat 'used to' keladi ('would live' emas).",
      formulas: [
        'O‘tmish odati (harakat): used to / would + V1',
        'O‘tmish holati: faqat used to + V1',
        'Hozirgi g‘ashlik odati: He is always losing his keys!',
      ],
      examples: [
        TopicExample(
          en: 'Every summer we would visit our grandparents in the mountains.',
          uz: 'Har yozda tog‘dagi bobo-buvimiznikiga borardik.',
        ),
        TopicExample(
          en: 'I used to live in a small town before university.',
          uz: 'Universitetdan oldin kichik shaharchada yashardim.',
        ),
      ],
    ),

    // ======================== DAY 21 (BOOK 5) ========================
    TopicModel(
      id: 60,
      day: 21,
      book: 5,
      unit: 10,
      titleUz: "O'tmishdagi modal fe'llar (Modal Perfect)",
      videoIds: ['-qzjQtwLMYs', 'SpubCYknHMQ'],
      grammarSummaryUz:
          "O'tmish haqida xulosa va tanqid: must have V3 (shubhasiz qilgan), can't have V3 (qilgan bo'lishi mumkin emas), might have V3 (balki qilgandir), should have V3 (qilishi kerak edi, lekin qilmadi).",
      formulas: [
        "must / might / can't + have + V3 (o'tmish taxmini)",
        "should / shouldn't + have + V3 (o'tmish afsusi/tanqidi)",
      ],
      examples: [
        TopicExample(
          en: 'The streets are wet; it must have rained last night.',
          uz: 'Ko‘chalar ho‘l; kecha tunda albatta yomg‘ir yog‘gan bo‘lsa kerak.',
        ),
        TopicExample(
          en: 'You should have backed up your files before the update.',
          uz: 'Yangilanishdan oldin fayllaringizni zaxiralab qo‘yishingiz kerak edi.',
        ),
      ],
    ),
    TopicModel(
      id: 61,
      day: 21,
      book: 5,
      unit: 11,
      titleUz: 'I wish / If only va Mixed Conditionals',
      videoIds: ['6Yt2mYIktCs', 'MoVzwtdiGTw'],
      grammarSummaryUz:
          "Hozirgi afsus: I wish + Past Simple. O'tmish afsusi: I wish + Past Perfect (had V3). Mixed Conditional: o'tmishdagi shartning hozirgi natijasi (If + had V3, would + V1).",
      formulas: [
        'Hozirga afsus: I wish I knew the answer.',
        'O‘tmishga afsus: If only I had started earlier!',
        'Mixed: If I had studied medicine, I would be a doctor now.',
      ],
      examples: [
        TopicExample(
          en: 'I wish I had more time to read novels.',
          uz: 'Qaniydi roman o‘qishga ko‘proq vaqtim bo‘lsa.',
        ),
        TopicExample(
          en: 'If she had taken that job, she would be living in Tokyo now.',
          uz: 'Agar u o‘sha ishga kirganida, hozir Tokioda yashayotgan bo‘lardi.',
        ),
      ],
    ),
    TopicModel(
      id: 62,
      day: 21,
      book: 5,
      unit: 12,
      titleUz: 'Artikllar va determinerlar (both/either/neither)',
      videoIds: ['0uU9VH2p67Y', 'slMCEjZbnoI'],
      grammarSummaryUz:
          "Ikkita narsa haqida: 'both' (ikkalasi ham -> ko'plik), 'either' (ikkalasidan biri -> birlik), 'neither' (ikkalasi ham emas -> darak gapda inkor ma'no).",
      formulas: [
        'both + ko‘plik ot (both options are good)',
        'either / neither + birlik ot (neither answer is right)',
      ],
      examples: [
        TopicExample(
          en: 'Both apps are fast, and neither requires a subscription.',
          uz: 'Ikkala ilova ham tez ishlaydi va ikkalasi ham obuna talab qilmaydi.',
        ),
        TopicExample(
          en: 'You can choose either British or American pronunciation.',
          uz: 'Siz Britaniya yoki Amerika talaffuzidan birini tanlashingiz mumkin.',
        ),
      ],
    ),

    // ======================== DAY 22 (BOOK 6 — ADVANCED) ========================
    TopicModel(
      id: 63,
      day: 22,
      book: 6,
      unit: 1,
      titleUz: 'Zamonlar tizimi va Reflexive pronouns',
      videoIds: ['l2hr60OdoAI', 'w4e2YVU5vbk'],
      grammarSummaryUz:
          "6-kitob (Advanced): o'zlik olmoshlari (myself, yourself, themselves) harakat egaga qaytishini yoki urg'uni bildiradi. 'Each other' o'zaro harakatni bildiradi.",
      formulas: [
        'by myself = yolg‘iz o‘zim',
        'Reflexive (themselves) ≠ Reciprocal (each other)',
      ],
      examples: [
        TopicExample(
          en: 'He taught himself programming using online courses.',
          uz: 'U onlayn kurslar orqali dasturlashni mustaqil o‘rgandi.',
        ),
        TopicExample(
          en: 'The two founders congratulated each other on the launch.',
          uz: 'Ikki asoschi loyiha ishga tushishi bilan bir-birini tabrikladi.',
        ),
      ],
    ),
    TopicModel(
      id: 64,
      day: 22,
      book: 6,
      unit: 2,
      titleUz: 'Murakkab ravishlar va sifat birikmalari',
      videoIds: ['ZUpKo1TP_dM', '5tgLgaBrpc8'],
      grammarSummaryUz:
          "Darajalanadigan sifatlar bilan 'very/extremely', ekstremal sifatlar (exhausted, brilliant, freezing) bilan 'absolutely/utterly/completely' ishlatiladi.",
      formulas: [
        'very tired -> absolutely exhausted',
        'Qo‘shma sifatlar: well-known, fast-paced, time-saving',
      ],
      examples: [
        TopicExample(
          en: 'Her presentation was absolutely brilliant and well-structured.',
          uz: 'Uning taqdimoti nihoyatda ajoyib va puxta tuzilgan edi.',
        ),
        TopicExample(
          en: 'Working in a fast-paced environment sharpens your skills.',
          uz: 'Tezkor muhitda ishlash ko‘nikmalaringizni charxlaydi.',
        ),
      ],
    ),
    TopicModel(
      id: 65,
      day: 22,
      book: 6,
      unit: 3,
      titleUz: "Verb patterns (murakkab -ing va to fe'llari)",
      videoIds: ['igc2i2Dd4kw', '8yN5T4Pla58'],
      grammarSummaryUz:
          "Advanced fe'l qoliplari: predlog + V-ing (look forward to meeting, insist on paying), regret + V-ing (o'tmishdan afsus) vs regret + to inform (afsus bilan xabar bermoq).",
      formulas: [
        'look forward to + V-ing | object to + V-ing',
        'regret + V-ing (afsuslanmoq) vs regret + to say (afsus bilan aytmoq)',
      ],
      examples: [
        TopicExample(
          en: 'I look forward to hearing from you soon.',
          uz: 'Tez orada sizdan javob eshitishni intiqlik bilan kutaman.',
        ),
        TopicExample(
          en: 'We regret to inform you that the flight is delayed.',
          uz: 'Afsus bilan ma’lum qilamizki, reys kechiktirildi.',
        ),
      ],
    ),

    // ======================== DAY 23 (BOOK 6) ========================
    TopicModel(
      id: 66,
      day: 23,
      book: 6,
      unit: 4,
      titleUz: "Modal fe'llar va Causative (have sth done)",
      videoIds: ['-qzjQtwLMYs', 'VqksqIN109Y'],
      grammarSummaryUz:
          "Causative (have/get + object + V3) — biror ishni o'zingiz emas, boshqa mutaxassisga qildirishni bildiradi (I had my car repaired).",
      formulas: [
        'Ega + have/get + narsa + V3',
        'make + odam + V1 (majburlamoq) | let + odam + V1 (ruxsat bermoq)',
      ],
      examples: [
        TopicExample(
          en: 'I need to have my laptop repaired before the deadline.',
          uz: 'Muddatdan oldin noutbukimni ta’mirlatishim kerak.',
        ),
        TopicExample(
          en: 'She got her passport renewed in just three days.',
          uz: 'U pasportini bor-yo‘g‘i uch kunda yangilatib oldi.',
        ),
      ],
    ),
    TopicModel(
      id: 67,
      day: 23,
      book: 6,
      unit: 5,
      titleUz: 'Takrorlanishdan qochish (so do I / neither)',
      videoIds: ['EwTazaFX6LY', '4ienRb7SshE'],
      grammarSummaryUz:
          "Darak gapga qo'shilish: 'So + yordamchi + Ega' (So do I). Inkor gapga qo'shilish: 'Neither/Nor + yordamchi + Ega' (Neither have I). Shuningdek, 'one/ones' va 'do so' o'rinbosarlari.",
      formulas: [
        'Darak: I love coffee. -> So do I.',
        'Inkor: I haven‘t been there. -> Neither have I.',
      ],
      examples: [
        TopicExample(
          en: 'She can speak German, and so can her younger sister.',
          uz: 'U nemis tilida gapira oladi, singlisi ham shunday.',
        ),
        TopicExample(
          en: "I didn't expect the test to be so easy, and neither did they.",
          uz: 'Men test bunchalik oson bo‘lishini kutmagandim, ular ham.',
        ),
      ],
    ),
    TopicModel(
      id: 68,
      day: 23,
      book: 6,
      unit: 6,
      titleUz: "Urg'u berish: Inversion va Cleft sentences",
      videoIds: ['0FbMlCMzDz4', 'dnH5S_7juNk'],
      grammarSummaryUz:
          "Inkor ravish (Never, Rarely, Not only, Little) gap boshiga chiqsa, so'roq tartibi (Inversion) qo'llaniladi. Cleft sentences (It is ... that / What I need is ...) ma'lum bo'lakka urg'u beradi.",
      formulas: [
        'Never have I seen ... / Not only did he ..., but he also ...',
        'What + Ega + Fe‘l + is/was + urg‘uli qism',
      ],
      examples: [
        TopicExample(
          en: 'Never have I seen such a breathtaking sunrise.',
          uz: 'Men hech qachon bunchalik hayratlanarli quyosh chiqishini ko‘rmaganman.',
        ),
        TopicExample(
          en: 'What motivates me most is seeing steady progress.',
          uz: 'Meni eng ko‘p ruhlantiradigan narsa — barqaror o‘sishni ko‘rish.',
        ),
      ],
    ),

    // ======================== DAY 24 (BOOK 6) ========================
    TopicModel(
      id: 69,
      day: 24,
      book: 6,
      unit: 7,
      titleUz: 'Real/unreal zamonlar (wish/would rather/had better)',
      videoIds: ['XiVJpyX5W48', '4NFu5zznbss'],
      grammarSummaryUz:
          "'It's high time + Past Simple' (allaqachon vaqti keldi), 'would rather + odam + Past Simple' (afzal ko'raman), 'had better + V1' (yaxshisi shunday qiling — ogohlantirish).",
      formulas: [
        "It's time we left. (ketish vaqti keldi)",
        "I'd rather you didn't tell anyone.",
        "You'd better hurry or we'll miss the flight.",
      ],
      examples: [
        TopicExample(
          en: "It's high time we started preparing for the final exam.",
          uz: 'Yakuniy imtihonga tayyorlanishni boshlashning ayni vaqti keldi.',
        ),
        TopicExample(
          en: "You had better save your progress before closing the app.",
          uz: 'Ilovani yopishdan oldin natijangizni saqlab qo‘yganingiz ma’qul.',
        ),
      ],
    ),
    TopicModel(
      id: 70,
      day: 24,
      book: 6,
      unit: 8,
      titleUz: 'Relatives va Participle Clauses (murakkab)',
      videoIds: ['HTXTkIClexc', 'VRX07OfV3bE'],
      grammarSummaryUz:
          "Rasmiy uslubda predlog nisbiy olmoshdan oldin keladi (in which, to whom). Perfect Participle (Having + V3) bir harakat tugagach ikkinchisi boshlanganini bildiradi.",
      formulas: [
        'Having + V3, Ega + Past Simple',
        'the person to whom I spoke / the year in which it began',
      ],
      examples: [
        TopicExample(
          en: 'Having completed the course, she applied for a global role.',
          uz: 'Kursni yakunlab bo‘lgach, u xalqaro lavozimga ariza topshirdi.',
        ),
        TopicExample(
          en: 'The conference at which we met was held in Vienna.',
          uz: 'Biz uchrashgan konferensiya Venada o‘tkazilgan edi.',
        ),
      ],
    ),
    TopicModel(
      id: 71,
      day: 24,
      book: 6,
      unit: 9,
      titleUz: "Bog'lovchilar va Discourse markers (although/despite)",
      videoIds: ['l1p-bvf947I', '9Jjr48vbq3c'],
      grammarSummaryUz:
          "'Although / Even though' dan keyin to'liq gap (Ega + Fe'l), 'Despite / In spite of' dan keyin esa ot, V-ing yoki 'the fact that' keladi.",
      formulas: [
        'Although / Even though + Ega + Fe‘l',
        'Despite / In spite of + ot / V-ing',
      ],
      examples: [
        TopicExample(
          en: 'Although he was tired, he finished the daily mission.',
          uz: 'Charchagan bo‘lsa-da, u kunlik topshiriqni yakunladi.',
        ),
        TopicExample(
          en: 'Despite the heavy rain, the team arrived on time.',
          uz: 'Kuchli yomg‘irga qaramay, jamoa o‘z vaqtida yetib keldi.',
        ),
      ],
    ),

    // ======================== DAY 25 (BOOK 6 END) ========================
    TopicModel(
      id: 72,
      day: 25,
      book: 6,
      unit: 10,
      titleUz: 'Faktlarni uzoqlashtirish (It is said that / Advanced Passive)',
      videoIds: ['6XMkL8PYoE0', '3FDketJCZJ4'],
      grammarSummaryUz:
          "Akademik va jurnalistik uslubda fikrni betaraf berish: 'It is believed/said/reported that ...' yoki 'Ega + is believed to + V1 / have V3'.",
      formulas: [
        'It is said/believed that + gap',
        'Ega + is/are thought to + V1 (hozir) / to have + V3 (o‘tmish)',
      ],
      examples: [
        TopicExample(
          en: 'It is widely believed that bilingualism boosts memory.',
          uz: 'Ikki tillilik xotirani kuchaytirishi keng e’tirof etiladi.',
        ),
        TopicExample(
          en: 'The manuscript is thought to have been written in 1450.',
          uz: 'Qo‘lyozma 1450-yilda yozilgan deb taxmin qilinadi.',
        ),
      ],
    ),
    TopicModel(
      id: 73,
      day: 25,
      book: 6,
      unit: 11,
      titleUz: 'Future in the Past (was going to / would)',
      videoIds: ['lnpzmr7GSRY'],
      grammarSummaryUz:
          "O'tmish nuqtai nazaridan kelajakdagi reja yoki taqdirni aytish: 'was/were going to + V1' (rejalashtirgandim, lekin o'zgardi), 'would + V1' (keyinchalik shunday bo'ldi), 'was about to + V1' (ayni qilmoqchi edim).",
      formulas: [
        'was/were going to + V1 (amalga oshmagan reja)',
        'was/were about to + V1 (ayni boshlamoqchi edim)',
        'would + V1 (kelgusidagi natija)',
      ],
      examples: [
        TopicExample(
          en: 'I was going to call you, but my battery died.',
          uz: 'Sizga qo‘ng‘iroq qilmoqchi edim, lekin batareyam o‘chib qoldi.',
        ),
        TopicExample(
          en: 'Little did she know that this decision would change her life.',
          uz: 'U bu qaror hayotini o‘zgartirishini hali bilmas edi.',
        ),
      ],
    ),
    TopicModel(
      id: 74,
      day: 25,
      book: 6,
      unit: 12,
      titleUz: "Murakkab bog'lovchilar, Phrasal Verbs, yakuniy takrorlash",
      videoIds: ['JvPmwo2Liq8', '1B3g4TULsXQ'],
      grammarSummaryUz:
          "Yakuniy C1 marra! Phrasal verbs (carry out, come up with, put off, catch up with) va akademik bog'lovchilar (moreover, nevertheless, consequently, whereas) yordamida ravon nutq va yozuv.",
      formulas: [
        'Qo‘shimcha: Moreover / Furthermore',
        'Qarama-qarshilik: Nevertheless / Whereas / Nonetheless',
        'Phrasal verbs: come up with (o‘ylab topmoq), carry out (bajarmoq)',
      ],
      examples: [
        TopicExample(
          en: 'The task seemed daunting; nevertheless, we carried it out brilliantly.',
          uz: 'Vazifa qiyindek tuyuldi; shunga qaramay, biz uni a’lo darajada bajardik.',
        ),
        TopicExample(
          en: 'She came up with an innovative idea to automate the workflow.',
          uz: 'U ish jarayonini avtomatlashtirish uchun innovatsion g‘oya o‘ylab topdi.',
        ),
      ],
    ),
  ];

  static TopicModel byId(int id) {
    return topics.firstWhere((t) => t.id == id, orElse: () => topics.first);
  }

  static List<TopicModel> byDay(int day) {
    return topics.where((t) => t.day == day).toList();
  }

  static List<TopicModel> byBook(int book) {
    return topics.where((t) => t.book == book).toList();
  }
}
