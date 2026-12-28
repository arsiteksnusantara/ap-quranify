# Quranify — Read. Reflect. Transform

**Quranify** adalah aplikasi desktop studi Al-Quran, Tafsir, Hadits, dan pembelajaran interaktif berbasis **Lazarus IDE & Modern Free Pascal (`{$mode objfpc}{$H+}`)** dengan dukungan rendering **WebView2**, basis data lokal **SQLite (ZeosLib 8.0)**, dan integrasi **Google Gemini AI** secara *asynchronous*.

---

## ✨ Fitur Utama

### 📖 Al-Quran Explorer
* **Navigasi Multi-Mode:** Jelajahi Al-Quran berdasarkan **Daftar Surat**, **Tema Tematik**, **Pencarian Kata Arab**, maupun **Pencarian Terjemahan**.
* **Detail Ayat Lengkap:** Menampilkan teks Utsmani, terjemahan, **Tafsir Metode Tahlili**, **Tafsir Jalalain**, informasi surat (*Surah Info*), serta tautan **Corpus**.
* **Audio Murattal:** Dukungan pilihan 5 Qori (Abdullah Bashfar, Abu Bakar Shatiri, Ayman Suwaid, Karim Manshuri, dan Akram Al Aqimi) melalui layanan EveryAyah.

### 📚 Tafsir Luas & Koleksi Hadits
* **Multi-Kitab Tafsir:** Mendukung berbagai file database kitab tafsir SQLite terpisah dengan tampilan teks Arab dan terjemahan yang tersimpan lokal.
* **Dua Koleksi Hadits:** Mendukung database **Sanadset** dan **Tsaqalayn** dengan pencarian kitab, navigasi cepat, dan *lazy-loading* per hadits agar hemat RAM.

### 🔍 Penjabaran Per Kata (Morfologi & Filologi)
* Membedah setiap kosakata ayat beserta variasi turunan kata dari akar kata (*basic*) yang sama.
* Pencarian lintas ayat berdasarkan kata Arab berharakat tertentu.
* Analisis filologi mendalam berbasis AI (akar kata tsulatsi, etimologi, derivasi, nuansa makna, dan signifikansi teologis) yang otomatis di-*cache* ke SQLite.

### 🤖 Asisten Studi Berbasis Google Gemini AI
* **Bedah Ayat (8 Perspektif):** Identifikasi Hukum Tajwid, Analisis Linguistik (Nahwu/Saraf/I'rab), Analisis Balaghah, Analisis Etimologi, Penelusuran Tafsir, Korelasi Intertekstual (Munasabah), Sintesis Makna, dan Isyari/Sufistik.
* **Penyusunan Munajat / Doa:** Menyusun doa tadabur dari ayat aktif dalam 3 gaya sastra klasik (Imam Ali bin Abi Thalib, Imam Ali Zainal Abidin, dan Ibnu Athaillah).
* **Generator Materi & Penerjemahan:** Menerjemahkan Tafsir/Hadits ke berbagai bahasa (Indonesia, Inggris, Jepang, China, Korea) serta menyusun Materi Dakwah, Transkrip Video, Artikel Blog, atau Pesan WhatsApp dengan 7 pilihan persona penulis.
* **Eksekusi Non-Blocking & Cancelable:** Permintaan API berjalan di *background thread* dengan dialog progres dan tombol **Batalkan** yang menghentikan permintaan HTTP secara *thread-safe*.

### 🎯 Kuis Al-Quran Interaktif
* Mode kuis tebak terjemahan kosakata Al-Quran, tebak surat/nomor ayat, serta mode deteksi kata (*spot-the-error*).
* Dilengkapi papan skor *real-time*, penghitung jawaban benar/salah, dan indikator progres *analog gauge*.

---

## 🏗️ Arsitektur Proyek

Kode sumber disusun dalam arsitektur modular 3-tier (*acyclic dependency*) tanpa ketergantungan sirkular antar form:

```text
Quranify/
├── Quranify.lpr                      # Entry point aplikasi
├── Quranify.lpi                      # Konfigurasi proyek Lazarus
├── .gitignore
├── src/
│   ├── core/
│   │   └── uq_types.pas              # Enums, records, & tipe callback event
│   ├── data/
│   │   ├── uq_dm.pas                 # TDataModule terpusat (ZeosLib 8 + SQLite tuning)
│   │   └── uq_dm.lfm
│   ├── services/
│   │   ├── uq_prompt_builder.pas     # Engine penyusun prompt AI terpusat
│   │   ├── uq_gemini_client.pas      # HTTP client Gemini + TJSONObject + rotasi API key
│   │   └── uq_ai_worker.pas          # TThread worker + Synchronize callback
│   ├── render/
│   │   └── uq_html_renderer.pas      # HTML builder (TStringBuilder + CSS cache)
│   └── ui/
│       ├── uq_main.pas / .lfm        # Form utama (orkestrasi UI & WebView2)
│       ├── uq_surat.pas / .lfm       # Panel daftar surat
│       ├── uq_tema.pas / .lfm        # Panel daftar tema
│       ├── uq_kata.pas / .lfm        # Panel bedah kata & variasi akar kata
│       ├── ui_quiz.pas / .lfm        # Modul kuis interaktif
│       ├── udr_waiting.pas / .lfm    # Modal progres AI (support cancel)
│       ├── uq_splash.pas / .lfm      # Splash screen
│       └── uabout.pas / .lfm         # Dialog informasi aplikasi
├── lib/                              # Artefak kompilasi (.ppu / .o)
└── bin/                              # Output executable & aset runtime
    └── support/
        ├── SQLite3.dll
        ├── key.inf.example
        ├── data/                     # utsmani.db, hadists/, Tafsirs/
        └── style/                    # File CSS tampilan WebView2
