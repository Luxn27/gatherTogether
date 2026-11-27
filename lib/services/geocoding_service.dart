import 'package:dio/dio.dart';

import '../models/place_search_result.dart';

/// Searches worldwide addresses and places using Nominatim.
class GeocodingService {
  /// Creates a service with Nominatim's public search endpoint.
  GeocodingService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {
                'User-Agent':
                    'GatherTogether/1.0 (public transit meeting point application)',
              },
            ),
          );

  final Dio _dio;
  final Map<String, List<PlaceSearchResult>> _cache = {};
  DateTime? _lastRequestAt;

  /// Returns up to five address matches for a free-form query.
  Future<List<PlaceSearchResult>> searchPlaces(String query) async {
    final normalizedQuery = query.trim();
    final cacheKey = normalizedQuery.toLowerCase();
    final cachedResults = _cache[cacheKey];
    if (cachedResults != null) return cachedResults;
    await _waitForRateLimit();

    final response = await _dio.get<List<dynamic>>(
      '/search',
      queryParameters: {
        'q': normalizedQuery,
        'format': 'jsonv2',
        'limit': 5,
        'accept-language': 'en',
      },
    );
    final results = response.data;
    if (results == null) {
      throw const FormatException('Nominatim returned an empty response.');
    }

    final places = results.map(_parseResult).toList(growable: false);
    _cache[cacheKey] = places;
    return places;
  }

  Future<void> _waitForRateLimit() async {
    final lastRequest = _lastRequestAt;
    if (lastRequest != null) {
      final elapsed = DateTime.now().difference(lastRequest);
      if (elapsed < const Duration(seconds: 1)) {
        await Future<void>.delayed(const Duration(seconds: 1) - elapsed);
      }
    }
    _lastRequestAt = DateTime.now();
  }

  PlaceSearchResult _parseResult(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Nominatim returned an invalid result.');
    }
    return PlaceSearchResult.fromJson(json);
  }
}
