import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/entities/vital.dart';
import '../../domain/repositories/vital_repository.dart';

/// Application service for managing historical vital data
class VitalHistoryService {
  final VitalHistoryRepository _repository;

  const VitalHistoryService(this._repository);

  /// Get vitals within a date range
  Future<Either<Failure, List<Vital>>> getVitalsInRange() {
    return _repository.getVitalsInRange();
  }
}
