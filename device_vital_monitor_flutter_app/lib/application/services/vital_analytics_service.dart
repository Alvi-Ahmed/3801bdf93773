import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/repositories/vital_repository.dart';

/// Application service for vital analytics and insights
class VitalAnalyticsService {
  final VitalAnalyticsRepository _repository;

  const VitalAnalyticsService(this._repository);

  /// Get comprehensive analytics summary
  Future<Either<Failure, VitalAnalyticsSummary>> getAnalyticsSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _repository.getAnalyticsSummary(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
