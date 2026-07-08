import '../repositories/report_repository.dart';

class ReportService {
  final _repository = ReportRepository();

  Future<Map<String, Object?>> dashboardToday() => _repository.summary();

  Future<Map<String, Object?>> custom(DateTime start, DateTime end) {
    return _repository.summary(start: start, end: end);
  }
}
