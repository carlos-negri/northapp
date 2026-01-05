class Report {
  final int? id;
  final String data;
  final int? id_turma;
  final String horaInicio;
  final String horaFim;

  Report({
    this.id,
    required this.data,
    required this.id_turma,
    required this.horaInicio,
    required this.horaFim,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'data': data,
      'id_turma': id_turma,
      'horaInicio': horaInicio,
      'horaFim': horaFim,
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'],
      data: map['data'],
      id_turma: map['id_turma'],
      horaInicio: map['horaInicio'],
      horaFim: map['horaFim'],
    );
  }
}
