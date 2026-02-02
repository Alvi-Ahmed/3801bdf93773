import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/entities/vital.dart';
import '../../domain/repositories/vital_repository.dart';
import '../data_sources/vital_platform_data_source.dart';

/// Implementation of DeviceVitalRepository
class DeviceVitalRepositoryImpl implements DeviceVitalRepository {
  final VitalPlatformDataSource platformDataSource;

  DeviceVitalRepositoryImpl({
    required this.platformDataSource,
  });

  @override
  Future<Either<Failure, Vital>> getCurrentVitals() async {
    try {
      final vital = await platformDataSource.getDeviceVitals();
      return Right(vital);
    } on PlatformChannelException catch (e) {
      return Left(PlatformChannelFailure(message: e.message, code: e.code));
    }
  }

  @override
  Stream<Either<Failure, Vital>> watchVitals() async* {

    try {
      await for (final vital in platformDataSource.watchVitals()) {
        yield Right(vital);
      }
    } on PlatformChannelException catch (e) {
      yield Left(PlatformChannelFailure(message: e.message, code: e.code));
    }
  }
}
