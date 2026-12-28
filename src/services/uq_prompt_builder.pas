unit uq_prompt_builder;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, uq_types;

type
  TPromptBuilder = class
  public
    class function BuildInsightPrompt(const AKind: TInsightKind;
      const AAyahText, ANomorAyat: UTF8String): UTF8String;
    class function BuildMunajatPrompt(const AStyle: TMunajatStyle;
      const AAyahText, ANomorAyat: UTF8String): UTF8String;
    class function BuildWordAnalysisPrompt(const AKata, ASurahAyah: UTF8String): UTF8String;
    class function BuildTafsirTranslatePrompt(const AArabicText, ALanguage: UTF8String): UTF8String;
    class function BuildHadithTranslatePrompt(const AArabicText, ALanguage: UTF8String): UTF8String;
    class function BuildArticlePrompt(const ASourceLabel, APersona, AGaya,
      ABahasa, AMateri, ATambahan: UTF8String): UTF8String;
  end;

implementation

class function TPromptBuilder.BuildInsightPrompt(const AKind: TInsightKind;
  const AAyahText, ANomorAyat: UTF8String): UTF8String;
var
  Body: UTF8String;
begin
  case AKind of
    ikLinguistik:
      Body :=
        'Bertindaklah sebagai pakar Linguistik Arab dan Ahli I''rab Al-Quran. ' +
        'Lakukan analisis morfologi dan sintaksis mendalam pada Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Word-by-Word Breakdown (mufradat).' + LineEnding +
        '2. Klasifikasi Kata (Isim, Fi''il, Harf).' + LineEnding +
        '3. Analisis Morfologi/Saraf (akar kata, wazan, tasrif).' + LineEnding +
        '4. Kedudukan Gramatikal/I''rab beserta tandanya.' + LineEnding +
        '5. Fungsi Sintaksis dalam kalimat.';

    ikBalaghah:
      Body :=
        'Bertindaklah sebagai Pakar Ilmu Balaghah Al-Quran (Ma''ani, Bayan, Badi''). ' +
        'Bedah keindahan retorika dan gaya bahasa pada Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Ilmu Ma''ani: Struktur kalimat (Khabar/Insya'', Taqdim/Ta''khir, Ijaz/Ithnab).' + LineEnding +
        '2. Ilmu Bayan: Tasybih, Majaz, Isti''arah, dan Kinayah.' + LineEnding +
        '3. Ilmu Badi'': Muhassinat lafzhiyyah dan ma''nawiyyah (Thibaq, Jinas, Saja'').' + LineEnding +
        '4. Efek Retoris dan Psikologis terhadap pendengar.';

    ikTafsir:
      Body :=
        'Bertindaklah sebagai Pakar Tafsir Al-Quran klasik dan kontemporer untuk Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Asbabun Nuzul (riwayat sahih/konteks sejarah).' + LineEnding +
        '2. Perspektif Tafsir Klasik (Ibnu Katsir / At-Thabari).' + LineEnding +
        '3. Perspektif Tafsir Kontemporer (Al-Azhar / Al-Misbah).' + LineEnding +
        '4. Analisis Corak Penafsiran (Fikih/Isyari/Lughawi).' + LineEnding +
        '5. Kontekstualisasi & 3 Ibrah praktis masa kini.';

    ikEtimologi:
      Body :=
        'Bertindaklah sebagai Ahli Etimologi (Ilmu Isytiqaq) merujuk Lisan al-Arab & Mu''jam Maqayis al-Lughah untuk Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Akar Kata (Al-Jidhr) kosakata utama.' + LineEnding +
        '2. Makna dasar semantik dalam budaya Arab klasik.' + LineEnding +
        '3. Derivasi kata lain dalam Al-Quran.' + LineEnding +
        '4. Analisis pilihan kata dibanding sinonimnya.' + LineEnding +
        '5. Hubungan akar kata dengan pesan teologis ayat.';

    ikIntertekstual:
      Body :=
        'Bertindaklah sebagai Ahli Ilmu Munasabah (Al-Biqa''i / As-Suyuthi) untuk Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Munasabah Baina al-Ayat (Sabaq & Siyaq).' + LineEnding +
        '2. Korelasi dengan Maqashid Surah.' + LineEnding +
        '3. Referensi Silang tematik (Tafshil, Ta''kid, Takhshish).' + LineEnding +
        '4. Logika penempatan dalam Mushaf.' + LineEnding +
        '5. Kesimpulan Makro (Al-Wahdah al-Maudhu''iyyah).';

    ikTajwid:
      Body :=
        'Bertindaklah sebagai Ahli Tajwid dan Qira''at untuk Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Identifikasi Hukum Tajwid per potongan kata.' + LineEnding +
        '2. Analisis Makharijul Huruf dominan.' + LineEnding +
        '3. Sifatul Huruf penting (Qalqalah, Hams, Jahar, Isti''la).' + LineEnding +
        '4. Panduan harakat dan tekanan (nabr).' + LineEnding +
        '5. Peringatan potensi kesalahan (Lahn Jali & Lahn Khafi).';

    ikSintesis:
      Body :=
        'Bertindaklah sebagai Filosof Muslim dan Pakar Teologi untuk Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Dimensi Teologis (Aqidah & Asma wa Sifat).' + LineEnding +
        '2. Aspek Metafisika & Ontologi.' + LineEnding +
        '3. Dimensi Aksiologi (Etika Filosofis).' + LineEnding +
        '4. Perspektif Eksistensial.' + LineEnding +
        '5. Sintesis kebijaksanaan universal.';

    ikIsyari:
      Body :=
        'Bertindaklah sebagai Ahli Tafsir Isyari (Al-Ghazali / Al-Qushayri / Ibnu Arabi) untuk Surat [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        '1. Isyarat Lathifah bagi Salik.' + LineEnding +
        '2. Dimensi Tazkiyatun Nafs.' + LineEnding +
        '3. Simbolisme Sufistik.' + LineEnding +
        '4. Keterkaitan dengan Maqamat dan Ahwal.' + LineEnding +
        '5. Pesan transformasi batin dalam koridor syariat.';
  end;

  Result := Body + LineEnding + LineEnding +
    'Catatan:' + LineEnding +
    '1. Jawab "Tidak tahu" jika tidak memiliki rujukan pasti untuk menghindari bias.' + LineEnding +
    '2. Output hanya dalam format HTML rapi (palet pastel lavender & biru muda, header solid pastel, konten latar putih tulang, teks abu-abu tua). Jangan gunakan Markdown.';
