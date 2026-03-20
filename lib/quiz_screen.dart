import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/quizz_cubit.dart';
import 'cubit/quizz_state.dart';
import 'quiz_model.dart';
import 'result_screen.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: BlocBuilder<QuizCubit, QuizState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.isError) {
            return const Center(child: Text('Ошибка загрузки'));
          }
          if (state.list != null && state.list!.isNotEmpty) {
            return QuizLogicView(questions: state.list!);
          }
          return const Center(child: Text('Нет данных'));
        },
      ),
    );
  }
}

class QuizLogicView extends StatefulWidget {
  final List<QuizModel> questions;

  const QuizLogicView({super.key, required this.questions});

  @override
  State<QuizLogicView> createState() => _QuizLogicViewState();
}

class _QuizLogicViewState extends State<QuizLogicView> {
  int currentQuestionIndex = 0;
  int correctAnswers = 0;
  int incorrectAnswers = 0;

  int totalTimeSpent = 0;
  Timer? totalTimer;

  int timeLeft = 15;
  Timer? questionTimer;

  bool isAnswering = false;
  String? selectedAnswer;
  late List<String> currentAnswers;

  @override
  void initState() {
    super.initState();
    _prepareQuestion();
    _startTimers();
  }

  void _prepareQuestion() {
    final currentQuestion = widget.questions[currentQuestionIndex];
    currentAnswers = List<String>.from(currentQuestion.incorrectAnswers);
    currentAnswers.add(currentQuestion.correctAnswer);
    currentAnswers.shuffle();
  }

  void _startTimers() {
    totalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      totalTimeSpent++;
    });
    _startQuestionTimer();
  }

  void _startQuestionTimer() {
    timeLeft = 15;
    questionTimer?.cancel();
    questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (timeLeft > 0) {
          timeLeft--;
        } else {
          _handleTimeOut();
        }
      });
    });
  }

  void _handleTimeOut() async {
    if (isAnswering) return;
    setState(() {
      isAnswering = true;
      selectedAnswer = null;
      incorrectAnswers++;
    });
    await Future.delayed(const Duration(seconds: 2));
    _nextQuestion();
  }

  void _checkAnswer(String answer) async {
    if (isAnswering) return;

    setState(() {
      isAnswering = true;
      selectedAnswer = answer;
      questionTimer?.cancel();

      if (answer == widget.questions[currentQuestionIndex].correctAnswer) {
        correctAnswers++;
      } else {
        incorrectAnswers++;
      }
    });

    await Future.delayed(const Duration(seconds: 2));
    _nextQuestion();
  }

  void _nextQuestion() {
    if (currentQuestionIndex < widget.questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        isAnswering = false;
        selectedAnswer = null;
        _prepareQuestion();
      });
      _startQuestionTimer();
    } else {
      totalTimer?.cancel();
      questionTimer?.cancel();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            correctAnswers: correctAnswers,
            incorrectAnswers: incorrectAnswers,
            totalTime: totalTimeSpent,
            category: widget.questions.first.category,
            totalQuestions: widget.questions.length,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    totalTimer?.cancel();
    questionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.questions[currentQuestionIndex];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    currentQuestion.category,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${currentQuestionIndex + 1}/${widget.questions.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 15),

            LinearProgressIndicator(
              value: (currentQuestionIndex + 1) / widget.questions.length,
              backgroundColor: Colors.grey[300],
              color: Colors.blueAccent,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 30),

            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: timeLeft / 15,
                      backgroundColor: Colors.grey[300],
                      color: timeLeft <= 5 ? Colors.red : Colors.blueAccent,
                      strokeWidth: 6,
                    ),
                  ),
                  Text(
                    '$timeLeft',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: timeLeft <= 5 ? Colors.red : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Text(
                currentQuestion.question,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),

            Expanded(
              child: ListView.builder(
                itemCount: currentAnswers.length,
                itemBuilder: (context, index) {
                  final answer = currentAnswers[index];

                  Color buttonColor = Colors.white;
                  Color textColor = Colors.black87;
                  Color borderColor = Colors.grey[300]!;

                  if (isAnswering) {
                    if (answer == currentQuestion.correctAnswer) {
                      buttonColor = Colors.green;
                      textColor = Colors.white;
                      borderColor = Colors.green;
                    } else if (answer == selectedAnswer) {
                      buttonColor = Colors.red;
                      textColor = Colors.white;
                      borderColor = Colors.red;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: InkWell(
                      onTap: () => _checkAnswer(answer),
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: buttonColor,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: borderColor, width: 2),
                        ),
                        child: Text(
                          answer,
                          style: TextStyle(fontSize: 16, color: textColor),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}