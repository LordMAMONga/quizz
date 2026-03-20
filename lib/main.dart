import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizz/quiz_repository.dart';
import 'package:quizz/quiz_screen.dart';

import 'cubit/quizz_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (context) => QuizCubit(repository: QuizRepository())..getQuiz(),
        child: const QuizScreen(),
      ),
    );
  }
}
