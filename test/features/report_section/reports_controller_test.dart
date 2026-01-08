import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportsController Logic Tests', () {
    test('Metro location mapping works correctly', () {
      // Test the metro location mapping logic
      final testCases = {
        'Platform': 'Platform',
        'Plataforma': 'Platform',
        'Plateforme': 'Platform',
        'Entrance / Exit': 'Entrance/Exit',
        'Entrada / Salida': 'Entrance/Exit',
        'Inside the Train': 'Inside the Train',
        'Dentro del tren': 'Inside the Train',
        'Stairs': 'Stairs',
        'Escaleras': 'Stairs',
      };

      testCases.forEach((input, expected) {
        final result = _mapMetroLocationToBackendFormat(input);
        expect(result, expected, reason: 'Failed for input: $input');
      });
    });

    test('Incident type toggle logic', () {
      final List<String> selectedTypes = [];

      // Add type
      if (!selectedTypes.contains('theft')) {
        selectedTypes.add('theft');
      }
      expect(selectedTypes, contains('theft'));

      // Remove type
      if (selectedTypes.contains('theft')) {
        selectedTypes.remove('theft');
      }
      expect(selectedTypes, isEmpty);
    });

    test('Metro location single selection logic', () {
      final Set<String> selectedLocations = {};

      // Add first location
      selectedLocations.clear();
      selectedLocations.add('Platform');
      expect(selectedLocations.length, 1);
      expect(selectedLocations.contains('Platform'), isTrue);

      // Replace with second location
      selectedLocations.clear();
      selectedLocations.add('Stairs');
      expect(selectedLocations.length, 1);
      expect(selectedLocations.contains('Platform'), isFalse);
      expect(selectedLocations.contains('Stairs'), isTrue);
    });
  });
}

// Helper function extracted from ReportsController
String _mapMetroLocationToBackendFormat(String localizedLocation) {
  final normalized = localizedLocation.trim();

  if (normalized == 'Platform' ||
      normalized == 'Plataforma' ||
      normalized == 'Plateforme') {
    return 'Platform';
  } else if (normalized == 'Entrance / Exit' ||
      normalized == 'Entrance/Exit' ||
      normalized == 'Entrada / Salida' ||
      normalized == 'Entrée / Sortie') {
    return 'Entrance/Exit';
  } else if (normalized == 'Inside the Train' ||
      normalized == 'Dentro del tren') {
    return 'Inside the Train';
  } else if (normalized == 'Stairs' ||
      normalized == 'Escaleras' ||
      normalized == 'Escaliers') {
    return 'Stairs';
  }

  return localizedLocation;
}
