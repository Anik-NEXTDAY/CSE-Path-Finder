import 'package:flutter/material.dart';
import '../data/models/quiz_question.dart';
import '../data/models/career_recommendation.dart';
import '../data/repositories/quiz_data.dart';

class QuizProvider extends ChangeNotifier {
  int _currentQuestionIndex = 0;
  final Map<int, QuizOption> _selectedOptions = {};
  List<CareerRecommendation> _recommendations = [];
  bool _isCompleted = false;

  int get currentQuestionIndex => _currentQuestionIndex;
  int get totalQuestions => QuizData.questions.length;
  QuizQuestion get currentQuestion => QuizData.questions[_currentQuestionIndex];
  Map<int, QuizOption> get selectedOptions => _selectedOptions;
  List<CareerRecommendation> get recommendations => _recommendations;
  bool get isCompleted => _isCompleted;

  void selectOption(QuizOption option) {
    _selectedOptions[_currentQuestionIndex] = option;
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentQuestionIndex < totalQuestions - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    } else {
      _finalizeQuiz();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void _finalizeQuiz() {
    final Map<String, int> traitScores = {
      'software': 0,
      'aiData': 0,
      'cybersecurity': 0,
      'infraDevops': 0,
      'management': 0,
      'research': 0,
      'interdisciplinary': 0,
    };

    for (var option in _selectedOptions.values) {
      option.traitWeights.forEach((trait, weight) {
        traitScores[trait] = (traitScores[trait] ?? 0) + weight;
      });
    }

    _recommendations = QuizData.calculateRecommendations(traitScores);
    _isCompleted = true;
    notifyListeners();
  }

  void resetQuiz() {
    _currentQuestionIndex = 0;
    _selectedOptions.clear();
    _recommendations = [];
    _isCompleted = false;
    notifyListeners();
  }
}
