import 'models/vocab_card_model.dart';

/// High-frequency English-Uzbek vocabulary cards distributed across
/// Headway Books 1 to 6 (Beginner to Advanced).
class VocabSeed {
  VocabSeed._();

  static List<VocabCardModel> buildInitialDeck() {
    return _rawWords.asMap().entries.map((entry) {
      final i = entry.key;
      final item = entry.value;
      return VocabCardModel(
        id: 'seed_v_${i + 1}',
        word: item.word,
        translationUz: item.uz,
        exampleEn: item.en,
        exampleUz: item.exUz,
        book: item.book,
        topicId: item.topicId,
        partOfSpeech: item.pos,
        phonetic: item.phonetic,
      );
    }).toList();
  }

  static const List<_RawWord> _rawWords = [
    // ==================== BOOK 1 (Beginner, Topics 1-14) ====================
    _RawWord('morning', 'ertalab', 'Good morning! How are you today?', 'Xayrli tong! Bugun qalaysiz?', 1, 1, 'ot', '/ˈmɔːrnɪŋ/'),
    _RawWord('student', 'talaba, o‘quvchi', 'I am a first-year university student.', 'Men birinchi kurs universitet talabasiman.', 1, 1, 'ot', '/ˈstjuːdənt/'),
    _RawWord('number', 'raqam, son', 'What is your phone number?', 'Telefon raqamingiz nechchi?', 1, 1, 'ot', '/ˈnʌmbər/'),
    _RawWord('country', 'mamlakat', 'Uzbekistan is a sunny country.', 'O‘zbekiston quyoshli mamlakat.', 1, 2, 'ot', '/ˈkʌntri/'),
    _RawWord('engineer', 'muhandis', 'Her brother is a software engineer.', 'Uning akasi dasturiy muhandis.', 1, 2, 'ot', '/ˌendʒɪˈnɪər/'),
    _RawWord('tired', 'charchagan', 'Are you tired after work?', 'Ishdan keyin charchadingizmi?', 1, 3, 'sifat', '/ˈtaɪərd/'),
    _RawWord('family', 'oila', 'My family lives in a quiet neighborhood.', 'Oilam tinch mahallada yashaydi.', 1, 4, 'ot', '/ˈfæməli/'),
    _RawWord('office', 'ofis, idora', 'Our office opens at nine o‘clock.', 'Bizning ofisimiz soat to‘qqizda ochiladi.', 1, 4, 'ot', '/ˈɒfɪs/'),
    _RawWord('breakfast', 'nonushta', 'I usually have breakfast at seven.', 'Men odatda soat yettida nonushta qilaman.', 1, 5, 'ot', '/ˈbrekfəst/'),
    _RawWord('language', 'til', 'English is an international language.', 'Ingliz tili — xalqaro til.', 1, 5, 'ot', '/ˈlæŋɡwɪdʒ/'),
    _RawWord('always', 'har doim', 'She always arrives on time.', 'U har doim o‘z vaqtida keladi.', 1, 6, 'ravish', '/ˈɔːlweɪz/'),
    _RawWord('never', 'hech qachon', 'He never drinks coffee at night.', 'U kechasi hech qachon qahva ichmaydi.', 1, 6, 'ravish', '/ˈnevər/'),
    _RawWord('question', 'savol', 'Can I ask you a quick question?', 'Sizga qisqa savol bersam bo‘ladimi?', 1, 7, 'ot', '/ˈkwestʃən/'),
    _RawWord('kitchen', 'oshxona', 'There is a big table in the kitchen.', 'Oshxonada katta stol bor.', 1, 8, 'ot', '/ˈkɪtʃɪn/'),
    _RawWord('window', 'deraza', 'Please open the window for fresh air.', 'Toza havo uchun derazani oching.', 1, 8, 'ot', '/ˈwɪndəʊ/'),
    _RawWord('weekend', 'dam olish kunlari', 'We visited our friends last weekend.', 'O‘tgan dam olish kunlari do‘stlarimiznikiga bordik.', 1, 9, 'ot', '/ˌwiːkˈend/'),
    _RawWord('yesterday', 'kecha', 'I finished three lessons yesterday.', 'Kecha uchta darsni yakunladim.', 1, 10, 'ravish', '/ˈjestədeɪ/'),
    _RawWord('fluently', 'ravon tarzda', 'He can speak English fluently.', 'U ingliz tilida ravon gapira oladi.', 1, 11, 'ravish', '/ˈfluːəntli/'),
    _RawWord('carefully', 'ehtiyotkorlik bilan', 'Read the instructions carefully.', 'Ko‘rsatmalarni diqqat bilan o‘qing.', 1, 11, 'ravish', '/ˈkeəfəli/'),
    _RawWord('bottle', 'shisha idish', "I'd like a bottle of cold water.", 'Menga bir shisha sovuq suv bering.', 1, 12, 'ot', '/ˈbɒtl/'),
    _RawWord('weather', 'ob-havo', 'The weather is warm and sunny today.', 'Bugun ob-havo iliq va quyoshli.', 1, 13, 'ot', '/ˈweðər/'),
    _RawWord('plan', 'reja', 'What are your plans for next week?', 'Kelasi hafta uchun rejalaringiz qanday?', 1, 14, 'ot', '/plæn/'),

    // ==================== BOOK 2 (Elementary, Topics 15-26) ====================
    _RawWord('neighbor', 'qo‘shni', 'Our new neighbor is very friendly.', 'Yangi qo‘shnimiz juda samimiy.', 2, 15, 'ot', '/ˈneɪbər/'),
    _RawWord('journalist', 'jurnalist', 'She works as a journalist for a newspaper.', 'U gazetada jurnalist bo‘lib ishlaydi.', 2, 16, 'ot', '/ˈdʒɜːrnəlɪst/'),
    _RawWord('pilot', 'uchuvchi', 'A pilot flies passengers safely across continents.', 'Uchuvchi yo‘lovchilarni qit’alar bo‘ylab xavfsiz olib uchadi.', 2, 16, 'ot', '/ˈpaɪlət/'),
    _RawWord('hobby', 'sevimli mashg‘ulot', 'Photography is my favorite weekend hobby.', 'Fotografiya mening sevimli mashg‘ulotim.', 2, 17, 'ot', '/ˈhɒbi/'),
    _RawWord('relax', 'dam olmoq', 'I listen to soft music to relax.', 'Dam olish uchun sokin musiqa tinglayman.', 2, 17, 'fe‘l', '/rɪˈlæks/'),
    _RawWord('furniture', 'mebel', 'They bought modern furniture for the flat.', 'Ular kvartira uchun zamonaviy mebel olishdi.', 2, 18, 'ot', '/ˈfɜːrnɪtʃər/'),
    _RawWord('supermarket', 'supermarket', 'Is there a supermarket near your house?', 'Uyingiz yaqinida supermarket bormi?', 2, 18, 'ot', '/ˈsuːpəmɑːkɪt/'),
    _RawWord('childhood', 'bolalik', 'He had a very happy childhood.', 'Uning bolaligi juda baxtli o‘tgan.', 2, 19, 'ot', '/ˈtʃaɪldhʊd/'),
    _RawWord('brilliant', 'a’lo, iqtidorli', 'She had a brilliant idea for the project.', 'Unda loyiha uchun ajoyib g‘oya bor edi.', 2, 19, 'sifat', '/ˈbrɪljənt/'),
    _RawWord('journey', 'safar, sayohat', 'The train journey took four hours.', 'Poyezd safari to‘rt soat davom etdi.', 2, 20, 'ot', '/ˈdʒɜːrni/'),
    _RawWord('discover', 'kashf qilmoq', 'Tourists love to discover hidden cafes.', 'Sayyohlar yashirin kafelarni kashf qilishni yaxshi ko‘rishadi.', 2, 20, 'fe‘l', '/dɪˈskʌvər/'),
    _RawWord('arrive', 'yetib kelmoq', 'The flight arrived ten minutes early.', 'Reys o‘n daqiqa erta yetib keldi.', 2, 21, 'fe‘l', '/əˈraɪv/'),
    _RawWord('recipe', 'retsept', 'Could you share your plov recipe?', 'Palov retseptingiz bilan bo‘lisha olasizmi?', 2, 22, 'ot', '/ˈresəpi/'),
    _RawWord('ingredient', 'masalliq', 'Fresh vegetables are the key ingredient.', 'Yangi sabzavotlar asosiy masalliqdir.', 2, 22, 'ot', '/ɪnˈɡriːdiənt/'),
    _RawWord('crowded', 'gavjum', 'The metro is crowded during rush hour.', 'Tig‘iz vaqtda metro gavjum bo‘ladi.', 2, 23, 'sifat', '/ˈkraʊdɪd/'),
    _RawWord('comfortable', 'qulay', 'These running shoes are very comfortable.', 'Bu yugurish oyoq kiyimlari juda qulay.', 2, 23, 'sifat', '/ˈkʌmftəbl/'),
    _RawWord('direction', 'yo‘nalish', 'Excuse me, could you give me directions?', 'Kechirasiz, yo‘lni ko‘rsatib yubora olasizmi?', 2, 23, 'ot', '/dəˈrekʃn/'),
    _RawWord('prepare', 'tayyorlanmoq', 'We are preparing for our final presentation.', 'Biz yakuniy taqdimotimizga tayyorlanyapmiz.', 2, 24, 'fe‘l', '/prɪˈpeər/'),
    _RawWord('suitcase', 'chamadon', 'I am going to pack my suitcase tonight.', 'Bugun kechqurun chamadonimni yig‘moqchiman.', 2, 25, 'ot', '/ˈsuːtkeɪs/'),
    _RawWord('experience', 'tajriba', 'Living abroad is an unforgettable experience.', 'Chet elda yashash unutilmas tajribadir.', 2, 26, 'ot', '/ɪkˈspɪəriəns/'),

    // ==================== BOOK 3 (Pre-Intermediate, Topics 27-38) ====================
    _RawWord('background', 'kelib chiqish, tajriba', 'Tell me about your educational background.', 'Ta’limingiz va tajribangiz haqida aytib bering.', 3, 27, 'ot', '/ˈbækɡraʊnd/'),
    _RawWord('colleague', 'hamkasb', 'My colleague helped me debug the code.', 'Hamkasbim kodni tuzatishda yordam berdi.', 3, 28, 'ot', '/ˈkɒliːɡ/'),
    _RawWord('routine', 'kun tartibi', 'A healthy morning routine boosts focus.', 'Sog‘lom ertalabki tartib diqqatni oshiradi.', 3, 28, 'ot', '/ruːˈtiːn/'),
    _RawWord('suddenly', 'to‘satdan', 'Suddenly, the lights went out during dinner.', 'Kechki ovqat paytida to‘satdan chiroq o‘chdi.', 3, 29, 'ravish', '/ˈsʌdənli/'),
    _RawWord('accident', 'baxtsiz hodisa', 'Thankfully, nobody was hurt in the accident.', 'Yaxshiyamki, hodisada hech kim jabrlanmadi.', 3, 29, 'ot', '/ˈæksɪdənt/'),
    _RawWord('bargain', 'arzon/foydali xarid', 'I found a real bargain at the bookshop.', 'Kitob do‘konidan juda foydali xarid topdim.', 3, 30, 'ot', '/ˈbɑːɡən/'),
    _RawWord('ambition', 'katta maqsad', 'Her ambition is to lead an AI research lab.', 'Uning maqsadi AI laboratoriyasini boshqarish.', 3, 31, 'ot', '/æmˈbɪʃn/'),
    _RawWord('scholarship', 'stipendiya, grant', 'He won a full scholarship to study abroad.', 'U chet elda o‘qish uchun to‘liq grant yutdi.', 3, 31, 'ot', '/ˈskɒləʃɪp/'),
    _RawWord('celebrity', 'mashhur shaxs', 'The charity event invited a famous celebrity.', 'Xayriya tadbiriga mashhur shaxs taklif qilindi.', 3, 32, 'ot', '/səˈlebrəti/'),
    _RawWord('career', 'karyera', 'She built a successful career in design.', 'U dizayn sohasida muvaffaqiyatli karyera qurdi.', 3, 32, 'ot', '/kəˈrɪər/'),
    _RawWord('reliable', 'ishonchli', 'Public transport here is fast and reliable.', 'Bu yerdagi jamoat transporti tez va ishonchli.', 3, 33, 'sifat', '/rɪˈlaɪəbl/'),
    _RawWord('efficient', 'samarali', 'Spaced repetition is an efficient way to memorize.', 'Oraliq takrorlash yodlashning samarali usulidir.', 3, 33, 'sifat', '/ɪˈfɪʃnt/'),
    _RawWord('obligation', 'majburiyat', 'You have an obligation to protect user data.', 'Foydalanuvchi ma’lumotlarini himoyalash majburiyatingiz bor.', 3, 34, 'ot', '/ˌɒblɪˈɡeɪʃn/'),
    _RawWord('advice', 'maslahat', 'That was the best piece of advice I received.', 'Bu men olgan eng yaxshi maslahat edi.', 3, 34, 'ot', '/ədˈvaɪs/'),
    _RawWord('mystery', 'sir, jumboq', 'The detective finally solved the mystery.', 'Detektiv nihoyat sirni ochdi.', 3, 35, 'ot', '/ˈmɪstri/'),
    _RawWord('invention', 'ixtiro', 'The printing press was a historic invention.', 'Bosma mashina tarixiy ixtiro edi.', 3, 36, 'ot', '/ɪnˈvenʃn/'),
    _RawWord('manufacture', 'ishlab chiqarmoq', 'These electric cars are manufactured locally.', 'Bu elektromobillar mahalliy darajada ishlab chiqariladi.', 3, 36, 'fe‘l', '/ˌmænjuˈfæktʃər/'),
    _RawWord('dedication', 'fidoyilik, qat’iyat', 'Her dedication to daily study paid off.', 'Uning kundalik o‘qishga fidoyiligi samara berdi.', 3, 37, 'ot', '/ˌdedɪˈkeɪʃn/'),
    _RawWord('opportunity', 'imkoniyat', 'If I get the opportunity, I will visit Kyoto.', 'Imkoniyat bo‘lsa, Kiotoga boraman.', 3, 38, 'ot', '/ˌɒpəˈtjuːnəti/'),
    _RawWord('decision', 'qaror', 'Making a wise decision takes patience.', 'Oqilona qaror qabul qilish sabr talab qiladi.', 3, 38, 'ot', '/dɪˈsɪʒn/'),

    // ==================== BOOK 4 (Intermediate, Topics 39-50) ====================
    _RawWord('globalization', 'globallashuv', 'Globalization connects teams across time zones.', 'Globallashuv turli soat mintaqalaridagi jamoalarni bog‘laydi.', 4, 39, 'ot', '/ˌɡləʊbəlaɪˈzeɪʃn/'),
    _RawWord('appreciate', 'qadrlamoq', 'I truly appreciate your honest feedback.', 'Samimiy fikringizni chindan ham qadrlayman.', 4, 39, 'fe‘l', '/əˈpriːʃieɪt/'),
    _RawWord('sustainable', 'barqaror, ekologik', 'Cities are investing in sustainable energy.', 'Shaharlar barqaror energiyaga sarmoya kiritmoqda.', 4, 40, 'sifat', '/səˈsteɪnəbl/'),
    _RawWord('adapt', 'moslashmoq', 'He quickly adapted to the new workplace.', 'U yangi ish muhitiga tezda moslashdi.', 4, 41, 'fe‘l', '/əˈdæpt/'),
    _RawWord('memorize', 'yod olmoq', 'Use context instead of trying to memorize lists.', 'Ro‘yxat yodlash o‘rniga kontekstdan foydalaning.', 4, 41, 'fe‘l', '/ˈmeməraɪz/'),
    _RawWord('permission', 'ruxsat', 'You need permission to enter the server room.', 'Server xonasiga kirish uchun ruxsat kerak.', 4, 42, 'ot', '/pəˈmɪʃn/'),
    _RawWord('regulation', 'qoida, nizom', 'Strict safety regulations protect passengers.', 'Qat’iy xavfsizlik qoidalari yo‘lovchilarni himoya qiladi.', 4, 42, 'ot', '/ˌreɡjuˈleɪʃn/'),
    _RawWord('forecast', 'prognoz, bashorat', 'The weather forecast predicts clear skies.', 'Ob-havo prognozi ochiq osmonni bashorat qilmoqda.', 4, 43, 'ot', '/ˈfɔːkɑːst/'),
    _RawWord('innovative', 'innovatsion', 'The startup launched an innovative mobile app.', 'Startap innovatsion mobil ilovani ishga tushirdi.', 4, 44, 'sifat', '/ˈɪnəveɪtɪv/'),
    _RawWord('landmark', 'diqqatga sazovor joy', 'Registan Square is a world-famous landmark.', 'Registon maydoni dunyoga mashhur obidadir.', 4, 44, 'ot', '/ˈlændmɑːk/'),
    _RawWord('achievement', 'yutuq', 'Completing 74 topics is a major achievement.', '74 mavzuni yakunlash — katta yutuq.', 4, 45, 'ot', '/əˈtʃiːvmənt/'),
    _RawWord('hesitate', 'ikkilanmoq', 'Never hesitate to ask when something is unclear.', 'Biror narsa noaniq bo‘lsa, so‘rashga ikkilanmang.', 4, 46, 'fe‘l', '/ˈhezɪteɪt/'),
    _RawWord('consequence', 'oqibat', 'Every choice brings a clear consequence.', 'Har bir tanlov o‘z oqibatiga ega.', 4, 47, 'ot', '/ˈkɒnsɪkwəns/'),
    _RawWord('regret', 'afsuslanmoq', 'You will never regret investing in knowledge.', 'Bilimga sarmoya kiritganingizdan hech qachon afsuslanmaysiz.', 4, 47, 'fe‘l', '/rɪˈɡret/'),
    _RawWord('exhausted', 'holdan toygan', 'After the marathon, the runners looked exhausted.', 'Marafondan keyin yuguruvchilar holdan toygan ko‘rinardi.', 4, 48, 'sifat', '/ɪɡˈzɔːstɪd/'),
    _RawWord('deadline', 'oxirgi muddat', 'We will have submitted the report before the deadline.', 'Hisobotni oxirgi muddatdan oldin topshirib bo‘lamiz.', 4, 49, 'ot', '/ˈdedlaɪn/'),
    _RawWord('milestone', 'muhim bosqich', 'Reaching Book 4 is a huge learning milestone.', '4-kitobga yetib kelish — o‘qishdagi muhim bosqich.', 4, 49, 'ot', '/ˈmaɪlstəʊn/'),
    _RawWord('persuade', 'ishontirmoq', 'She persuaded the team to adopt Flutter.', 'U jamoani Flutter ni tanlashga ishontirdi.', 4, 50, 'fe‘l', '/pəˈsweɪd/'),
    _RawWord('confirm', 'tasdiqlamoq', 'He confirmed that the meeting starts at noon.', 'U yig‘ilish tushda boshlanishini tasdiqladi.', 4, 50, 'fe‘l', '/kənˈfɜːm/'),
    _RawWord('curious', 'qiziquvchan', 'Curious learners ask thoughtful questions.', 'Qiziquvchan o‘quvchilar chuqur savollar berishadi.', 4, 50, 'sifat', '/ˈkjʊəriəs/'),

    // ==================== BOOK 5 (Upper-Intermediate, Topics 51-62) ====================
    _RawWord('versatile', 'ko‘p qirrali', 'Dart is a versatile language for mobile and web.', 'Dart — mobil va veb uchun ko‘p qirrali til.', 5, 51, 'sifat', '/ˈvɜːsətaɪl/'),
    _RawWord('authentic', 'haqiqiy, asl', 'Listening to authentic podcasts trains your ear.', 'Asl inglizcha podkastlar tinglash quloqni o‘rgatadi.', 5, 51, 'sifat', '/ɔːˈθentɪk/'),
    _RawWord('persistent', 'qat’iyatli, tinimsiz', 'Persistent effort turns beginners into experts.', 'Tinimsiz harakat yangi boshlovchini mutaxassisga aylantiradi.', 5, 52, 'sifat', '/pəˈsɪstənt/'),
    _RawWord('breakthrough', 'keskin burilish, kashfiyot', 'Scientists announced a breakthrough in battery life.', 'Olimlar batareya sohasida katta kashfiyotni e’lon qilishdi.', 5, 52, 'ot', '/ˈbreɪkθruː/'),
    _RawWord('dramatic', 'keskin, ta’sirli', 'The story took a dramatic turn in chapter five.', 'Hikoya beshinchi bobda keskin burilish oldi.', 5, 53, 'sifat', '/drəˈmætɪk/'),
    _RawWord('encounter', 'duch kelmoq', 'We encountered heavy traffic on the bridge.', 'Ko‘prikda kuchli tirbandlikka duch keldik.', 5, 53, 'fe‘l', '/ɪnˈkaʊntər/'),
    _RawWord('courteous', 'xushmuomala', 'Indirect questions sound more courteous in English.', 'Bilvosita savollar ingliz tilida xushmuomalaroq eshitiladi.', 5, 54, 'sifat', '/ˈkɜːtiəs/'),
    _RawWord('clarify', 'oydinlik kiritmoq', 'Could you clarify what you meant by that?', 'Bu bilan nimani nazarda tutganingizga oydinlik kirita olasizmi?', 5, 54, 'fe‘l', '/ˈklærəfaɪ/'),
    _RawWord('inevitable', 'muqarrar', 'Rapid change in technology is inevitable.', 'Texnologiyadagi tezkor o‘zgarish muqarrar.', 5, 55, 'sifat', '/ɪnˈevɪtəbl/'),
    _RawWord('scarce', 'tanqis, kamyob', 'Clean water is scarce in arid regions.', 'Qurg‘oqchil hududlarda toza suv tanqis.', 5, 56, 'sifat', '/skeəs/'),
    _RawWord('abundant', 'mo‘l-ko‘l', 'Solar energy is abundant across Central Asia.', 'Markaziy Osiyoda quyosh energiyasi mo‘l-ko‘l.', 5, 56, 'sifat', '/əˈbʌndənt/'),
    _RawWord('unnecessary', 'keraksiz', 'Remove unnecessary clutter from the interface.', 'Interfeysdan keraksiz elementlarni olib tashlang.', 5, 57, 'sifat', '/ʌnˈnesəsəri/'),
    _RawWord('concise', 'qisqa va lo‘nda', 'Participle clauses make your writing more concise.', 'Sifatdosh iboralar yozuvingizni yanada lo‘nda qiladi.', 5, 58, 'sifat', '/kənˈsaɪs/'),
    _RawWord('nostalgic', 'o‘tmishni qo‘msovchi', 'Old songs often make people feel nostalgic.', 'Eski qo‘shiqlar ko‘pincha odamlarda qo‘msash uyg‘otadi.', 5, 59, 'sifat', '/nɒˈstældʒɪk/'),
    _RawWord('speculate', 'taxmin qilmoq', 'Experts speculate that the temple is 900 years old.', 'Mutaxassislar ibodatxona 900 yillik deb taxmin qilmoqda.', 5, 60, 'fe‘l', '/ˈspekjuleɪt/'),
    _RawWord('deduce', 'xulosa chiqarmoq', 'From the footprints, we deduced he had left early.', 'Oyoq izlaridan uning erta ketganini xulosa qildik.', 5, 60, 'fe‘l', '/dɪˈdjuːs/'),
    _RawWord('hypothetical', 'faraziy', 'Mixed conditionals describe hypothetical situations.', 'Aralash shart gaplar faraziy vaziyatlarni tasvirlaydi.', 5, 61, 'sifat', '/ˌhaɪpəˈθetɪkl/'),
    _RawWord('dilemma', 'mushkul tanlov', 'She faced a dilemma between two job offers.', 'U ikkita ish taklifi orasida mushkul tanlovga duch keldi.', 5, 62, 'ot', '/daɪˈlemə/'),
    _RawWord('criterion', 'mezon', 'Clarity is the most important criterion.', 'Aniqlik — eng muhim mezon.', 5, 62, 'ot', '/kraɪˈtɪəriən/'),
    _RawWord('thorough', 'puxta, batafsil', 'Always do a thorough review before submitting.', 'Topshirishdan oldin har doim puxta tekshiruv o‘tkazing.', 5, 62, 'sifat', '/ˈθʌrə/'),

    // ==================== BOOK 6 (Advanced, Topics 63-74) ====================
    _RawWord('autonomous', 'mustaqil', 'Autonomous learners set their own daily goals.', 'Mustaqil o‘quvchilar o‘z kunlik maqsadlarini belgilashadi.', 6, 63, 'sifat', '/ɔːˈtɒnəməs/'),
    _RawWord('reciprocal', 'o‘zaro', 'True mentorship is built on reciprocal respect.', 'Haqiqiy ustozlik o‘zaro hurmatga asoslanadi.', 6, 63, 'sifat', '/rɪˈsɪprəkl/'),
    _RawWord('articulate', 'ravon va aniq ifodalovchi', 'She is an articulate speaker in debates.', 'U munozaralarda fikrini aniq ifodalovchi notiq.', 6, 64, 'sifat', '/ɑːˈtɪkjuleɪt/'),
    _RawWord('meticulous', 'o‘ta sinchkov', 'A meticulous architect checks every detail.', 'Sinchkov arxitektor har bir detalni tekshiradi.', 6, 64, 'sifat', '/məˈtɪkjələs/'),
    _RawWord('reluctant', 'istamagan, ikkilangan', 'He was reluctant to delegate the critical task.', 'U muhim vazifani boshqasiga topshirishga ikkilandi.', 6, 65, 'sifat', '/rɪˈlʌktənt/'),
    _RawWord('delegate', 'vazifa topshirmoq', 'Great leaders know when to delegate work.', 'Yaxshi rahbarlar ishni qachon topshirishni bilishadi.', 6, 66, 'fe‘l', '/ˈdelɪɡeɪt/'),
    _RawWord('commission', 'buyurtma bermoq', 'The museum commissioned a new bronze sculpture.', 'Muzey yangi bronza haykalga buyurtma berdi.', 6, 66, 'fe‘l', '/kəˈmɪʃn/'),
    _RawWord('redundant', 'ortiqcha, takroriy', 'Avoid redundant words to make essays sharper.', 'Inshoni o‘tkir qilish uchun ortiqcha so‘zlardan qoching.', 6, 67, 'sifat', '/rɪˈdʌndənt/'),
    _RawWord('emphatic', 'urg‘uli, qat’iy', 'Inversion creates an emphatic literary effect.', 'Inversiya adabiy urg‘u effektini yaratadi.', 6, 68, 'sifat', '/ɪmˈfætɪk/'),
    _RawWord('unprecedented', 'misli ko‘rilmagan', 'AI tools unlocked unprecedented productivity.', 'AI vositalari misli ko‘rilmagan unumdorlikni ochdi.', 6, 68, 'sifat', '/ʌnˈpresɪdentɪd/'),
    _RawWord('pragmatic', 'amaliy, realistik', 'We need a pragmatic strategy to finish on time.', 'O‘z vaqtida tugatish uchun amaliy strategiya kerak.', 6, 69, 'sifat', '/præɡˈmætɪk/'),
    _RawWord('eloquent', 'fashohatli, ta’sirchan', 'He delivered an eloquent closing speech.', 'U juda ta’sirchan yakuniy nutq so‘zladi.', 6, 70, 'sifat', '/ˈeləkwənt/'),
    _RawWord('notwithstanding', 'shunga qaramay', 'Notwithstanding the delay, the launch succeeded.', 'Kechikishga qaramay, ishga tushirish muvaffaqiyatli o‘tdi.', 6, 71, 'predlog', '/ˌnɒtwɪθˈstændɪŋ/'),
    _RawWord('nevertheless', 'shunga qaramasdan', 'The climb was steep; nevertheless, we reached the peak.', 'Ko‘tarilish tik edi; shunga qaramasdan cho‘qqiga chiqdik.', 6, 71, 'ravish', '/ˌnevəðəˈles/'),
    _RawWord('allegedly', 'taxminlarga ko‘ra', 'The artifact was allegedly discovered in 1890.', 'Artefakt taxminlarga ko‘ra 1890-yilda topilgan.', 6, 72, 'ravish', '/əˈledʒɪdli/'),
    _RawWord('consensus', 'umumiy kelishuv', 'There is broad consensus on the benefits of sleep.', 'Uyquning foydasi borasida keng umumiy kelishuv mavjud.', 6, 72, 'ot', '/kənˈsensəs/'),
    _RawWord('foreshadow', 'oldindan ishora qilmoq', 'Early clues foreshadowed the unexpected ending.', 'Dastlabki ishoralar kutilmagan yakundan darak berdi.', 6, 73, 'fe‘l', '/fɔːˈʃædəʊ/'),
    _RawWord('resilient', 'chidamli, matonatli', 'Resilient students treat mistakes as feedback.', 'Matonatli o‘quvchilar xatolarni foydali saboq deb bilishadi.', 6, 73, 'sifat', '/rɪˈzɪliənt/'),
    _RawWord('cohesive', 'izchil, bog‘langan', 'Discourse markers make your argument cohesive.', 'Bog‘lovchi iboralar dalilingizni izchil qiladi.', 6, 74, 'sifat', '/kəʊˈhiːsɪv/'),
    _RawWord('mastery', 'mukammal egallash', 'Daily consistency is the secret to language mastery.', 'Kundalik barqarorlik — tilni mukammal egallash siri.', 6, 74, 'ot', '/ˈmɑːstəri/'),
  ];
}

class _RawWord {
  const _RawWord(
    this.word,
    this.uz,
    this.en,
    this.exUz,
    this.book,
    this.topicId,
    this.pos,
    this.phonetic,
  );

  final String word;
  final String uz;
  final String en;
  final String exUz;
  final int book;
  final int topicId;
  final String pos;
  final String phonetic;
}
