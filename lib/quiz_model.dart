class QuizModel {
  final String category;
  final String question;
  final String correctAnswer;
  final List<String> incorrectAnswers;

  QuizModel({
    required this.category,
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      category: json['category'],
      question: json['question'],
      correctAnswer: json['correct_answer'],
      incorrectAnswers: List<String>.from(json['incorrect_answers']),
    );
  }
}