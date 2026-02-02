import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/entities/vital.dart';
import '../../domain/repositories/vital_repository.dart';
import '../data_sources/vital_history_remote_data_source.dart';

/// Implementation of VitalHistoryRepository
class VitalHistoryRepositoryImpl implements VitalHistoryRepository {
  final VitalHistoryRemoteDataSource _remoteDataSource;

  VitalHistoryRepositoryImpl({
    required VitalHistoryRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<Vital>>> getVitalsInRange() async {
    try {
      final vitalModels = await _remoteDataSource.getVitalsInRange();
      
      return Right(vitalModels);
    } on NetworkException catch (e) {
      return Left(NetworkFailure.unknown(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error fetching vitals in range: $e'));
    }
  }
}
