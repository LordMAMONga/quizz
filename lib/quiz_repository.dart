import 'package:dio/dio.dart';
import 'quiz_model.dart';

class QuizRepository {
  final Dio dio = Dio();

  Future<List<QuizModel>> fetchQuestions() async {
    final response = await dio.get('https://opentdb.com/api.php?amount=10&type=multiple');

    if (response.statusCode == 200) {
      final List results = response.data['results'];
      return results.map((e) => QuizModel.fromJson(e)).toList();
    } else {
      throw Exception('Ошибка загрузки вопросов');
    }
  }
}