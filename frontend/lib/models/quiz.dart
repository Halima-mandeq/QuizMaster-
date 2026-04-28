class Option {
  final String text;
  final bool isCorrect;

  Option({required this.text, required this.isCorrect});

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(
      text: json['text'],
      isCorrect: json['isCorrect'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isCorrect': isCorrect,
    };
  }
}

class Question {
  final String id;
  final String questionText;
  final List<Option> options;
  final int points;

  Question({
    required this.id,
    required this.questionText,
    required this.options,
    required this.points,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['_id'] ?? '',
      questionText: json['questionText'],
      options: (json['options'] as List?)
              ?.map((o) => Option.fromJson(o))
              .toList() ??
          [],
      points: json['points'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionText': questionText,
      'options': options.map((o) => o.toJson()).toList(),
      'points': points,
    };
  }
}

class Quiz {
  final String id;
  final String title;
  final String description;
  final String category;
  final int durationInMinutes;
  final List<Question> questions;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.durationInMinutes,
    required this.questions,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['_id'],
      title: json['title'],
      description: json['description'] ?? '',
      category: json['category'],
      durationInMinutes: json['durationInMinutes'] ?? 10,
      questions: (json['questions'] as List?)
              ?.map((q) => Question.fromJson(q))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'durationInMinutes': durationInMinutes,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }
}
