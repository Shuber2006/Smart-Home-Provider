import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

import 'package:smarthome_provider/screens/home_screen.dart';
import 'package:smarthome_provider/providers/device_provider.dart';
import 'package:smarthome_provider/services/bluetooth_service.dart';

// Fake BluetoothService que implementa la interfaz mínima usada por DeviceProvider
class FakeBluetoothService implements BluetoothService {
  final StreamController<String> _ctrl = StreamController<String>.broadcast();

  @override
  Stream<String> get dataStream => _ctrl.stream;

  bool _connected = false;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(String address) async {
    _connected = true;
    // Simular pequeña latencia
    await Future.delayed(const Duration(milliseconds: 50));
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    await Future.delayed(const Duration(milliseconds: 20));
  }

  @override
  Future<void> sendCommand(Map<String, dynamic> command) async {
    // Simular respuesta del dispositivo
    await Future.delayed(const Duration(milliseconds: 10));
    final response = '{"type":"response","message":"ok"}';
    _ctrl.add(response);
  }

  @override
  void dispose() {
    _ctrl.close();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E2E: navegar a Bluetooth Devices desde Home', (WidgetTester tester) async {
    // Usar DeviceProvider con servicio fake
    final fakeService = FakeBluetoothService();
    final provider = DeviceProvider(fakeService);

    // Montar la app en el test
    await tester.pumpWidget(
      ChangeNotifierProvider<DeviceProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Encontrar el IconButton de bluetooth en el AppBar y pulsarlo
    final bluetoothIconFinder = find.byIcon(Icons.bluetooth);
    expect(bluetoothIconFinder, findsOneWidget);

    await tester.tap(bluetoothIconFinder);
    await tester.pumpAndSettle();

    // Ahora debe haberse navegado a la pantalla de 'Bluetooth Devices'
    expect(find.text('Bluetooth Devices'), findsOneWidget);
  });
}
