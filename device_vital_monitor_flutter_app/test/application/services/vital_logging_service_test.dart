import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:device_vital_monitor_flutter_app/application/services/vital_logging_service.dart';
import 'package:device_vital_monitor_flutter_app/core/errors/failures.dart';
import 'package:device_vital_monitor_flutter_app/core/utils/either.dart';
import 'package:device_vital_monitor_flutter_app/domain/entities/vital.dart';
import 'package:device_vital_monitor_flutter_app/domain/repositories/vital_repository.dart';
import 'package:device_vital_monitor_flutter_app/domain/value_objects/battery_level.dart';
import 'package:device_vital_monitor_flutter_app/domain/value_objects/memory_usage.dart';
import 'package:device_vital_monitor_flutter_app/domain/value_objects/thermal_value.dart';

import 'vital_logging_service_test.mocks.dart';

@GenerateMocks([VitalLoggingRepository, DeviceVitalRepository])
void main() {
  late VitalLoggingService service;
  late MockVitalLoggingRepository mockLoggingRepository;
  late MockDeviceVitalRepository mockDeviceVitalRepository;

  setUp(() {
    // Provide dummy values for Either types
    provideDummy<Either<Failure, Vital>>(
      Right(Vital(
        deviceId: 'dummy',
        thermalValue: ThermalValue(0),
        batteryLevel: BatteryLevel(50),
        memoryUsage: MemoryUsage(50),
        timestamp: DateTime.now(),
      )),
    );
    provideDummy<Either<Failure, void>>(
      const Right(null),
    );
    
    mockLoggingRepository = MockVitalLoggingRepository();
    mockDeviceVitalRepository = MockDeviceVitalRepository();
    service = VitalLoggingService(mockLoggingRepository, mockDeviceVitalRepository);
  });

  group('VitalLoggingService', () {
    final testVital = Vital(
      deviceId: 'test_device_123',
      thermalValue: ThermalValue(1),
      batteryLevel: BatteryLevel(85),
      memoryUsage: MemoryUsage(75),
      timestamp: DateTime(2026, 2, 1, 12, 0),
    );

    group('logCurrentVitals', () {
      test('should successfully log current vitals when device vitals are retrieved', () async {
        // Arrange
        when(mockDeviceVitalRepository.getCurrentVitals())
            .thenAnswer((_) async => Right(testVital));
        when(mockLoggingRepository.logVital(any))
            .thenAnswer((_) async => const Right(null));

        // Act
        final result = await service.logCurrentVitals();

        // Assert
        expect(result.isRight, true);
        verify(mockDeviceVitalRepository.getCurrentVitals()).called(1);
        verify(mockLoggingRepository.logVital(testVital)).called(1);
      });

      test('should return failure when device vitals retrieval fails', () async {
        // Arrange
        final failure = const ServerFailure(message: 'Failed to get device vitals');
        when(mockDeviceVitalRepository.getCurrentVitals())
            .thenAnswer((_) async => Left(failure));

        // Act
        final result = await service.logCurrentVitals();

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (f) => expect(f, failure),
          (_) => fail('Should return failure'),
        );
        verify(mockDeviceVitalRepository.getCurrentVitals()).called(1);
        verifyNever(mockLoggingRepository.logVital(any));
      });

      test('should return failure when logging to backend fails', () async {
        // Arrange
        final failure = NetworkFailure.unknown(message: 'Network error');
        when(mockDeviceVitalRepository.getCurrentVitals())
            .thenAnswer((_) async => Right(testVital));
        when(mockLoggingRepository.logVital(any))
            .thenAnswer((_) async => Left(failure));

        // Act
        final result = await service.logCurrentVitals();

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (f) => expect(f, failure),
          (_) => fail('Should return failure'),
        );
        verify(mockDeviceVitalRepository.getCurrentVitals()).called(1);
        verify(mockLoggingRepository.logVital(testVital)).called(1);
      });
    });

    group('logVital', () {
      test('should successfully log a specific vital', () async {
        // Arrange
        when(mockLoggingRepository.logVital(any))
            .thenAnswer((_) async => const Right(null));

        // Act
        final result = await service.logVital(testVital);

        // Assert
        expect(result.isRight, true);
        verify(mockLoggingRepository.logVital(testVital)).called(1);
      });

      test('should return failure when logging fails', () async {
        // Arrange
        final failure = const ServerFailure(message: 'Server error');
        when(mockLoggingRepository.logVital(any))
            .thenAnswer((_) async => Left(failure));

        // Act
        final result = await service.logVital(testVital);

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (f) => expect(f, failure),
          (_) => fail('Should return failure'),
        );
        verify(mockLoggingRepository.logVital(testVital)).called(1);
      });
    });

    group('deviceVitalRepository getter', () {
      test('should expose device vital repository', () {
        // Act
        final repository = service.deviceVitalRepository;

        // Assert
        expect(repository, mockDeviceVitalRepository);
      });
    });
  });
}
