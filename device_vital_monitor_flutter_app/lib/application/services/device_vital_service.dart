import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/entities/vital.dart';
import '../../domain/repositories/vital_repository.dart';

/// Application service for managing device vitals from native platform
class DeviceVitalService {
  final DeviceVitalRepository _repository;

  const DeviceVitalService(this._repository);

  /// Get current device vitals from native platform
  Future<Either<Failure, Vital>> getCurrentVitals() {
    return _repository.getCurrentVitals();
  }

  /// Watch real-time vital updates from native platform
  Stream<Either<Failure, Vital>> watchVitals() {
    return _repository.watchVitals();
  }
}
