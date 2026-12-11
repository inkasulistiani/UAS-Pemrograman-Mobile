import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/models/category.dart';
import 'package:quiz_app/models/question.dart';

void main() {
  test('Question.fromMap memetakan kolom dengan benar', () {
    final q = Question.fromMap({
      'id': 1,
      'category_id': 2,
      'question': 'Ibu kota Indonesia?',
      'option_a': 'Bandung',
      'option_b': 'Jakarta',
      'option_c': 'Surabaya',
      'option_d': 'Medan',
      'answer_index': 1,
    });
    expect(q.categoryId, 2);
    expect(q.options.length, 4);
    expect(q.options[q.answerIndex], 'Jakarta');
  });

  test('Category.fromMap membaca jumlah soal', () {
    final c = Category.fromMap({'id': 3, 'name': 'Sains', 'question_count': 4});
    expect(c.name, 'Sains');
    expect(c.questionCount, 4);
  });
}
