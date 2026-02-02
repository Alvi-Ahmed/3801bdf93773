import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:device_vital_monitor_flutter_app/core/errors/exceptions.dart';
import 'package:device_vital_monitor_flutter_app/core/errors/failures.dart';
import 'package:device_vital_monitor_flutter_app/domain/entities/vital.dart';
import 'package:device_vital_monitor_flutter_app/domain/value_objects/battery_level.dart';
import 'package:device_vital_monitor_flutter_app/domain/value_objects/memory_usage.dart';
import 'package:device_vital_monitor_flutter_app/domain/value_objects/thermal_value.dart';
import 'package:device_vital_monitor_flutter_app/infrastructure/data_sources/vital_logging_remote_data_source.dart';
import 'package:device_vital_monitor_flutter_app/infrastructure/repositories/vital_logging_repository_impl.dart';

import 'vital_logging_repository_impl_test.mocks.dart';

@GenerateMocks([VitalLoggingRemoteDataSource])
void main() {
  late VitalLoggingRepositoryImpl repository;
  late MockVitalLoggingRemoteDataSource mockRemoteDataSource;

  setUp(() {
    mockRemoteDataSource = MockVitalLoggingRemoteDataSource();
    repository = VitalLoggingRepositoryImpl(remoteDataSource: mockRemoteDataSource);
  });

  group('VitalLoggingRepositoryImpl', () {
    final testVital = Vital(
      deviceId: 'android_device_12345',
      thermalValue: ThermalValue(1),
      batteryLevel: BatteryLevel(90),
      memoryUsage: MemoryUsage(80),
      timestamp: DateTime(2026, 2, 1, 10, 0),
    );

    group('logVital', () {
      test('should return Right when remote data source succeeds', () async {
        // Arrange
        when(mockRemoteDataSource.logVital(any))
            .thenAnswer((_) async => Future.value());

        // Act
        final result = await repository.logVital(testVital);

        // Assert
        expect(result.isRight, true);
        verify(mockRemoteDataSource.logVital(testVital)).called(1);
      });

      test('should return NetworkFailure when NetworkException is thrown', () async {
        // Arrange
        when(mockRemoteDataSource.logVital(any))
            .thenThrow(const NetworkException(message: 'No internet connection'));

        // Act
        final result = await repository.logVital(testVital);

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<NetworkFailure>());
            expect(failure.message, contains('No internet connection'));
          },
          (_) => fail('Should return failure'),
        );
      });

      test('should return ServerFailure when ServerException is thrown', () async {
        // Arrange
        when(mockRemoteDataSource.logVital(any))
            .thenThrow(const ServerException(message: 'Internal server error', code: 500));

        // Act
        final result = await repository.logVital(testVital);

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<ServerFailure>());
            expect(failure.message, 'Internal server error');
            expect(failure.code, 500);
          },
          (_) => fail('Should return failure'),
        );
      });

      test('should return ValidationFailure when ValidationException is thrown', () async {
        // Arrange
        when(mockRemoteDataSource.logVital(any))
            .thenThrow(const ValidationException(message: 'Invalid vital data', code: 400));

        // Act
        final result = await repository.logVital(testVital);

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<ValidationFailure>());
            expect(failure.message, 'Invalid vital data');
            expect(failure.code, 400);
          },
          (_) => fail('Should return failure'),
        );
      });

      test('should return ServerFailure for unexpected exceptions', () async {
        // Arrange
        when(mockRemoteDataSource.logVital(any))
            .thenThrow(Exception('Unexpected error'));

        // Act
        final result = await repository.logVital(testVital);

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<ServerFailure>());
            expect(failure.message, contains('Unexpected error'));
          },
          (_) => fail('Should return failure'),
        );
      });
    });

    group('logVitals', () {
      const deviceId = 'android_device_12345';
      const thermalValue = 2;
      const batteryLevel = 85;
      const memoryUsage = 1500;

      test('should return Right when remote data source succeeds', () async {
        // Arrange
        when(mockRemoteDataSource.logVitalData(
          deviceId: anyNamed('deviceId'),
          thermalValue: anyNamed('thermalValue'),
          batteryLevel: anyNamed('batteryLevel'),
          memoryUsage: anyNamed('memoryUsage'),
        )).thenAnswer((_) async => Future.value());

        // Act
        final result = await repository.logVitals(
          deviceId: deviceId,
          thermalValue: thermalValue,
          batteryLevel: batteryLevel,
          memoryUsage: memoryUsage,
        );

        // Assert
        expect(result.isRight, true);
        verify(mockRemoteDataSource.logVitalData(
          deviceId: deviceId,
          thermalValue: thermalValue,
          batteryLevel: batteryLevel,
          memoryUsage: memoryUsage,
        )).called(1);
      });

      test('should return NetworkFailure when network error occurs', () async {
        // Arrange
        when(mockRemoteDataSource.logVitalData(
          deviceId: anyNamed('deviceId'),
          thermalValue: anyNamed('thermalValue'),
          batteryLevel: anyNamed('batteryLevel'),
          memoryUsage: anyNamed('memoryUsage'),
        )).thenThrow(const NetworkException(message: 'Connection timeout'));

        // Act
        final result = await repository.logVitals(
          deviceId: deviceId,
          thermalValue: thermalValue,
          batteryLevel: batteryLevel,
          memoryUsage: memoryUsage,
        );

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<NetworkFailure>());
            expect(failure.message, contains('Connection timeout'));
          },
          (_) => fail('Should return failure'),
        );
      });

      test('should return ServerFailure when server returns error', () async {
        // Arrange
        when(mockRemoteDataSource.logVitalData(
          deviceId: anyNamed('deviceId'),
          thermalValue: anyNamed('thermalValue'),
          batteryLevel: anyNamed('batteryLevel'),
          memoryUsage: anyNamed('memoryUsage'),
        )).thenThrow(const ServerException(message: 'Database error', code: 503));

        // Act
        final result = await repository.logVitals(
          deviceId: deviceId,
          thermalValue: thermalValue,
          batteryLevel: batteryLevel,
          memoryUsage: memoryUsage,
        );

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<ServerFailure>());
            expect(failure.code, 503);
          },
          (_) => fail('Should return failure'),
        );
      });

      test('should return ValidationFailure for invalid parameters', () async {
        // Arrange
        when(mockRemoteDataSource.logVitalData(
          deviceId: anyNamed('deviceId'),
          thermalValue: anyNamed('thermalValue'),
          batteryLevel: anyNamed('batteryLevel'),
          memoryUsage: anyNamed('memoryUsage'),
        )).thenThrow(const ValidationException(message: 'Battery level out of range', code: 400));

        // Act
        final result = await repository.logVitals(
          deviceId: deviceId,
          thermalValue: thermalValue,
          batteryLevel: batteryLevel,
          memoryUsage: memoryUsage,
        );

        // Assert
        expect(result.isLeft, true);
        result.fold(
          (failure) {
            expect(failure, isA<ValidationFailure>());
            expect(failure.message, contains('Battery level out of range'));
          },
          (_) => fail('Should return failure'),
        );
      });
    });
  });
}
