import '../quiz_model.dart';
class QuizState {
  final bool isLoading;
  final List<QuizModel>? list;
  final bool isError;

  QuizState({
    this.isLoading = false,
    this.list,
    this.isError = false,
  });

  QuizState copyWith({
    bool? isLoading,
    List<QuizModel>? list,
    bool? isError,
  }) {
    return QuizState(
      isLoading: isLoading ?? this.isLoading,
      list: list ?? this.list,
      isError: isError ?? this.isError,
    );
  }
}