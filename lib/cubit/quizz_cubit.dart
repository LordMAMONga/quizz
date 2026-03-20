import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizz/cubit/quizz_state.dart';

import '../quiz_repository.dart';

class QuizCubit extends Cubit<QuizState> {
  final QuizRepository repository;

  QuizCubit({required this.repository}) : super(QuizState());

  Future<void> getQuiz() async {
    emit(state.copyWith(isLoading: true, isError: false));

    try {
      final list = await repository.fetchQuestions();

      emit(state.copyWith(isLoading: false, list: list));

    } catch (e) {
      emit(state.copyWith(isLoading: false, isError: true));
    }
  }
}