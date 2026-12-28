class QuizAttempt {
  const QuizAttempt({
    this.id,
    required this.category,
    required this.score,
    required this.total,
    required this.percentage,
    required this.completedAt,
  });

  final int? id;
  final String category;
  final int score;
  final int total;
  final double percentage;
  final DateTime completedAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'category': category,
      'score': score,
      'total': total,
      'percentage': percentage,
      'completed_at': completedAt.toIso8601String(),
    };
  }

  factory QuizAttempt.fromMap(Map<String, Object?> map) {
    return QuizAttempt(
      id: map['id'] as int?,
      category: (map['category'] as String?) ?? 'All Categories',
      score: (map['score'] as int?) ?? 0,
      total: (map['total'] as int?) ?? 0,
      percentage: (map['percentage'] as num?)?.toDouble() ?? 0.0,
      completedAt: DateTime.tryParse((map['completed_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