end;

class function TPromptBuilder.BuildMunajatPrompt(const AStyle: TMunajatStyle;
  const AAyahText, ANomorAyat: UTF8String): UTF8String;
var
  Body: UTF8String;
begin
  case AStyle of
    msImamAli:
      Body :=
        'Role: Ahli sastra Arab klasik dan teologi Islam yang mendalami Nahjul Balaghah.' + LineEnding +
        'Task: Susun doa puitis setelah membaca Surah [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        'Style: Gaya Imam Ali bin Abi Thalib (metafora kuat, thibaq, retorika saja'', fokus istikamah dan perlindungan dari nafsu). Bahasa Indonesia baku, puitis, menyentuh kalbu.';

    msImamSajjad:
      Body :=
        'Role: Ahli sastra Islam klasik yang mendalami Ash-Shahifah as-Sajjadiyyah.' + LineEnding +
        'Task: Susun munajat tadabur dari Surah [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        'Style: Gaya Imam Ali Zainal Abidin (sangat rendah hati, sapaan "Ilahi..."/"Tuhanku...", memohon tidak diserahkan pada diri sendiri walau sekejap mata). Bahasa Indonesia halus dan melankolis spiritual.';

    msIbnuAthaillah:
      Body :=
        'Role: Guru sufi dan ahli makrifat yang mendalami Al-Hikam karya Ibnu Athaillah as-Sakandari.' + LineEnding +
        'Task: Susun munajat tadabur dari Surah [' + ANomorAyat + '] yang berbunyi ["' + AAyahText + '"].' + LineEnding +
        'Style: Paradoks spiritual, fokus qalb, kalimat tanya retoris makrifat, aforistik/padat, dekonstruksi ego. Bahasa Indonesia intelek dan puitis-sufistik.';
  end;

  Result := Body + LineEnding + LineEnding +
    'Catatan:' + LineEnding +
    '1. Jawab "Tidak tahu" jika tidak mengetahui untuk menghindari bias.' + LineEnding +
    '2. Output hanya HTML rapi (lebar 90%, tanpa penjelasan tambahan, jangan gunakan Markdown, font Latin Google Sans, Arabic Amiri).';
