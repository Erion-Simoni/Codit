class Resource {
  final String type;
  final String title;
  final String url;
  final String description;

  Resource({required this.type, required this.title, required this.url, this.description = ''});
}

class Quiz {
  final String question;
  final List<String> options;
  final String answer;

  Quiz({required this.question, required this.options, required this.answer});
}

class HandsOnTask {
  final String type;
  final String description;

  HandsOnTask({required this.type, required this.description});
}

class Lesson {
  final String id;
  final String title;
  final String summary;
  final List<Resource> resources;
  final List<Quiz> quiz;
  final HandsOnTask? handsOn;

  Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.resources,
    required this.quiz,
    this.handsOn,
  });
}
