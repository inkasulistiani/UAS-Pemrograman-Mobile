import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/category.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatelessWidget {
  final int score, total, timeouts; // score = jumlah jawaban benar
  final Category? category; // null = semua kategori
  final int secondsPerQuestion;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    this.timeouts = 0,
    this.category,
    this.secondsPerQuestion = defaultSecondsPerQuestion,
  });

  String get _message {
    final pct = total == 0 ? 0 : score / total * 100;
    if (pct >= 80) return 'Luar biasa!';
    if (pct >= 60) return 'Bagus!';
    return 'Ayo coba lagi!';
  }

  @override
  Widget build(BuildContext context) {
    final points = score * pointsPerCorrect;
    final pct = total == 0 ? 0 : (score / total * 100).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil'), automaticallyImplyLeading: false),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Kategori: ${category?.name ?? 'Semua'}',
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 12),
            const Text('Skor Akhir', style: TextStyle(fontSize: 18)),
            Text('$points',
                style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: Colors.lightBlueAccent)),
            Text(_message, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text('Benar $score dari $total soal ($pct%)',
                style: const TextStyle(fontSize: 16)),
            if (timeouts > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Waktu habis: $timeouts soal',
                    style: const TextStyle(color: Colors.orange)),
              ),
            const SizedBox(height: 28),
            FilledButton.icon(
              icon: const Icon(Icons.replay),
              label: const Text('Restart Quiz'),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizScreen(
                    category: category,
                    secondsPerQuestion: secondsPerQuestion,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali ke Beranda'),
            ),
          ]),
        ),
      ),
    );
  }
}
