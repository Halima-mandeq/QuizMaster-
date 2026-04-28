import 'package:flutter/material.dart';
import '../models/quiz.dart';
import '../services/api_service.dart';

class QuizProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Quiz> _quizzes = [];
  List<dynamic> _categories = [];
  Quiz? _currentQuiz;
  bool _isLoading = false;

  List<Quiz> get quizzes => _quizzes;
  List<dynamic> get categories => _categories;
  Quiz? get currentQuiz => _currentQuiz;
  bool get isLoading => _isLoading;

  Future<void> fetchQuizzes() async {
    _isLoading = true;
    notifyListeners();
    try {
      final List<dynamic> data = await _apiService.getQuizzes();
      _quizzes = data.map((json) => Quiz.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching quizzes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      _categories = await _apiService.getCategories();
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(Map<String, dynamic> categoryData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.createCategory(categoryData);
      await fetchCategories();
    } catch (e) {
      debugPrint('Error adding category: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> editCategory(String id, Map<String, dynamic> categoryData) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.updateCategory(id, categoryData);
      await fetchCategories();
    } catch (e) {
      debugPrint('Error updating category: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeCategory(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.deleteCategory(id);
      await fetchCategories();
    } catch (e) {
      debugPrint('Error deleting category: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCurrentQuiz(Quiz quiz) {
    _currentQuiz = quiz;
    notifyListeners();
  }

  // Helper to start a quiz from a category
  Future<void> startQuizByCategory(String categoryName) async {
    _isLoading = true;
    notifyListeners();
    try {
      await fetchQuizzes();
      var quizzesInCategory = _quizzes.where((q) => q.category == categoryName).toList();
      
      // If no quizzes found in backend, use high-fidelity mock data for the demo
      if (quizzesInCategory.isEmpty) {
        _currentQuiz = _getMockQuiz(categoryName);
      } else {
        _currentQuiz = quizzesInCategory.first;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Quiz _getMockQuiz(String category) {
    return Quiz(
      id: 'mock_1',
      title: '$category Challenge',
      description: 'Test your knowledge in $category with this premium quiz.',
      category: category,
      durationInMinutes: 10,
      questions: [
        Question(
          id: 'q_1',
          questionText: category == 'Science' 
            ? 'Which chemical element has the symbol \'Au\' and is known for its high conductivity and resistance to corrosion?'
            : 'What is the fundamental concept behind this $category challenge?',
          options: category == 'Science' 
            ? [
                Option(text: 'Silver', isCorrect: false),
                Option(text: 'Gold', isCorrect: true),
                Option(text: 'Copper', isCorrect: false),
                Option(text: 'Platinum', isCorrect: false),
              ]
            : [
                Option(text: 'Option A', isCorrect: true),
                Option(text: 'Option B', isCorrect: false),
                Option(text: 'Option C', isCorrect: false),
                Option(text: 'Option D', isCorrect: false),
              ],
          points: 10,
        ),
        Question(
          id: 'q_2',
          questionText: 'What is the second most important fact in $category?',
          options: [
            Option(text: 'Fact A', isCorrect: true),
            Option(text: 'Fact B', isCorrect: false),
            Option(text: 'Fact C', isCorrect: false),
            Option(text: 'Fact D', isCorrect: false),
          ],
          points: 10,
        ),
      ],
    );
  }
  List<Map<String, dynamic>> get allQuestions {
    List<Map<String, dynamic>> questions = [];
    for (var quiz in _quizzes) {
      if (quiz.questions != null) {
        for (var q in quiz.questions) {
          questions.add({
            'quizId': quiz.id,
            'quizTitle': quiz.title,
            'category': quiz.category,
            'questionText': q.questionText,
            'options': q.options.map((o) => {'text': o.text, 'isCorrect': o.isCorrect}).toList(),
            'points': q.points,
            'id': q.id,
          });
        }
      }
    }
    return questions;
  }

  Future<void> addQuiz(Map<String, dynamic> quizData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.createQuiz(quizData);
      await fetchQuizzes();
      await fetchCategories(); // Refresh category counts
    } catch (e) {
      debugPrint('Error adding quiz: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> editQuiz(String id, Map<String, dynamic> quizData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.updateQuiz(id, quizData);
      await fetchQuizzes();
      await fetchCategories(); // Refresh category counts
    } catch (e) {
      debugPrint('Error updating quiz: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeQuiz(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.deleteQuiz(id);
      await fetchQuizzes();
      await fetchCategories(); // Refresh category counts
    } catch (e) {
      debugPrint('Error deleting quiz: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateCategoryOrder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _categories.removeAt(oldIndex);
    _categories.insert(newIndex, item);
    notifyListeners();

    try {
      List<Map<String, dynamic>> orders = [];
      for (int i = 0; i < _categories.length; i++) {
        orders.add({'id': _categories[i]['_id'], 'order': i});
      }
      await _apiService.reorderCategories(orders);
    } catch (e) {
      debugPrint('Error reordering categories: $e');
      await fetchCategories(); // Revert on error
    }
  }
}
