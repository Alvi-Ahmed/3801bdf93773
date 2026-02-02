import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/entities/vital.dart';
import '../../domain/repositories/vital_repository.dart';

/// Application service for logging device vitals to backend
class VitalLoggingService {
  final VitalLoggingRepository _repository;
  final DeviceVitalRepository _deviceVitalRepository;

  const VitalLoggingService(this._repository, this._deviceVitalRepository);

  /// Expose device vital repository for accessing vitals
  DeviceVitalRepository get deviceVitalRepository => _deviceVitalRepository;

  /// Log current device vitals to backend
  Future<Either<Failure, void>> logCurrentVitals() async {
    final currentVitalsResult = await _deviceVitalRepository.getCurrentVitals();
    
    return currentVitalsResult.fold(
      (failure) => Left(failure),
      (vital) => _repository.logVital(vital),
    );
  }

  /// Log a specific vital to backend
  Future<Either<Failure, void>> logVital(Vital vital) {
    return _repository.logVital(vital);
  }
}
