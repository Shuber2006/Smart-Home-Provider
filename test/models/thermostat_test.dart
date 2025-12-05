// test/models/thermostat_test.dart
/// Pruebas Unitarias para la clase Thermostat
/// Nivel de Prueba: UNIT TESTS (Lógica Pura)
/// Framework: Flutter Test
/// Patrón: Arrange-Act-Assert

import 'package:flutter_test/flutter_test.dart';
import 'package:smarthome_provider/models/thermostat.dart';

void main() {
  group('Thermostat - Pruebas Unitarias', () {
    late Thermostat thermostat;

    // Setup: Se ejecuta antes de cada test
    setUp(() {
      thermostat = Thermostat(
        targetTemperature: 20.0,
        currentTemperature: 18.0,
        isActive: false,
        unit: TemperatureUnit.celsius,
      );
    });

    // ============ GRUPO 1: INICIALIZACIÓN ============
    group('Inicialización del Thermostat', () {
      test('Debe inicializarse con los valores por defecto', () {
        // Arrange
        final newThermostat = Thermostat();

        // Act & Assert
        expect(newThermostat.targetTemperature, 20.0);
        expect(newThermostat.currentTemperature, 20.0);
        expect(newThermostat.isActive, false);
        expect(newThermostat.unit, TemperatureUnit.celsius);
      });

      test('Debe inicializarse con valores personalizados', () {
        // Arrange & Act
        final customThermostat = Thermostat(
          targetTemperature: 25.0,
          currentTemperature: 22.0,
          isActive: true,
          unit: TemperatureUnit.fahrenheit,
        );

        // Assert
        expect(customThermostat.targetTemperature, 25.0);
        expect(customThermostat.currentTemperature, 22.0);
        expect(customThermostat.isActive, true);
        expect(customThermostat.unit, TemperatureUnit.fahrenheit);
      });
    });

    // ============ GRUPO 2: ESTABLECER TEMPERATURA OBJETIVO ============
    group('setTargetTemperature - Establecer temperatura objetivo', () {
      test('Debe establecer una temperatura válida dentro de los límites', () {
        // Arrange
        const newTemp = 22.0;

        // Act
        final result = thermostat.setTargetTemperature(newTemp);

        // Assert
        expect(result, true);
        expect(thermostat.targetTemperature, newTemp);
      });

      test('Debe rechazar una temperatura por debajo del mínimo', () {
        // Arrange
        const lowTemp = 5.0; // Menor a MIN_TEMP_CELSIUS (10.0)

        // Act
        final result = thermostat.setTargetTemperature(lowTemp);

        // Assert
        expect(result, false);
        expect(thermostat.targetTemperature, 20.0); // No debe cambiar
      });

      test('Debe rechazar una temperatura por encima del máximo', () {
        // Arrange
        const highTemp = 40.0; // Mayor a MAX_TEMP_CELSIUS (35.0)

        // Act
        final result = thermostat.setTargetTemperature(highTemp);

        // Assert
        expect(result, false);
        expect(thermostat.targetTemperature, 20.0); // No debe cambiar
      });

      test('Debe aceptar la temperatura mínima válida', () {
        // Arrange
        const minTemp = Thermostat.MIN_TEMP_CELSIUS;

        // Act
        final result = thermostat.setTargetTemperature(minTemp);

        // Assert
        expect(result, true);
        expect(thermostat.targetTemperature, minTemp);
      });

      test('Debe aceptar la temperatura máxima válida', () {
        // Arrange
        const maxTemp = Thermostat.MAX_TEMP_CELSIUS;

        // Act
        final result = thermostat.setTargetTemperature(maxTemp);

        // Assert
        expect(result, true);
        expect(thermostat.targetTemperature, maxTemp);
      });
    });

    // ============ GRUPO 3: TEMPERATURA ACTUAL ============
    group('setCurrentTemperature - Actualizar temperatura actual', () {
      test('Debe actualizar la temperatura actual', () {
        // Arrange
        const newCurrent = 19.5;

        // Act
        thermostat.setCurrentTemperature(newCurrent);

        // Assert
        expect(thermostat.currentTemperature, newCurrent);
      });

      test('Debe permitir cualquier valor de temperatura actual', () {
        // Arrange
        const extremeTemp = 100.0;

        // Act
        thermostat.setCurrentTemperature(extremeTemp);

        // Assert
        expect(thermostat.currentTemperature, extremeTemp);
      });
    });

    // ============ GRUPO 4: ESTADO ACTIVO/INACTIVO ============
    group('setActive - Activar/Desactivar termostato', () {
      test('Debe activar el termostato', () {
        // Arrange & Act
        thermostat.setActive(true);

        // Assert
        expect(thermostat.isActive, true);
      });

      test('Debe desactivar el termostato', () {
        // Arrange
        thermostat.setActive(true);

        // Act
        thermostat.setActive(false);

        // Assert
        expect(thermostat.isActive, false);
      });
    });

    // ============ GRUPO 5: CÁLCULO DE DIFERENCIA DE TEMPERATURA ============
    group('temperatureDifference - Diferencia de temperatura', () {
      test('Debe calcular correctamente cuando falta calentar', () {
        // Arrange
        thermostat.setTargetTemperature(25.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.temperatureDifference, 5.0);
      });

      test('Debe calcular correctamente cuando falta enfriar', () {
        // Arrange
        thermostat.setTargetTemperature(15.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.temperatureDifference, -5.0);
      });

      test('Debe ser cero cuando están en equilibrio', () {
        // Arrange
        thermostat.setTargetTemperature(20.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.temperatureDifference, 0.0);
      });
    });

    // ============ GRUPO 6: LÓGICA DE CALENTAMIENTO/ENFRIAMIENTO ============
    group('shouldHeat - Lógica de calentamiento', () {
      test('Debe indicar que hay que calentar cuando target > current', () {
        // Arrange
        thermostat.setTargetTemperature(25.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.shouldHeat, true);
      });

      test('Debe indicar que no hay que calentar cuando target < current', () {
        // Arrange
        thermostat.setTargetTemperature(15.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.shouldHeat, false);
      });

      test('Debe indicar que no hay que calentar cuando target == current', () {
        // Arrange
        thermostat.setTargetTemperature(20.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.shouldHeat, false);
      });
    });

    // ============ GRUPO 7: VERIFICACIÓN DE LÍMITES ============
    group('isWithinLimits - Verificar si está dentro de límites', () {
      test('Debe indicar true cuando la temperatura está dentro de límites', () {
        // Arrange
        thermostat.setTargetTemperature(22.0);

        // Act & Assert
        expect(thermostat.isWithinLimits, true);
      });

      test('Debe rechazar temperaturas fuera de rango en setTargetTemperature', () {
        // Arrange
        const lowTemp = 5.0; // Menor a MIN_TEMP_CELSIUS (10.0)

        // Act
        final result = thermostat.setTargetTemperature(lowTemp);

        // Assert
        expect(result, false); // setTargetTemperature debe rechazarlo
        expect(thermostat.targetTemperature, 20.0); // No debe cambiar
      });

      test('Debe rechazar temperaturas muy altas en setTargetTemperature', () {
        // Arrange
        const highTemp = 40.0; // Mayor a MAX_TEMP_CELSIUS (35.0)

        // Act
        final result = thermostat.setTargetTemperature(highTemp);

        // Assert
        expect(result, false); // setTargetTemperature debe rechazarlo
        expect(thermostat.targetTemperature, 20.0); // No debe cambiar
      });
    });

    // ============ GRUPO 8: INCREMENTO/DECREMENTO ============
    group('increaseTemperature y decreaseTemperature', () {
      test('Debe incrementar la temperatura en 1 grado', () {
        // Arrange
        thermostat.setTargetTemperature(20.0);

        // Act
        final result = thermostat.increaseTemperature();

        // Assert
        expect(result, true);
        expect(thermostat.targetTemperature, 21.0);
      });

      test('Debe decrementar la temperatura en 1 grado', () {
        // Arrange
        thermostat.setTargetTemperature(20.0);

        // Act
        final result = thermostat.decreaseTemperature();

        // Assert
        expect(result, true);
        expect(thermostat.targetTemperature, 19.0);
      });

      test('Debe fallar al incrementar si alcanza el máximo', () {
        // Arrange
        thermostat.setTargetTemperature(Thermostat.MAX_TEMP_CELSIUS);

        // Act
        final result = thermostat.increaseTemperature();

        // Assert
        expect(result, false);
        expect(thermostat.targetTemperature, Thermostat.MAX_TEMP_CELSIUS);
      });

      test('Debe fallar al decrementar si alcanza el mínimo', () {
        // Arrange
        thermostat.setTargetTemperature(Thermostat.MIN_TEMP_CELSIUS);

        // Act
        final result = thermostat.decreaseTemperature();

        // Assert
        expect(result, false);
        expect(thermostat.targetTemperature, Thermostat.MIN_TEMP_CELSIUS);
      });
    });

    // ============ GRUPO 9: CONVERSIÓN DE UNIDADES ============
    group('Conversión de Unidades de Temperatura', () {
      test('Debe convertir correctamente Celsius a Fahrenheit', () {
        // Arrange & Act
        final fahrenheit = Thermostat.celsiusToFahrenheit(0.0);

        // Assert
        expect(fahrenheit, 32.0);
      });

      test('Debe convertir correctamente Fahrenheit a Celsius', () {
        // Arrange & Act
        final celsius = Thermostat.fahrenheitToCelsius(32.0);

        // Assert
        expect(celsius, 0.0);
      });

      test('Debe convertir 20°C correctamente', () {
        // Arrange & Act
        final fahrenheit = Thermostat.celsiusToFahrenheit(20.0);

        // Assert (20°C = 68°F)
        expect(fahrenheit, 68.0);
      });

      test('Debe hacer conversión inversa correctamente', () {
        // Arrange
        const originalCelsius = 25.0;

        // Act
        final fahrenheit = Thermostat.celsiusToFahrenheit(originalCelsius);
        final backToCelsius = Thermostat.fahrenheitToCelsius(fahrenheit);

        // Assert (debe ser aproximadamente igual al original)
        expect(backToCelsius, closeTo(originalCelsius, 0.01));
      });
    });

    // ============ GRUPO 10: CAMBIO DE UNIDAD ============
    group('switchTemperatureUnit - Cambiar unidad de temperatura', () {
      test('Debe cambiar de Celsius a Fahrenheit y actualizar valores', () {
        // Arrange - 0°C = 32°F
        thermostat.setTargetTemperature(10.0);
        thermostat.setCurrentTemperature(10.0);

        // Act
        thermostat.switchTemperatureUnit();

        // Assert
        expect(thermostat.unit, TemperatureUnit.fahrenheit);
        // 10°C = 50°F
        expect(thermostat.targetTemperature, closeTo(50.0, 0.1));
        expect(thermostat.currentTemperature, closeTo(50.0, 0.1));
      });

      test('Debe cambiar de Fahrenheit a Celsius correctamente', () {
        // Arrange - 32°F = 0°C
        final thermo = Thermostat(
          targetTemperature: 50.0,
          currentTemperature: 50.0,
          unit: TemperatureUnit.fahrenheit,
        );

        // Act
        thermo.switchTemperatureUnit();

        // Assert
        expect(thermo.unit, TemperatureUnit.celsius);
        expect(thermo.targetTemperature, closeTo(10.0, 0.1));
        expect(thermo.currentTemperature, closeTo(10.0, 0.1));
      });
    });

    // ============ GRUPO 11: REINICIO DEL TERMOSTATO ============
    group('reset - Reiniciar termostato', () {
      test('Debe reiniciar todos los valores a los valores por defecto', () {
        // Arrange
        thermostat.setTargetTemperature(30.0);
        thermostat.setCurrentTemperature(25.0);
        thermostat.setActive(true);

        // Act
        thermostat.reset();

        // Assert
        expect(thermostat.targetTemperature, 20.0);
        expect(thermostat.currentTemperature, 20.0);
        expect(thermostat.isActive, false);
        expect(thermostat.unit, TemperatureUnit.celsius);
      });
    });

    // ============ GRUPO 12: VALIDEZ DEL ESTADO ============
    group('isValidState - Validar estado del termostato', () {
      test('Debe retornar true para un estado válido', () {
        // Arrange
        thermostat.setTargetTemperature(22.0);
        thermostat.setCurrentTemperature(20.0);

        // Act & Assert
        expect(thermostat.isValidState(), true);
      });

      test('Debe retornar false si la temperatura actual es negativa extrema', () {
        // Arrange
        thermostat.setTargetTemperature(20.0);
        thermostat.setCurrentTemperature(-50.0); // Muy baja

        // Act & Assert
        expect(thermostat.isValidState(), false);
      });

      test('Debe retornar true cuando ambas temperaturas son válidas', () {
        // Arrange
        thermostat.setTargetTemperature(25.0);
        thermostat.setCurrentTemperature(22.0);

        // Act & Assert
        expect(thermostat.isValidState(), true);
      });
    });

    // ============ GRUPO 13: AJUSTE AUTOMÁTICO DE TEMPERATURA ============
    group('autoAdjustTemperature - Ajuste automático', () {
      test('Debe retornar 0 si el termostato está inactivo', () {
        // Arrange
        thermostat.setActive(false);
        thermostat.setTargetTemperature(25.0);
        thermostat.setCurrentTemperature(20.0);

        // Act
        final adjustment = thermostat.autoAdjustTemperature();

        // Assert
        expect(adjustment, 0.0);
        expect(thermostat.currentTemperature, 20.0);
      });

      test('Debe aumentar la temperatura cuando está activo y falta calentar', () {
        // Arrange
        thermostat.setActive(true);
        thermostat.setTargetTemperature(25.0);
        thermostat.setCurrentTemperature(20.0);
        const initialTemp = 20.0;

        // Act
        final adjustment = thermostat.autoAdjustTemperature();

        // Assert
        expect(adjustment, greaterThan(0));
        expect(thermostat.currentTemperature, greaterThan(initialTemp));
      });

      test('Debe disminuir la temperatura cuando está activo y falta enfriar', () {
        // Arrange
        thermostat.setActive(true);
        thermostat.setTargetTemperature(15.0);
        thermostat.setCurrentTemperature(20.0);
        const initialTemp = 20.0;

        // Act
        final adjustment = thermostat.autoAdjustTemperature();

        // Assert
        expect(adjustment, lessThan(0));
        expect(thermostat.currentTemperature, lessThan(initialTemp));
      });

      test('Debe detener el ajuste cuando alcanza la temperatura objetivo', () {
        // Arrange
        thermostat.setActive(true);
        thermostat.setTargetTemperature(20.5);
        thermostat.setCurrentTemperature(20.0);

        // Act - Ejecutar ajuste múltiples veces
        for (int i = 0; i < 10; i++) {
          thermostat.autoAdjustTemperature();
        }

        // Assert - No debe exceder la temperatura objetivo
        expect(thermostat.currentTemperature, lessThanOrEqualTo(20.5));
      });
    });

    // ============ GRUPO 14: STRING REPRESENTATION ============
    group('toString - Representación en string', () {
      test('Debe retornar una representación válida del estado', () {
        // Arrange
        thermostat.setTargetTemperature(22.5);
        thermostat.setCurrentTemperature(20.0);

        // Act
        final stringRep = thermostat.toString();

        // Assert
        expect(stringRep, contains('Thermostat'));
        expect(stringRep, contains('22.5'));
        expect(stringRep, contains('20.0'));
      });
    });

    // ============ GRUPO 15: CASOS EXTREMOS Y EDGE CASES ============
    group('Casos Extremos - Edge Cases', () {
      test('Debe manejar valores negativos de temperatura actual', () {
        // Arrange & Act
        thermostat.setCurrentTemperature(-5.0);

        // Assert
        expect(thermostat.currentTemperature, -5.0);
      });

      test('Debe manejar valores decimales precisos', () {
        // Arrange
        const preciseTemp = 20.123456;

        // Act
        thermostat.setTargetTemperature(20.123456);

        // Assert
        expect(thermostat.targetTemperature, preciseTemp);
      });

      test('Debe mantener precisión en múltiples conversiones', () {
        // Arrange
        const originalTemp = 18.0;
        thermostat.setTargetTemperature(originalTemp);

        // Act - Convertir a F y de vuelta a C
        thermostat.switchTemperatureUnit();
        thermostat.switchTemperatureUnit();

        // Assert
        expect(thermostat.targetTemperature, closeTo(originalTemp, 0.01));
      });
    });
  });
}
