import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../providers/quiz_provider.dart';
import '../providers/auth_provider.dart';

class QuizScreen extends StatefulWidget {
  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int _selectedOptionIndex = -1;
  List<int> _userAnswers = [];
  int _secondsRemaining = 600; // 10:00
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    final total = quizProvider.currentQuiz?.questions.length ?? 0;
    _userAnswers = List.generate(total, (index) => -1);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _timer.cancel();
          }
        });
      }
    });
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final currentQuiz = quizProvider.currentQuiz;

    if (quizProvider.isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (currentQuiz == null || currentQuiz.questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('No quizzes found.'),
              SizedBox(height: 20),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: Text('Back')),
            ],
          ),
        ),
      );
    }

    final totalQuestions = currentQuiz.questions.length;
    final displayIndex = _currentQuestionIndex < totalQuestions ? _currentQuestionIndex : totalQuestions - 1;
    final question = currentQuiz.questions[displayIndex];
    final progress = (displayIndex + 1) / totalQuestions;
    final percentComplete = ((displayIndex + 1) / totalQuestions * 100).toInt();

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FE),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  children: [
                    _buildProgressSection(_currentQuestionIndex + 1, totalQuestions, percentComplete, progress),
                    SizedBox(height: 30),
                    _buildQuestionCard(question.questionText),
                    SizedBox(height: 30),
                    ...List.generate(question.options.length, (index) {
                      return _buildOption(index, question.options[index]);
                    }),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Color(0xFF6B38FB), size: 28),
              SizedBox(width: 8),
              Text(
                'QuizMaster',
                style: GoogleFonts.outfit(color: Color(0xFF6B38FB), fontWeight: FontWeight.bold, fontSize: 22),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Color(0xFFE8EAF6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.timer_outlined, size: 18, color: Color(0xFF8B5A00)),
                SizedBox(width: 8),
                Text(
                  _formatTime(_secondsRemaining),
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Color(0xFF1A1F36), fontSize: 15),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, color: Colors.grey[400], size: 28),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(int current, int total, int percent, double progress) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'QUESTION ${current.toString().padLeft(2, '0')} OF ${total.toString().padLeft(2, '0')}',
              style: GoogleFonts.outfit(color: Color(0xFF5D31D2), fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5),
            ),
            Text(
              '$percent% COMPLETE',
              style: GoogleFonts.outfit(color: Colors.grey[500], fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5),
            ),
          ],
        ),
        SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Color(0xFFE8EAF6),
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF64B5F6)),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(String questionText) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: Color(0xFFE8EAF6), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF6B38FB), size: 24),
          ),
          SizedBox(height: 20),
          Text(
            questionText,
            style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36), height: 1.3),
          ),
          SizedBox(height: 25),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              'https://images.unsplash.com/photo-1532094349884-543bc11b234d?auto=format&fit=crop&q=80&w=1000',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 180,
                color: Color(0xFFE8EAF6),
                child: Icon(Icons.image_not_supported_rounded, color: Color(0xFF6B38FB), size: 40),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(int index, Option option) {
    bool isSelected = _selectedOptionIndex == index;
    String letter = String.fromCharCode(65 + index);

    return GestureDetector(
      onTap: () => setState(() => _selectedOptionIndex = index),
      child: Container(
        margin: EdgeInsets.only(bottom: 15),
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Color(0xFF6B38FB) : Colors.grey[200]!,
            width: 2,
          ),
          boxShadow: isSelected ? [BoxShadow(color: Color(0xFF6B38FB).withOpacity(0.05), blurRadius: 10, offset: Offset(0, 5))] : [],
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: isSelected ? Color(0xFF6B38FB) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? Color(0xFF6B38FB) : Colors.grey[300]!, width: 1.5),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: GoogleFonts.outfit(
                    color: isSelected ? Colors.white : Colors.grey[600],
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Text(
                option.text,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1F36),
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: Color(0xFF5D31D2), size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          if (_currentQuestionIndex > 0)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _currentQuestionIndex--;
                  _selectedOptionIndex = _userAnswers[_currentQuestionIndex];
                });
              },
              icon: Icon(Icons.arrow_back_rounded, color: Colors.grey[600], size: 20),
              label: Text('Previous', style: GoogleFonts.outfit(color: Colors.grey[600], fontWeight: FontWeight.bold)),
            )
          else
            TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.flag_rounded, color: Color(0xFF1976D2), size: 20),
              label: Text('REPORT', style: GoogleFonts.outfit(color: Color(0xFF1976D2), fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            ),
          Spacer(),
          ElevatedButton(
            onPressed: () {
              if (_selectedOptionIndex == -1) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please select an option first!'), behavior: SnackBarBehavior.floating),
                );
                return;
              }

              // Save answer
              _userAnswers[_currentQuestionIndex] = _selectedOptionIndex;

              final currentQuiz = Provider.of<QuizProvider>(context, listen: false).currentQuiz;
              if (_currentQuestionIndex < (currentQuiz?.questions.length ?? 0) - 1) {
                setState(() {
                  _currentQuestionIndex++;
                  _selectedOptionIndex = _userAnswers[_currentQuestionIndex];
                });
              } else {
                // Quiz Finished - Calculate Score
                int score = 0;
                for (int i = 0; i < (currentQuiz?.questions.length ?? 0); i++) {
                  final selectedIdx = _userAnswers[i];
                  if (selectedIdx != -1 && currentQuiz!.questions[i].options[selectedIdx].isCorrect) {
                    score++;
                  }
                }
                
                // Submit score to backend
                Provider.of<AuthProvider>(context, listen: false).submitScore(score);
                
                Navigator.pushReplacementNamed(
                  context, 
                  '/result',
                  arguments: {
                    'score': score,
                    'total': currentQuiz?.questions.length ?? 0,
                    'timeSpent': 600 - _secondsRemaining,
                  },
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6B38FB),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 5,
              shadowColor: Color(0xFF6B38FB).withOpacity(0.4),
            ),
            child: Row(
              children: [
                Text(
                  _currentQuestionIndex < (Provider.of<QuizProvider>(context, listen: false).currentQuiz?.questions.length ?? 0) - 1 
                    ? 'Next Question' 
                    : 'Finish Quiz', 
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)
                ),
                SizedBox(width: 10),
                Icon(
                  _currentQuestionIndex < (Provider.of<QuizProvider>(context, listen: false).currentQuiz?.questions.length ?? 0) - 1 
                    ? Icons.arrow_forward_rounded 
                    : Icons.check_circle_rounded, 
                  size: 20
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
