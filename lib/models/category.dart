class Category {
  final int id;
  final String name;
  final int questionCount;

  const Category({
    required this.id,
    required this.name,
    this.questionCount = 0,
  });

  factory Category.fromMap(Map<String, dynamic> m) => Category(
        id: m['id'] as int,
        name: m['name'] as String,
        questionCount: (m['question_count'] as int?) ?? 0,
      );
}
