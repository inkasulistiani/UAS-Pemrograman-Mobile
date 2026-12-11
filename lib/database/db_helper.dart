import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category.dart';
import '../models/question.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._();
  DBHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _init();

  static const _createCategories = '''
    CREATE TABLE categories(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE
    )''';

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'quiz.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute(_createCategories);
        await db.execute('''
          CREATE TABLE questions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_id INTEGER REFERENCES categories(id),
            question TEXT NOT NULL,
            option_a TEXT NOT NULL,
            option_b TEXT NOT NULL,
            option_c TEXT NOT NULL,
            option_d TEXT NOT NULL,
            answer_index INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE results(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            score INTEGER NOT NULL,
            total INTEGER NOT NULL,
            played_at TEXT NOT NULL,
            category_name TEXT
          )''');
        await _seed(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // v1 -> v2: tambah kategori
        if (oldVersion < 2) {
          await db.execute(_createCategories);
          await db.execute('ALTER TABLE questions ADD COLUMN category_id INTEGER');
          await db.execute('ALTER TABLE results ADD COLUMN category_name TEXT');
          await db.execute("UPDATE results SET category_name = 'Semua'");
        }
        // v3: bank soal diperluas (10 soal per kategori). Riwayat skor tetap aman.
        if (oldVersion < 3) {
          await db.delete('questions');
          await db.delete('categories');
          await _seed(db);
        }
      },
    );
  }

  // Format soal: [teks, opsiA, opsiB, opsiC, opsiD, indeksJawabanBenar]
  static const Map<String, List<List<Object>>> _seedData = {
    'Pengetahuan Umum': [
      ['Apa ibu kota Indonesia?', 'Surabaya', 'Jakarta', 'Bandung', 'Medan', 1],
      ['Kemerdekaan Indonesia diproklamasikan pada?', '17 Agustus 1945',
        '17 Agustus 1954', '1 Juni 1945', '28 Oktober 1928', 0],
      ['Siapa presiden pertama Republik Indonesia?', 'Soekarno', 'Soeharto',
        'B.J. Habibie', 'Abdurrahman Wahid', 0],
      ['Urutan warna bendera Indonesia dari atas ke bawah?', 'Putih - Merah',
        'Merah - Putih', 'Merah - Biru', 'Biru - Putih', 1],
      ['Apa nama lambang negara Indonesia?', 'Garuda Pancasila',
        'Rajawali Putih', 'Banteng Merah', 'Harimau Sumatra', 0],
      ['Berapa jumlah hari dalam satu minggu?', '5', '6', '7', '8', 2],
      ['Sumpah Pemuda diikrarkan pada tahun?', '1908', '1928', '1945', '1966', 1],
      ['Apa mata uang Indonesia?', 'Ringgit', 'Rupiah', 'Baht', 'Peso', 1],
      ['Apa semboyan negara Indonesia?', 'Bhinneka Tunggal Ika',
        'Tut Wuri Handayani', 'Merdeka atau Mati', 'Gotong Royong', 0],
      ['Berapa jumlah sila dalam Pancasila?', '4', '5', '6', '7', 1],
    ],
    'Pemrograman': [
      ['Bahasa pemrograman yang dipakai Flutter?', 'Java', 'Kotlin', 'Swift', 'Dart', 3],
      ['Apa kepanjangan HTML?', 'HyperText Markup Language',
        'High Text Machine Language', 'HyperTool Multi Language',
        'Home Text Markup Language', 0],
      ['Simbol komentar satu baris pada Dart dan Java?', '//', '#', '--', '<!-- -->', 0],
      ['Struktur data dengan prinsip LIFO?', 'Queue', 'Stack', 'Array', 'Tree', 1],
      ['Perulangan yang berjalan selama kondisi bernilai benar?', 'if', 'while',
        'switch', 'return', 1],
      ['Perusahaan yang membuat Flutter?', 'Apple', 'Google', 'Microsoft', 'Meta', 1],
      ['Satuan terkecil data komputer?', 'Byte', 'Bit', 'Kilobyte', 'Megabyte', 1],
      ['Bahasa query untuk mengelola database relasional?', 'HTML', 'CSS', 'SQL', 'XML', 2],
      ['Aplikasi version control yang paling populer?', 'Git', 'Docker',
        'Photoshop', 'Excel', 0],
      ['Tipe data untuk bilangan bulat pada Dart?', 'String', 'int', 'bool', 'double', 1],
    ],
    'Geografi': [
      ['Benua terbesar di dunia?', 'Afrika', 'Asia', 'Eropa', 'Amerika Utara', 1],
      ['Samudra terluas di dunia?', 'Atlantik', 'Hindia', 'Pasifik', 'Arktik', 2],
      ['Gunung tertinggi di dunia?', 'K2', 'Kilimanjaro', 'Everest', 'Elbrus', 2],
      ['Sungai terpanjang di Pulau Jawa?', 'Citarum', 'Brantas',
        'Bengawan Solo', 'Serayu', 2],
      ['Apa ibu kota Jepang?', 'Osaka', 'Tokyo', 'Kyoto', 'Seoul', 1],
      ['Negara terluas di dunia?', 'Kanada', 'Tiongkok', 'Rusia', 'Amerika Serikat', 2],
      ['Selat yang memisahkan Pulau Jawa dan Sumatra?', 'Selat Sunda',
        'Selat Malaka', 'Selat Bali', 'Selat Makassar', 0],
      ['Apa ibu kota Australia?', 'Sydney', 'Melbourne', 'Canberra', 'Perth', 2],
      ['Garis lintang 0 derajat disebut?', 'Khatulistiwa', 'Meridian Utama',
        'Garis Balik Utara', 'Garis Tanggal', 0],
      ['Negara yang dijuluki Negeri Sakura?', 'Korea Selatan', 'Jepang',
        'Tiongkok', 'Thailand', 1],
    ],
    'Sains': [
      ['Planet terdekat dari Matahari?', 'Venus', 'Mars', 'Merkurius', 'Bumi', 2],
      ['Apa lambang kimia air?', 'H2O', 'CO2', 'O2', 'NaCl', 0],
      ['Gas yang dihirup manusia untuk bernapas?', 'Oksigen', 'Nitrogen',
        'Karbon dioksida', 'Hidrogen', 0],
      ['Planet terbesar di tata surya?', 'Mars', 'Jupiter', 'Saturnus', 'Neptunus', 1],
      ['Organ yang memompa darah ke seluruh tubuh?', 'Paru-paru', 'Jantung',
        'Ginjal', 'Hati', 1],
      ['Proses tumbuhan membuat makanan dengan bantuan cahaya?', 'Respirasi',
        'Fotosintesis', 'Evaporasi', 'Fermentasi', 1],
      ['Satuan gaya dalam sistem SI?', 'Joule', 'Watt', 'Newton', 'Pascal', 2],
      ['Berapa jumlah planet di tata surya?', '7', '8', '9', '10', 1],
      ['Zat hijau daun disebut?', 'Klorofil', 'Hemoglobin', 'Melanin', 'Keratin', 0],
      ['Titik didih air pada tekanan 1 atm?', '90 C', '100 C', '110 C', '120 C', 1],
    ],
  };

  Future<void> _seed(Database db) async {
    for (final entry in _seedData.entries) {
      final catId = await db.insert('categories', {'name': entry.key});
      for (final d in entry.value) {
        await db.insert('questions', {
          'category_id': catId,
          'question': d[0],
          'option_a': d[1],
          'option_b': d[2],
          'option_c': d[3],
          'option_d': d[4],
          'answer_index': d[5],
        });
      }
    }
  }

  Future<List<Category>> getCategories() async {
    final rows = await (await db).rawQuery('''
      SELECT c.id, c.name, COUNT(q.id) AS question_count
      FROM categories c
      LEFT JOIN questions q ON q.category_id = c.id
      GROUP BY c.id, c.name
      ORDER BY c.id''');
    return rows.map(Category.fromMap).toList();
  }

  /// [categoryId] null = semua kategori.
  Future<List<Question>> getQuestions({int? categoryId}) async {
    final rows = await (await db).query(
      'questions',
      where: categoryId == null ? null : 'category_id = ?',
      whereArgs: categoryId == null ? null : [categoryId],
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<void> saveResult(int score, int total, String categoryName) async {
    await (await db).insert('results', {
      'score': score,
      'total': total,
      'played_at': DateTime.now().toIso8601String(),
      'category_name': categoryName,
    });
  }

  Future<List<Map<String, dynamic>>> getResults() async =>
      (await db).query('results', orderBy: 'id DESC', limit: 10);
}
