import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/entities/vital.dart';
import '../../domain/repositories/vital_repository.dart';
import '../data_sources/vital_logging_remote_data_source.dart';

/// Implementation of VitalLoggingRepository
class VitalLoggingRepositoryImpl implements VitalLoggingRepository {
  final VitalLoggingRemoteDataSource _remoteDataSource;

  VitalLoggingRepositoryImpl({
    required VitalLoggingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, void>> logVital(Vital vital) async {
    try {
      await _remoteDataSource.logVital(vital);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure.unknown(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error logging vital: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> logVitals({
    required String deviceId,
    required int thermalValue,
    required int batteryLevel,
    required int memoryUsage,
  }) async {
    try {
      await _remoteDataSource.logVitalData(
        deviceId: deviceId,
        thermalValue: thermalValue,
        batteryLevel: batteryLevel,
        memoryUsage: memoryUsage,
      );
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure.unknown(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error logging vital: $e'));
    }
  }
}
