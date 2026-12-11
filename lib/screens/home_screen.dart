import 'package:flutter/material.dart';
import '../constants.dart';
import '../database/db_helper.dart';
import '../models/category.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Category>> categories;
  late Future<List<Map<String, dynamic>>> history;
  Category? selected; // null = semua kategori

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    categories = DBHelper.instance.getCategories();
    history = DBHelper.instance.getResults();
  }

  Future<void> _start() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuizScreen(category: selected)),
    );
    if (!mounted) return;
    setState(_refresh);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Quiz App')),
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Pilih Kategori',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FutureBuilder<List<Category>>(
              future: categories,
              builder: (c, s) {
                if (!s.hasData) return const LinearProgressIndicator();
                return Wrap(spacing: 8, runSpacing: 4, children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: selected == null,
                    onSelected: (_) => setState(() => selected = null),
                  ),
                  for (final cat in s.data!)
                    ChoiceChip(
                      label: Text('${cat.name} (${cat.questionCount})'),
                      selected: selected?.id == cat.id,
                      onSelected: (_) => setState(() => selected = cat),
                    ),
                ]);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              '$questionsPerQuiz soal per sesi, 4 pilihan jawaban, '
              '$pointsPerCorrect poin per jawaban benar.',
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ElevatedButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.play_arrow),
                label: Text('Mulai Quiz${selected == null ? '' : ' - ${selected!.name}'}'),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Riwayat Skor',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: history,
              builder: (c, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = s.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('Belum ada riwayat'));
                }
                return ListView(
                  children: list.map((r) {
                    final date = r['played_at']
                        .toString()
                        .substring(0, 16)
                        .replaceFirst('T', ' ');
                    final cat = r['category_name'] ?? 'Semua';
                    final points = (r['score'] as int) * pointsPerCorrect;
                    return ListTile(
                      leading: const Icon(Icons.emoji_events),
                      title: Text(
                          'Skor: $points  (${r['score']}/${r['total']} benar)'),
                      subtitle: Text('$cat  |  $date'),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ]),
      );
}
