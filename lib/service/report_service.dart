import '../persistence/report_dao.dart';
import '../models/report.dart';

class ReportService {
  final Report_Dao _reportDao = Report_Dao();

  Future<void> saveReport(Report report) => _reportDao.insertReport(report);

  Future<List<Map<String, dynamic>>> getReportsComTurma() {
    return _reportDao.getReportsWithTurmaName();
  }

  Future<void> clearReports() => _reportDao.deleteAllReports();

}