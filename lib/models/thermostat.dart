// lib/models/thermostat.dart
/// Clase Thermostat para control de temperatura
/// Esta es una clase de lógica pura sin dependencias externas
/// Ideal para pruebas unitarias

enum TemperatureUnit { celsius, fahrenheit }

class Thermostat {
  // Estado privado
  double _targetTemperature = 20.0;
  double _currentTemperature = 20.0;
  bool _isActive = false;
  TemperatureUnit _unit = TemperatureUnit.celsius;

  // Límites de temperatura
  static const double MIN_TEMP_CELSIUS = 10.0;
  static const double MAX_TEMP_CELSIUS = 35.0;
  static const double MIN_TEMP_FAHRENHEIT = 50.0;
  static const double MAX_TEMP_FAHRENHEIT = 95.0;

  // Constructor
  Thermostat({
    double? targetTemperature,
    double? currentTemperature,
    bool isActive = false,
    TemperatureUnit unit = TemperatureUnit.celsius,
  }) {
    _unit = unit;
    _isActive = isActive;
    _currentTemperature = currentTemperature ?? 20.0;
    _targetTemperature = targetTemperature ?? 20.0;
  }

  // ============ GETTERS ============
  double get targetTemperature => _targetTemperature;
  double get currentTemperature => _currentTemperature;
  bool get isActive => _isActive;
  TemperatureUnit get unit => _unit;

  /// Calcula la diferencia entre la temperatura objetivo y la actual
  double get temperatureDifference => _targetTemperature - _currentTemperature;

  /// Indica si se debe calentar (true) o enfriar (false)
  bool get shouldHeat => temperatureDifference > 0;

  /// Indica si está dentro de los límites permitidos
  bool get isWithinLimits {
    if (_unit == TemperatureUnit.celsius) {
      return _targetTemperature >= MIN_TEMP_CELSIUS &&
          _targetTemperature <= MAX_TEMP_CELSIUS;
    } else {
      return _targetTemperature >= MIN_TEMP_FAHRENHEIT &&
          _targetTemperature <= MAX_TEMP_FAHRENHEIT;
    }
  }

  // ============ MÉTODOS DE CONTROL ============

  /// Establece la temperatura objetivo
  /// Retorna true si la temperatura fue establecida, false si está fuera de rango
  bool setTargetTemperature(double temperature) {
    // Verificar límites según la unidad
    if (_unit == TemperatureUnit.celsius) {
      if (temperature < MIN_TEMP_CELSIUS || temperature > MAX_TEMP_CELSIUS) {
        return false;
      }
    } else {
      if (temperature < MIN_TEMP_FAHRENHEIT || temperature > MAX_TEMP_FAHRENHEIT) {
        return false;
      }
    }

    _targetTemperature = temperature;
    return true;
  }

  /// Actualiza la temperatura actual (simulando lectura de sensor)
  void setCurrentTemperature(double temperature) {
    _currentTemperature = temperature;
  }

  /// Activa o desactiva el termostato
  void setActive(bool active) {
    _isActive = active;
  }

  /// Cambia la unidad de temperatura y convierte los valores
  void switchTemperatureUnit() {
    if (_unit == TemperatureUnit.celsius) {
      _unit = TemperatureUnit.fahrenheit;
      _targetTemperature = celsiusToFahrenheit(_targetTemperature);
      _currentTemperature = celsiusToFahrenheit(_currentTemperature);
    } else {
      _unit = TemperatureUnit.celsius;
      _targetTemperature = fahrenheitToCelsius(_targetTemperature);
      _currentTemperature = fahrenheitToCelsius(_currentTemperature);
    }
  }

  // ============ CONVERSIÓN DE UNIDADES ============

  /// Convierte Celsius a Fahrenheit
  /// Fórmula: F = (C × 9/5) + 32
  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }

  /// Convierte Fahrenheit a Celsius
  /// Fórmula: C = (F - 32) × 5/9
  static double fahrenheitToCelsius(double fahrenheit) {
    return (fahrenheit - 32) * 5 / 9;
  }

  // ============ LÓGICA DE CONTROL ============

  /// Ajusta la temperatura automáticamente según la diferencia
  /// Retorna cuánto se ajustó (en grados)
  double autoAdjustTemperature() {
    if (!_isActive) {
      return 0.0;
    }

    const double adjustmentStep = 0.5; // Incremento por ajuste
    double adjustment = 0.0;

    // Si hay diferencia de temperatura
    if (temperatureDifference > 0) {
      // Calentar
      adjustment = adjustmentStep;
      _currentTemperature += adjustment;

      // No exceder la temperatura objetivo
      if (_currentTemperature > _targetTemperature) {
        _currentTemperature = _targetTemperature;
        adjustment = _targetTemperature - (_currentTemperature - adjustmentStep);
      }
    } else if (temperatureDifference < 0) {
      // Enfriar
      adjustment = -adjustmentStep;
      _currentTemperature += adjustment;

      // No descender por debajo de la temperatura objetivo
      if (_currentTemperature < _targetTemperature) {
        _currentTemperature = _targetTemperature;
        adjustment = _targetTemperature - (_currentTemperature + adjustmentStep);
      }
    }

    return adjustment;
  }

  /// Incrementa la temperatura objetivo en 1 grado
  bool increaseTemperature() {
    return setTargetTemperature(_targetTemperature + 1.0);
  }

  /// Decrementa la temperatura objetivo en 1 grado
  bool decreaseTemperature() {
    return setTargetTemperature(_targetTemperature - 1.0);
  }

  /// Reinicia el termostato a valores por defecto
  void reset() {
    _targetTemperature = 20.0;
    _currentTemperature = 20.0;
    _isActive = false;
    _unit = TemperatureUnit.celsius;
  }

  /// Simula una lectura de temperatura con variación aleatoria
  /// (útil para simular ruido de sensor)
  void simulateTemperatureVariation(double variationRange) {
    final random = (DateTime.now().millisecond % 100) / 100 - 0.5;
    _currentTemperature += random * variationRange;
  }

  // ============ MÉTODOS UTILITARIOS ============

  /// Retorna un resumen del estado actual
  @override
  String toString() {
    final unitStr = _unit == TemperatureUnit.celsius ? '°C' : '°F';
    return 'Thermostat{target: ${_targetTemperature.toStringAsFixed(1)}$unitStr, '
        'current: ${_currentTemperature.toStringAsFixed(1)}$unitStr, '
        'active: $_isActive, diff: ${temperatureDifference.toStringAsFixed(1)}$unitStr}';
  }

  /// Retorna si el estado es válido
  bool isValidState() {
    return isWithinLimits && _currentTemperature >= 0;
  }
}
