# Quiz App - Kelompok 5 (Flutter + SQLite)

Aplikasi kuis pilihan ganda dengan berbagai kategori. Menampilkan skor dan
feedback untuk setiap jawaban.

## Kesesuaian dengan persyaratan
| Persyaratan | Implementasi |
|---|---|
| Minimal 10 soal | 40 soal (10 per kategori); tiap sesi = 10 soal acak (`questionsPerQuiz`) |
| 4 pilihan jawaban | Opsi A-D pada setiap soal |
| Feedback benar/salah | Warna hijau/merah + banner "Benar!" / "Salah! Jawaban benar: ..." |
| Progress indicator | "Soal 3/10" + progress bar |
| Skor akhir | Halaman hasil (poin, jumlah benar, persentase); skor berjalan di layar quiz |
| Restart quiz | Tombol Restart di halaman hasil dan ikon restart di layar quiz |
| Tema bebas | Pengetahuan Umum, Pemrograman, Geografi, Sains |

Fitur tambahan: timer per soal (15 detik), riwayat skor per kategori.

## Cara menjalankan
1. `flutter doctor`
2. Di folder proyek: `flutter create --project-name quiz_app .`
3. `flutter pub get`
4. `flutter run`
5. Build APK: `flutter build apk --release`

## Pengaturan (`lib/constants.dart`)
- `questionsPerQuiz` : jumlah soal per sesi (default 10)
- `pointsPerCorrect` : poin per jawaban benar (default 10)
- `defaultSecondsPerQuestion` : timer per soal; isi 0 untuk mematikan timer

## Menambah soal / kategori
Edit `_seedData` di `lib/database/db_helper.dart`
(format: teks, opsi A-D, indeks jawaban benar 0-3).
Setelah mengubah soal, naikkan `version` database dan tambahkan migrasi,
atau uninstall aplikasi dari perangkat agar database dibuat ulang.

## Database (versi 3)
- `categories(id, name)`
- `questions(id, category_id -> categories.id, question, option_a..d, answer_index)`
- `results(id, score, total, played_at, category_name)`

## Struktur
- `lib/constants.dart` : konfigurasi
- `lib/models/` : question.dart, category.dart
- `lib/database/db_helper.dart` : SQLite + migrasi
- `lib/screens/` : home, quiz, result