end;

class function TPromptBuilder.BuildWordAnalysisPrompt(const AKata, ASurahAyah: UTF8String): UTF8String;
begin
  Result :=
    'Bertindaklah sebagai ahli filologi bahasa Arab Klasik dan pakar tafsir. ' +
    'Analisis kata "[' + AKata + ']" yang terdapat dalam [' + ASurahAyah + ']. Sajikan:' + LineEnding +
    '1. Akar Kata (Triliteral Root).' + LineEnding +
    '2. Etimologi makna asli dalam budaya Arab kuno.' + LineEnding +
    '3. Derivasi kata lain dari akar yang sama di Al-Quran.' + LineEnding +
    '4. Nuansa makna dibandingkan sinonimnya.' + LineEnding +
    '5. Signifikansi teologis dalam konteks ayat.' + LineEnding +
    'Catatan: Rujuk Lisan al-Arab atau Mu''jam Maqayis al-Lughah. Output hanya HTML rapi (lebar 95%, tanpa shadow, tema warna hijau muda/biru muda/oranye muda, font Google Sans & Amiri, tanpa Markdown).';
end;

class function TPromptBuilder.BuildTafsirTranslatePrompt(const AArabicText, ALanguage: UTF8String): UTF8String;
begin
  Result :=
    'Terjemahkan teks Tafsir Quran berikut dari bahasa Arab ke ' + ALanguage + ':' + LineEnding +
    '[' + AArabicText + ']' + LineEnding +
    'Catatan:' + LineEnding +
    '1. Output hanya format HTML (container 100%, font "Noto Sans", background transparan, text-align justify). Jangan gunakan Markdown.' + LineEnding +
    '2. Tidak perlu menulis ulang teks Arabnya.';
end;

class function TPromptBuilder.BuildHadithTranslatePrompt(const AArabicText, ALanguage: UTF8String): UTF8String;
begin
  Result :=
    'Terjemahkan teks hadits berikut dari bahasa Arab ke ' + ALanguage + ':' + LineEnding +
    '[' + AArabicText + ']' + LineEnding +
    'Catatan:' + LineEnding +
    '1. Output hanya format HTML (body 100%, font "Noto Sans", background none, tanpa garis, text-align justify). Jangan gunakan Markdown.' + LineEnding +
    '2. Tidak perlu menulis ulang teks Arabnya.' + LineEnding +
    '3. Berikan informasi tambahan ayat Al-Quran yang terkait dengan tema hadits ini.';
end;

class function TPromptBuilder.BuildArticlePrompt(const ASourceLabel, APersona, AGaya,
  ABahasa, AMateri, ATambahan: UTF8String): UTF8String;
begin
  Result :=
    '#role' + LineEnding + APersona + LineEnding +
    '#context' + LineEnding + ASourceLabel + LineEnding +
    '#task' + LineEnding +
    'Susun materi dalam bahasa ' + ABahasa + ' untuk format [' + AGaya + '] berdasarkan materi berikut:' + LineEnding +
    '[' + AMateri + ']' + LineEnding +
    'Catatan Output:' + LineEnding +
    '1. Output hanya HTML rapi (lebar 90%, tanpa penjelasan tambahan, jangan gunakan Markdown).' + LineEnding +
    '2. Target pembaca sesuai role [' + APersona + '].' + LineEnding +
    '3. Instruksi tambahan: [' + ATambahan + '].';
end;

end.

