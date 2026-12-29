import 'models/portfolio_model.dart';

/// Official Headway 5th Edition Beginner & Elementary PDF Books, Workbooks,
/// Audio CDs, and Video Lessons hosted in Google Drive Library.
class LibraryResourcesSeed {
  LibraryResourcesSeed._();

  static const String rootLibraryUrl = "https://drive.google.com/drive/folders/17X1pDMZXmQmjVMZlsWqLdvf5YJ-QQ7Rv";
  static const String pdfFolderUrl = "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV";
  static const String audioFolderUrl = "https://drive.google.com/drive/folders/1SofwC1LbDMwRRTXqfGgOoaI1ND6QlzpX";
  static const String videoFolderUrl = "https://drive.google.com/drive/folders/1ZraX6KE3IeyIkgyLJ6TQAvzRck1R03UZ";

  static const List<LibraryResource> all = [
    LibraryResource(
      id: "lib_beg_sb",
      book: 1,
      kind: "pdf",
      titleUz: "Headway 5e Beginner — Student's Book (PDF)",
      subtitleUz: "1-kitob (A1) • Asosiy darslik (147 bet, 14 ta Unit)",
      sizeLabel: "87 MB • PDF",
      detailsUz: "Liz & John Soars, Paul Hancock — 5-nashr to'liq rangli asosiy darslik.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_beg_wb",
      book: 1,
      kind: "pdf",
      titleUz: "Headway 5e Beginner — Workbook with Key (PDF)",
      subtitleUz: "1-kitob (A1) • Mashq daftari va javoblari (106 bet)",
      sizeLabel: "27 MB • PDF",
      detailsUz: "Barcha 14 ta Unit bo'yicha yozma mashqlar, Stop and Check testlari va javoblar kaliti.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_beg_wl",
      book: 1,
      kind: "pdf",
      titleUz: "Headway 5e Beginner — Official Wordlist (PDF)",
      subtitleUz: "1-kitob (A1) • 950 ta so'z + transkripsiya va misollar (26 bet)",
      sizeLabel: "0.7 MB • PDF",
      detailsUz: "Har bir Unit uchun barcha yangi so'zlar, so'z turkumlari, IPA fonetika va namunaviy gaplar.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_beg_pf",
      book: 1,
      kind: "pdf",
      titleUz: "Headway 5e Beginner — Language Portfolio (PDF)",
      subtitleUz: "1-kitob (A1) • CEFR Can-Do o'zini baholash portfeli (32 bet)",
      sizeLabel: "0.7 MB • PDF",
      detailsUz: "Passport, Biography va Dossier bo'limlari hamda 14 ta Unit uchun Can-Do tekshiruv jadvallari.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_beg_tg",
      book: 1,
      kind: "pdf",
      titleUz: "Headway 5e Beginner — Teacher's Guide + Photocopiable (PDF)",
      subtitleUz: "1-kitob (A1) • O'qituvchi qo'llanmasi, javoblar va 84 betlik qo'shimcha mashqlar",
      sizeLabel: "10.3 MB • PDF",
      detailsUz: "To'liq dars ishlanmalari, barcha audioscriptlar va nusxa ko'chiriladigan mashq varaqalari.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_beg_dys",
      book: 1,
      kind: "archive",
      titleUz: "Headway 5e Beginner — Dyslexic-Friendly Reading Texts (21 PDF)",
      subtitleUz: "1-kitob (A1) • O'qishga qulay formatdagi 21 ta badiiy va kundalik matn",
      sizeLabel: "4.4 MB • RAR",
      detailsUz: "Unit 2 dan Unit 14 gacha barcha o'qish matnlari (ilova ichida ham to'liq oflayn mavjud!).",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_beg_sb_audio",
      book: 1,
      kind: "audio",
      titleUz: "Headway 5e Beginner — Student's Book Audio CD (192 MP3)",
      subtitleUz: "1-kitob (A1) • Barcha 14 ta Unit uchun rasmiy audio treklar",
      sizeLabel: "163 MB • RAR",
      detailsUz: "Britaniya talaffuzidagi barcha dialoglar, tinglab tushunish va Everyday English audiolari.",
      url: "https://drive.google.com/drive/folders/1SofwC1LbDMwRRTXqfGgOoaI1ND6QlzpX",
    ),
    LibraryResource(
      id: "lib_beg_wb_audio",
      book: 1,
      kind: "audio",
      titleUz: "Headway 5e Beginner — Workbook Audio CD (93 MP3)",
      subtitleUz: "1-kitob (A1) • Mashq daftari uchun 93 ta audio trek",
      sizeLabel: "72 MB • ZIP",
      detailsUz: "Workbook tinglab tushunish va talaffuz mashqlari uchun to'liq audio to'plam.",
      url: "https://drive.google.com/drive/folders/1SofwC1LbDMwRRTXqfGgOoaI1ND6QlzpX",
    ),
    LibraryResource(
      id: "lib_beg_video",
      book: 1,
      kind: "video",
      titleUz: "Headway 5e Beginner — Student's Book Videos (28 MP4)",
      subtitleUz: "1-kitob (A1) • Unit 1–14 kirish (Opener) va hujjatli video darslar",
      sizeLabel: "521 MB • ZIP",
      detailsUz: "Har bir Unit uchun kirish videosi hamda Hello, About me, Steve Jobs, LA Food Trucks kabi 14 ta film.",
      url: "https://drive.google.com/drive/folders/1ZraX6KE3IeyIkgyLJ6TQAvzRck1R03UZ",
    ),
    LibraryResource(
      id: "lib_elem_sb",
      book: 2,
      kind: "pdf",
      titleUz: "Headway 5e Elementary — Student's Book (PDF)",
      subtitleUz: "2-kitob (A2) • Asosiy darslik (158 bet, 12 ta Unit)",
      sizeLabel: "89 MB • PDF",
      detailsUz: "Unit 1–12 grammatika, lug'at, o'qish, tinglash, audioscript va Grammar Reference bo'limlari.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_elem_wb",
      book: 2,
      kind: "pdf",
      titleUz: "Headway 5e Elementary — Workbook with Key (PDF)",
      subtitleUz: "2-kitob (A2) • Mashq daftari va javoblar kaliti (80 bet)",
      sizeLabel: "21 MB • PDF",
      detailsUz: "Elementary 12 ta Unit bo'yicha grammatika, lug'at va Everyday English mashqlari javoblari bilan.",
      url: "https://drive.google.com/drive/folders/1TNuRNh8hg6ypTCLc1YATMrS8hpdSyklV",
    ),
    LibraryResource(
      id: "lib_elem_wb_audio",
      book: 2,
      kind: "audio",
      titleUz: "Headway 5e Elementary — Workbook Audio CD (64 MP3)",
      subtitleUz: "2-kitob (A2) • Elementary Workbook uchun 64 ta rasmiy MP3 trek",
      sizeLabel: "48 MB • ZIP",
      detailsUz: "Elementary mashq daftarining barcha 12 ta Unit tinglab tushunish audiolari.",
      url: "https://drive.google.com/drive/folders/1SofwC1LbDMwRRTXqfGgOoaI1ND6QlzpX",
    ),
  ];

  static List<LibraryResource> forBook(int book) =>
      book <= 0 ? all : all.where((r) => r.book == book).toList();
}
