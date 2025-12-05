// test/integration/device_provider_integration_test.dart
/// Pruebas de Integración para DeviceProvider
/// Nivel de Prueba: E2E / INTEGRATION TESTS
/// Framework: Flutter Test + Mocktail
/// Patrón: Mock de dependencias (BluetoothService)

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smarthome_provider/models/device.dart';
import 'package:smarthome_provider/providers/device_provider.dart';
import 'package:smarthome_provider/services/bluetooth_service.dart';

// ============ MOCK DE BLUETOOTH SERVICE USANDO MOCKTAIL ============
class MockBluetoothService extends Mock implements BluetoothService {
  @override
  Stream<String> get dataStream => Stream.empty();

  @override
  bool get isConnected => true;
}

void main() {
  group('DeviceProvider - Pruebas de Integración', () {
    late MockBluetoothService mockBluetoothService;
    late DeviceProvider deviceProvider;

    // Setup: Inicializar mocks antes de cada test
    setUp(() {
      mockBluetoothService = MockBluetoothService();
      deviceProvider = DeviceProvider(mockBluetoothService);
      
      // Registrar tipos para Mocktail
      registerFallbackValue(<String, dynamic>{});
    });

    // ============ GRUPO 1: INICIALIZACIÓN ============
    group('Inicialización del DeviceProvider', () {
      test(
          'Arrange: Se crea un DeviceProvider con un mock de BluetoothService\n'
          'Act: Se inicializa el provider\n'
          'Assert: Debe tener dispositivos iniciales y estado correcto',
          () {
        // Arrange - Ya hecho en setUp

        // Act - Ya hecho en setUp

        // Assert
        expect(deviceProvider.devices, isNotEmpty);
        expect(deviceProvider.isConnected, false);
        expect(deviceProvider.statusMessage, isNotEmpty);
        expect(deviceProvider.isLoading, false);
      });

      test('Debe inicializar al menos 5 dispositivos', () {
        // Arrange & Act - Ya hecho en setUp

        // Assert
        expect(deviceProvider.devices.length, greaterThanOrEqualTo(5));
      });

      test('Debe tener al menos 3 LEDs y 2 Servos', () {
        // Arrange & Act
        final allDevices = deviceProvider.devices;
        final ledCount = allDevices
            .where((d) => d.type == DeviceType.led)
            .length;
        final servoCount = allDevices
            .where((d) => d.type == DeviceType.servo)
            .length;

        // Assert
        expect(ledCount, greaterThanOrEqualTo(3));
        expect(servoCount, greaterThanOrEqualTo(2));
      });
    });

    // ============ GRUPO 2: CONTROL DE DISPOSITIVOS (MOCK EXITOSO) ============
    group('Control de Dispositivos - Caso de Éxito', () {
      test(
          'Arrange: Mock de sendCommand sin excepciones\n'
          'Act: Llamar a toggleDevice\n'
          'Assert: El dispositivo debe cambiar de estado sin errores',
          () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;
        final initialState =
            deviceProvider.devices.firstWhere((d) => d.id == ledId).isOn;

        // Act
        await deviceProvider.toggleDevice(ledId);

        // Assert
        verify(() => mockBluetoothService.sendCommand(any())).called(1);
        final newDevice = deviceProvider.devices.firstWhere((d) => d.id == ledId);
        expect(newDevice.isOn, !initialState);
      });

      test('Debe enviar el comando JSON correcto al Bluetooth', () async {
        // Arrange
        final capturedCommands = <Map<String, dynamic>>[];
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((invocation) async {
          capturedCommands.add(invocation.positionalArguments[0] as Map<String, dynamic>);
        });

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act
        await deviceProvider.toggleDevice(ledId);

        // Assert
        expect(capturedCommands, isNotEmpty);
        expect(capturedCommands.first.containsKey('device'), true);
        expect(capturedCommands.first['device'], ledId);
      });

      test('Debe permitir múltiples toggles consecutivos', () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;
        final initialState =
            deviceProvider.devices.firstWhere((d) => d.id == ledId).isOn;

        // Act
        await deviceProvider.toggleDevice(ledId);
        await deviceProvider.toggleDevice(ledId);
        await deviceProvider.toggleDevice(ledId);

        // Assert
        final finalDevice = deviceProvider.devices.firstWhere((d) => d.id == ledId);
        expect(finalDevice.isOn, !initialState);
        verify(() => mockBluetoothService.sendCommand(any())).called(3);
      });

      test('Debe cambiar el ángulo del servo correctamente', () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final servoId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.servo)
            .id;
        const newAngle = 180;

        // Act
        await deviceProvider.setServoAngle(servoId, newAngle);

        // Assert
        verify(() => mockBluetoothService.sendCommand(any())).called(1);
        final updatedServo = deviceProvider.devices.firstWhere((d) => d.id == servoId);
        expect(updatedServo.angle, newAngle);
      });
    });

    // ============ GRUPO 3: MANEJO DE ERRORES (MOCK CON EXCEPCIONES) ============
    group('Control de Dispositivos - Caso de Error', () {
      test(
          'Arrange: Mock de sendCommand lanza una excepción\n'
          'Act: Llamar a toggleDevice\n'
          'Assert: La función debe manejar gracefully sin crash',
          () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenThrow(Exception('Bluetooth connection lost'));

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act & Assert - No debe lanzar una excepción no manejada
        try {
          await deviceProvider.toggleDevice(ledId);
        } catch (e) {
          // La excepción se espera que sea re-lanzada por el provider
          // pero el provider debe haber actualizado su estado interno primero
        }

        // Assert - El estado debe haberse actualizado con el error
        expect(deviceProvider.statusMessage, contains('Error'));
      });

      test('Debe manejar múltiples errores consecutivos sin crash', () async {
        // Arrange
        var errorCount = 0;
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async {
          errorCount++;
          throw Exception('Error $errorCount');
        });

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act & Assert
        for (int i = 0; i < 3; i++) {
          try {
            await deviceProvider.toggleDevice(ledId);
          } catch (e) {
            // Manejar errores esperados
          }
        }

        expect(errorCount, 3);
        expect(deviceProvider.statusMessage, contains('Error'));
      });
    });

    // ============ GRUPO 4: ESTADO DE CARGA ============
    group('Estado de Carga (isLoading)', () {
      test(
          'Arrange: Operación asíncrona\n'
          'Act: Llamar a toggleDevice\n'
          'Assert: isLoading debe ser false después de la operación',
          () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act
        await deviceProvider.toggleDevice(ledId);

        // Assert
        expect(deviceProvider.isLoading, false);
      });

      test('isLoading debe retornar a false después de la operación', () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act
        await deviceProvider.toggleDevice(ledId);

        // Assert
        expect(deviceProvider.isLoading, false);
      });
    });

    // ============ GRUPO 5: NOTIFICACIONES (NOTIFYLISTENERS) ============
    group('Notificaciones a Listeners', () {
      test(
          'Arrange: DeviceProvider con listeners\n'
          'Act: Cambiar estado de dispositivo\n'
          'Assert: Los listeners deben ser notificados',
          () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        var listenerNotified = false;
        deviceProvider.addListener(() {
          listenerNotified = true;
        });

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act
        await deviceProvider.toggleDevice(ledId);

        // Assert
        expect(listenerNotified, true);
      });
    });

    // ============ GRUPO 6: PERFILES DE USUARIO ============
    group('Aplicación de Perfiles de Usuario', () {
      test(
          'Arrange: Mock de sendCommand\n'
          'Act: Aplicar un perfil (ej. "Mamá")\n'
          'Assert: Todos los dispositivos deben actualizarse',
          () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        // Act
        await deviceProvider.applyProfile('Mamá');

        // Assert
        verify(() => mockBluetoothService.sendCommand(any())).called(5);
      });

      test('Debe manejar errores al aplicar un perfil inexistente', () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        // Act
        await deviceProvider.applyProfile('Perfil Inexistente');

        // Assert
        expect(deviceProvider.statusMessage, contains('Error'));
      });
    });

    // ============ GRUPO 7: FLUJO COMPLETO ASÍNCRONO ============
    group('Flujo Completo Asíncrono', () {
      test(
          'Scenario: Flujo completo de toggle\n'
          '1. Arrange: Mock de BluetoothService\n'
          '2. Act: Usuario activa un LED, después otro, luego los desactiva\n'
          '3. Assert: El sistema mantiene consistencia',
          () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final led1 = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led && d.id == 'led1');
        final led2 = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led && d.id == 'led2');

        // Act 1: Encender LED1
        await deviceProvider.toggleDevice(led1.id);

        // Assert 1
        var updatedLed1 = deviceProvider.devices.firstWhere((d) => d.id == led1.id);
        expect(updatedLed1.isOn, true);

        // Act 2: Encender LED2
        await deviceProvider.toggleDevice(led2.id);

        // Assert 2
        var updatedLed2 = deviceProvider.devices.firstWhere((d) => d.id == led2.id);
        expect(updatedLed2.isOn, true);

        // Act 3: Apagar ambos
        await deviceProvider.toggleDevice(led1.id);
        await deviceProvider.toggleDevice(led2.id);

        // Assert 3: Ambos deben estar apagados
        updatedLed1 = deviceProvider.devices.firstWhere((d) => d.id == led1.id);
        updatedLed2 = deviceProvider.devices.firstWhere((d) => d.id == led2.id);
        expect(updatedLed1.isOn, false);
        expect(updatedLed2.isOn, false);
      });

      test('Scenario: Control de servo + LEDs simultáneamente', () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final led = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led);
        final servo = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.servo);

        // Act
        await deviceProvider.toggleDevice(led.id);
        await deviceProvider.setServoAngle(servo.id, 45);
        await deviceProvider.toggleDevice(led.id);

        // Assert
        final updatedLed = deviceProvider.devices.firstWhere((d) => d.id == led.id);
        final updatedServo =
            deviceProvider.devices.firstWhere((d) => d.id == servo.id);

        expect(updatedLed.isOn, false);
        expect(updatedServo.angle, 45);
        verify(() => mockBluetoothService.sendCommand(any())).called(3);
      });
    });

    // ============ GRUPO 8: CASOS EXTREMOS ============
    group('Casos Extremos - Edge Cases', () {
      test('Debe manejar múltiples errores consecutivos', () async {
        // Arrange
        var errorCount = 0;
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async {
          errorCount++;
          throw Exception('Error $errorCount');
        });

        final ledId = deviceProvider.devices
            .firstWhere((d) => d.type == DeviceType.led)
            .id;

        // Act & Assert
        for (int i = 0; i < 3; i++) {
          try {
            await deviceProvider.toggleDevice(ledId);
          } catch (e) {
            // Manejar errores esperados
          }
        }

        expect(errorCount, 3);
      });

      test('Debe manejar null en dispositivos correctamente', () {
        // Arrange & Act
        final devices = deviceProvider.devices;

        // Assert
        expect(devices, isNotEmpty);
        expect(devices, isNotNull);

        for (var device in devices) {
          expect(device.id, isNotNull);
          expect(device.name, isNotNull);
          expect(device.type, isNotNull);
        }
      });

      test('Debe mantener consistencia después de múltiples operaciones', () async {
        // Arrange
        when(() => mockBluetoothService.sendCommand(any()))
            .thenAnswer((_) async => {});

        final initialDeviceCount = deviceProvider.devices.length;

        // Act - Realizar múltiples operaciones
        for (var device in deviceProvider.devices.take(3)) {
          if (device.type == DeviceType.led) {
            try {
              await deviceProvider.toggleDevice(device.id);
            } catch (e) {
              // Ignorar errores en este test
            }
          } else if (device.type == DeviceType.servo) {
            try {
              await deviceProvider.setServoAngle(device.id, 90);
            } catch (e) {
              // Ignorar errores en este test
            }
          }
        }

        // Assert - El número de dispositivos no debe cambiar
        expect(deviceProvider.devices.length, initialDeviceCount);
      });
    });
  });
}
