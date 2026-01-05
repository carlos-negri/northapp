import 'package:chamada/core/database.dart';
import '../models/report.dart';

class Report_Dao {
  Future<void> insertReport(Report report) async {
    final db = await AppDatabase().database;
    await db.insert('reports', report.toMap());
  }


  Future<List<Map<String, dynamic>>> getReportsWithTurmaName() async {
    final db = await AppDatabase().database;
    final result = await db.rawQuery('''
    SELECT r.id, r.data, r.horaInicio, r.horaFim, t.nomeTurma
    FROM reports r
    JOIN turmas t ON r.id_turma = t.id_turma
    ORDER BY 
      substr(r.data, 7, 4) || '-' || substr(r.data, 4, 2) || '-' || substr(r.data, 1, 2) ASC,
      r.horaInicio ASC
  ''');
    return result;
  }

  Future<void> deleteAllReports() async {
    final db = await AppDatabase().database;
    await db.delete('reports');
  }
}
