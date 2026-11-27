import 'package:flutter_test/flutter_test.dart';
import 'package:gathertogether/models/place_search_result.dart';

void main() {
  test('parses Nominatim coordinates and serializes the result', () {
    final result = PlaceSearchResult.fromJson({
      'display_name': 'Vienna, Austria',
      'lat': '48.2082',
      'lon': '16.3738',
    });

    expect(result.displayName, 'Vienna, Austria');
    expect(result.latitude, 48.2082);
    expect(result.longitude, 16.3738);
    expect(result.toJson()['lat'], 48.2082);
  });

  test('rejects invalid coordinates', () {
    expect(
      () => PlaceSearchResult.fromJson({
        'display_name': 'Invalid place',
        'lat': '91',
        'lon': '16.3738',
      }),
      throwsFormatException,
    );
  });

  test('rejects non-finite coordinates', () {
    expect(
      () => PlaceSearchResult.fromJson({
        'display_name': 'Invalid place',
        'lat': 'NaN',
        'lon': '16.3738',
      }),
      throwsFormatException,
    );
  });
}
