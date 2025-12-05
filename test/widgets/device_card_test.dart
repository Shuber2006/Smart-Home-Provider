// test/widgets/device_card_test.dart
/// Pruebas de Widget para DeviceCard
/// Nivel de Prueba: WIDGET TESTS
/// Framework: Flutter Test
/// Enfoque: Renderizado y interacción de UI

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smarthome_provider/models/device.dart';
import 'package:smarthome_provider/providers/device_provider.dart';
import 'package:smarthome_provider/services/bluetooth_service.dart';
import 'package:smarthome_provider/widgets/device_card.dart';

// ============ MOCK DEL BLUETOOTH SERVICE ============
class MockBluetoothService extends BluetoothService {
  @override
  bool get isConnected => true;

  @override
  Future<void> connect(String address) async {
    // Mock implementation
  }

  @override
  Future<void> sendCommand(Map<String, dynamic> command) async {
    // Mock implementation
  }

  @override
  Future<void> disconnect() async {
    // Mock implementation
  }
}

void main() {
  group('DeviceCard - Pruebas de Widget', () {
    late MockBluetoothService mockBluetoothService;
    late DeviceProvider deviceProvider;

    // Setup: Inicializar el DeviceProvider con mock
    setUp(() {
      mockBluetoothService = MockBluetoothService();
      deviceProvider = DeviceProvider(mockBluetoothService);
    });

    // Helper para construir un widget testeable
    Widget buildTestableWidget(Widget child) {
      return MaterialApp(
        home: ChangeNotifierProvider<DeviceProvider>.value(
          value: deviceProvider,
          child: Scaffold(
            body: child,
          ),
        ),
      );
    }

    // ============ PRUEBA 1: RENDERIZADO DEL LED CARD ============
    testWidgets('Debe renderizar un LED card con el nombre del dispositivo',
        (WidgetTester tester) async {
      // Arrange
      final ledDevice = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: false,
      );

      // Act
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice)));

      // Assert - Verificar que el nombre está visible
      expect(find.text('Living Room LED'), findsOneWidget);
      expect(find.byIcon(Icons.lightbulb), findsOneWidget);
    });

    // ============ PRUEBA 2: ESTADO OFF DEL LED ============
    testWidgets('Debe mostrar el estado OFF cuando el LED está apagado',
        (WidgetTester tester) async {
      // Arrange
      final ledDevice = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: false,
      );

      // Act
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice)));

      // Assert
      expect(find.text('OFF'), findsOneWidget);
    });

    // ============ PRUEBA 3: ESTADO ON DEL LED ============
    testWidgets('Debe mostrar el estado ON cuando el LED está encendido',
        (WidgetTester tester) async {
      // Arrange
      final ledDevice = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: true,
      );

      // Act
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice)));

      // Assert
      expect(find.text('ON'), findsOneWidget);
    });

    // ============ PRUEBA 4: SWITCH WIDGET EN LED ============
    testWidgets('Debe contener un Switch para activar/desactivar el LED',
        (WidgetTester tester) async {
      // Arrange
      final ledDevice = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: false,
      );

      // Act
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice)));

      // Assert
      expect(find.byType(Switch), findsOneWidget);
    });

    // ============ PRUEBA 5: RENDERIZADO DEL SERVO CARD ============
    testWidgets('Debe renderizar un Servo card con el nombre del dispositivo',
        (WidgetTester tester) async {
      // Arrange
      final servoDevice = SmartDevice(
        id: 'servo1',
        name: 'Window Blind',
        type: DeviceType.servo,
        angle: 90,
      );

      // Act
      await tester.pumpWidget(
          buildTestableWidget(DeviceCard(device: servoDevice)));

      // Assert
      expect(find.text('Window Blind'), findsOneWidget);
      expect(find.byIcon(Icons.settings_input_antenna), findsOneWidget);
    });

    // ============ PRUEBA 6: ÁNGULO DEL SERVO ============
    testWidgets('Debe mostrar el ángulo del servo correctamente',
        (WidgetTester tester) async {
      // Arrange
      final servoDevice = SmartDevice(
        id: 'servo1',
        name: 'Window Blind',
        type: DeviceType.servo,
        angle: 90,
      );

      // Act
      await tester.pumpWidget(
          buildTestableWidget(DeviceCard(device: servoDevice)));

      // Assert
      expect(find.textContaining('90°'), findsOneWidget);
    });

    // ============ PRUEBA 7: ESTRUCTURA GENERAL - CARD WRAPPER ============
    testWidgets('Debe estar envuelto en un Card widget',
        (WidgetTester tester) async {
      // Arrange
      final ledDevice = SmartDevice(
        id: 'led1',
        name: 'Test LED',
        type: DeviceType.led,
        isOn: false,
      );

      // Act
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice)));

      // Assert
      expect(find.byType(Card), findsOneWidget);
    });

    // ============ PRUEBA 8: CAMBIO VISUAL ENTRE ENCENDIDO Y APAGADO ============
    testWidgets(
        'Debe cambiar visualmente cuando el LED está encendido vs apagado',
        (WidgetTester tester) async {
      // Arrange - LED apagado
      final ledDeviceOff = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: false,
      );

      // Act - Renderizar LED apagado
      await tester.pumpWidget(
          buildTestableWidget(DeviceCard(device: ledDeviceOff)));

      // Assert - Verificar estado OFF
      expect(find.text('OFF'), findsOneWidget);

      // Arrange - LED encendido
      final ledDeviceOn = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: true,
      );

      // Act - Renderizar LED encendido
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDeviceOn)));

      // Assert - Verificar estado ON
      expect(find.text('ON'), findsOneWidget);
      expect(find.byIcon(Icons.lightbulb), findsOneWidget);
    });

    // ============ PRUEBA 9: MÚLTIPLES DISPOSITIVOS LED ============
    testWidgets('Debe renderizar correctamente múltiples LEDs diferentes',
        (WidgetTester tester) async {
      // Arrange - Primer LED
      final ledDevice1 = SmartDevice(
        id: 'led1',
        name: 'Living Room LED',
        type: DeviceType.led,
        isOn: false,
      );

      // Act - Renderizar primer LED
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice1)));

      // Assert - Verificar primer LED
      expect(find.text('Living Room LED'), findsOneWidget);

      // Arrange - Segundo LED
      final ledDevice2 = SmartDevice(
        id: 'led2',
        name: 'Bedroom LED',
        type: DeviceType.led,
        isOn: true,
      );

      // Act - Renderizar segundo LED
      await tester.pumpWidget(buildTestableWidget(DeviceCard(device: ledDevice2)));

      // Assert - Verificar segundo LED
      expect(find.text('Bedroom LED'), findsOneWidget);
      expect(find.text('ON'), findsOneWidget);
    });

    // ============ PRUEBA 10: MÚLTIPLES DISPOSITIVOS SERVO ============
    testWidgets('Debe renderizar correctamente múltiples servos diferentes',
        (WidgetTester tester) async {
      // Arrange - Primer servo
      final servoDevice1 = SmartDevice(
        id: 'servo1',
        name: 'Window Blind',
        type: DeviceType.servo,
        angle: 0,
      );

      // Act - Renderizar primer servo
      await tester.pumpWidget(
          buildTestableWidget(DeviceCard(device: servoDevice1)));

      // Assert - Verificar primer servo
      expect(find.text('Window Blind'), findsOneWidget);
      expect(find.textContaining('0°'), findsOneWidget);

      // Arrange - Segundo servo
      final servoDevice2 = SmartDevice(
        id: 'servo2',
        name: 'Door Lock',
        type: DeviceType.servo,
        angle: 180,
      );

      // Act - Renderizar segundo servo
      await tester.pumpWidget(
          buildTestableWidget(DeviceCard(device: servoDevice2)));

      // Assert - Verificar segundo servo
      expect(find.text('Door Lock'), findsOneWidget);
      expect(find.textContaining('180°'), findsOneWidget);
    });
  });
}
