import 'dart:async';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../database/db_helper.dart';
import '../models/category.dart';
import '../models/question.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  /// null = semua kategori.
  final Category? category;
  final int secondsPerQuestion;

  const QuizScreen({
    super.key,
    this.category,
    this.secondsPerQuestion = defaultSecondsPerQuestion,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> questions = [];
  int index = 0, score = 0, timeouts = 0; // score = jumlah jawaban benar
  int? selected; // null = belum menjawab, -1 = waktu habis
  bool loading = true;

  Timer? _timer;
  late int remaining = widget.secondsPerQuestion;

  bool get _timerEnabled => widget.secondsPerQuestion > 0;
  String get _categoryName => widget.category?.name ?? 'Semua';
  int get _points => score * pointsPerCorrect;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await DBHelper.instance.getQuestions(categoryId: widget.category?.id);
    all.shuffle();
    if (!mounted) return;
    setState(() {
      questions = all.take(questionsPerQuiz).toList();
      loading = false;
    });
    if (questions.isNotEmpty && _timerEnabled) _startTimer();
  }

  void _startTimer({bool reset = true}) {
    _timer?.cancel();
    if (reset) setState(() => remaining = widget.secondsPerQuestion);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (remaining <= 1) {
        t.cancel();
        setState(() {
          remaining = 0;
          selected = -1; // waktu habis: tanpa jawaban, skor tidak bertambah
          timeouts++;
        });
      } else {
        setState(() => remaining--);
      }
    });
  }

  void _answer(int i) {
    if (selected != null) return; // cegah jawab dua kali / setelah waktu habis
    _timer?.cancel();
    setState(() {
      selected = i;
      if (i == questions[index].answerIndex) score++;
    });
  }

  Future<void> _next() async {
    if (index < questions.length - 1) {
      setState(() {
        index++;
        selected = null;
      });
      if (_timerEnabled) _startTimer();
    } else {
      _timer?.cancel();
      await DBHelper.instance.saveResult(score, questions.length, _categoryName);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: score,
            total: questions.length,
            timeouts: timeouts,
            category: widget.category,
            secondsPerQuestion: widget.secondsPerQuestion,
          ),
        ),
      );
    }
  }

  /// Restart quiz: acak ulang soal, reset skor dan progres.
  void _restart() {
    _timer?.cancel();
    setState(() {
      loading = true;
      index = 0;
      score = 0;
      timeouts = 0;
      selected = null;
    });
    _load();
  }

  Future<void> _confirmRestart() async {
    _timer?.cancel(); // jeda timer selama dialog tampil
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Restart quiz?'),
        content: const Text('Progres dan skor saat ini akan direset.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Restart')),
        ],
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      _restart();
    } else if (selected == null && _timerEnabled) {
      _startTimer(reset: false); // lanjutkan timer dari sisa waktu
    }
  }

  Color? _color(int i) {
    if (selected == null) return null;
    if (i == questions[index].answerIndex) return Colors.green;
    if (i == selected) return Colors.red;
    return null;
  }

  String _label(Question q, int i) => '${String.fromCharCode(65 + i)}. ${q.options[i]}';

  /// Feedback benar/salah setelah menjawab.
  Widget _feedback(Question q) {
    if (selected == null) return const SizedBox.shrink();
    final String msg;
    final Color color;
    final IconData icon;
    if (selected == -1) {
      msg = 'Waktu habis! Jawaban benar: ${_label(q, q.answerIndex)}';
      color = Colors.orange;
      icon = Icons.timer_off;
    } else if (selected == q.answerIndex) {
      msg = 'Benar! +$pointsPerCorrect poin';
      color = Colors.green;
      icon = Icons.check_circle;
    } else {
      msg = 'Salah! Jawaban benar: ${_label(q, q.answerIndex)}';
      color = Colors.red;
      icon = Icons.cancel;
    }
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(_categoryName)),
        body: const Center(child: Text('Belum ada soal di kategori ini')),
      );
    }
    final q = questions[index];
    final urgent = _timerEnabled && remaining <= 5 && selected == null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Time!'),
        actions: [
          IconButton(
            tooltip: 'Restart quiz',
            icon: const Icon(Icons.restart_alt),
            onPressed: _confirmRestart,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Progress indicator + skor
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Soal ${index + 1}/${questions.length}',
                style: const TextStyle(color: Colors.white70)),
            Text('Score: $_points',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.lightBlueAccent)),
          ]),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (index + 1) / questions.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          if (_timerEnabled) ...[
            const SizedBox(height: 12),
            Row(children: [
              Icon(Icons.timer, size: 18, color: urgent ? Colors.red : null),
              const SizedBox(width: 6),
              Text('$remaining dtk',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: urgent ? Colors.red : null)),
              const SizedBox(width: 12),
              Expanded(
                child: LinearProgressIndicator(
                  value: remaining / widget.secondsPerQuestion,
                  color: urgent ? Colors.red : Colors.amber,
                ),
              ),
            ]),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(q.text,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                for (int i = 0; i < q.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _color(i),
                        foregroundColor: _color(i) == null ? null : Colors.white,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.all(14),
                      ),
                      onPressed: () => _answer(i),
                      child: Text(_label(q, i)),
                    ),
                  ),
                _feedback(q),
              ]),
            ),
          ),
          if (selected != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FilledButton(
                onPressed: _next,
                child: Text(index == questions.length - 1 ? 'Lihat Hasil' : 'Lanjut'),
              ),
            ),
        ]),
      ),
    );
  }
}
