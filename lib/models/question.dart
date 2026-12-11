class Question {
  final int? id;
  final int? categoryId;
  final String text;
  final List<String> options;
  final int answerIndex;

  Question({
    this.id,
    this.categoryId,
    required this.text,
    required this.options,
    required this.answerIndex,
  });

  factory Question.fromMap(Map<String, dynamic> m) => Question(
        id: m['id'] as int?,
        categoryId: m['category_id'] as int?,
        text: m['question'] as String,
        options: [
          m['option_a'] as String,
          m['option_b'] as String,
          m['option_c'] as String,
          m['option_d'] as String,
        ],
        answerIndex: m['answer_index'] as int,
      );
}
