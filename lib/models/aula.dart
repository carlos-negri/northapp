import 'dart:ffi';

class Lesson {
  final int? id_aula;
  final int? id_turma;
  final String lessonDate;
  final String lessonTime;
  final double lessonHours;



  Lesson({
    this.id_aula,
    required this.lessonDate,
    required this.lessonTime,
    required this.lessonHours,
    required this.id_turma,

  });

  Map<String, dynamic> toMap() {
    return {
      'id_aula': id_aula,
      'id_turma': id_turma,
      'lessonTime': lessonTime,
      'lessonDate': lessonDate,
      'lessonHours': lessonHours,
    };
  }

  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id_aula: map['id_aula'],
      id_turma: map['id_turma'],
      lessonTime: map['lessonTime'],
      lessonDate: map['lessonDate'],
      lessonHours: map['lessonHours'],

    );
  }
}
