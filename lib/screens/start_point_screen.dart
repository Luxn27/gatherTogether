import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/place_search_result.dart';
import '../models/start_point.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../strings.dart';

/// Lets a participant select a starting point on a world map.
class StartPointScreen extends StatefulWidget {
  /// Creates the screen with the Supabase startup status.
  const StartPointScreen({
    required this.supabaseConfigured,
    this.initializationError,
    super.key,
  });

  /// Whether Supabase configuration values were provided.
  final bool supabaseConfigured;

  /// English startup error when Supabase could not initialize.
  final String? initializationError;

  @override
  State<StartPointScreen> createState() => _StartPointScreenState();
}

class _StartPointScreenState extends State<StartPointScreen> {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _geocodingService = GeocodingService();
  final _locationService = LocationService();

  final List<PlaceSearchResult> _searchResults = [];
  LatLng? _selectedPoint;
  String? _selectedLabel;
  bool _isSearching = false;
  bool _isLocating = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchPlaces() async {
    final query = _searchController.text.trim();
    if (_isSearching) return;
    if (query.isEmpty) {
      _showMessage(AppStrings.enterSearchTerm);
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResults.clear();
    });
    try {
      final results = await _geocodingService.searchPlaces(query);
      if (!mounted) return;
      setState(() => _searchResults.addAll(results));
      if (results.isEmpty) _showMessage(AppStrings.noSearchResults);
    } on DioException catch (error) {
      if (mounted) _showMessage(_searchErrorMessage(error));
    } on FormatException {
      if (mounted) _showMessage(AppStrings.invalidSearchResponse);
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  String _searchErrorMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return AppStrings.searchTimedOut;
    }
    if (error.response?.statusCode == 429) {
      return AppStrings.searchRateLimited;
    }
    return AppStrings.searchFailed;
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      _selectPoint(
        LatLng(position.latitude, position.longitude),
        AppStrings.currentLocation,
      );
    } on LocationServiceException catch (error) {
      if (mounted) _showMessage(error.message);
    } on Exception {
      if (mounted) _showMessage(AppStrings.locationFailed);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _selectPoint(LatLng point, String label) {
    setState(() {
      _selectedPoint = point;
      _selectedLabel = label;
      _searchResults.clear();
    });
    _mapController.move(point, 14);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appTitle)),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: _buildMap()),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: _buildSearchPanel(context),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _buildSelectionPanel(),
            ),
            Positioned(
              left: 16,
              bottom: 84,
              child: _buildMapAttribution(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchPanel(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          _buildSearchField(),
          _buildSearchPrivacyNotice(context),
          if (_searchResults.isNotEmpty) _buildSearchResults(),
        ],
      ),
    );
  }

  Widget _buildMapAttribution(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Text(
          AppStrings.openStreetMapAttribution,
          style: TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final statusMessage =
        widget.initializationError ??
        (widget.supabaseConfigured
            ? AppStrings.supabaseConfiguredStatus
            : AppStrings.supabaseNotConfigured);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.startPointTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          const Text(AppStrings.startPointInstructions),
          const SizedBox(height: 6),
          Text(statusMessage, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _searchPlaces(),
        decoration: InputDecoration(
          hintText: AppStrings.addressSearchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: AppStrings.searchTooltip,
            onPressed: _isSearching ? null : _searchPlaces,
            icon: _isSearching
                ? const CircularProgressIndicator()
                : const Icon(Icons.arrow_forward),
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildSearchPrivacyNotice(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          AppStrings.searchPrivacyNotice,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 180),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final result = _searchResults[index];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.place_outlined),
            title: Text(result.displayName, maxLines: 2),
            onTap: () => _selectPoint(
              LatLng(result.latitude, result.longitude),
              result.displayName,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: const LatLng(0, 0),
        initialZoom: 2,
        onTap: (_, point) =>
            _selectPoint(point, AppStrings.mapSelectedLocation),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'gathertogether',
        ),
        if (_selectedPoint != null)
          MarkerLayer(
            markers: [
              Marker(
                point: _selectedPoint!,
                width: 44,
                height: 52,
                child: const Icon(
                  Icons.location_pin,
                  color: Color(0xFF5746C8),
                  size: 44,
                ),
              ),
            ],
          ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(AppStrings.openStreetMapAttribution),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectionPanel() {
    final point = _selectedPoint;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: _buildSelectedPoint()),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _isLocating ? null : _useCurrentLocation,
                  icon: _isLocating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  label: Text(AppStrings.useCurrentLocation),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: point == null
                    ? null
                    : () => Navigator.of(context).pop(
                        StartPoint(
                          label: _selectedLabel ?? AppStrings.startingPointLabel,
                          latitude: point.latitude,
                          longitude: point.longitude,
                        ),
                      ),
                child: const Text(AppStrings.confirmStartPoint),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedPoint() {
    final point = _selectedPoint;
    if (point == null) {
      return const Text(AppStrings.noStartingPointSelected);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_selectedLabel ?? AppStrings.startingPointLabel),
        Text(
          '${point.latitude.toStringAsFixed(5)}, '
          '${point.longitude.toStringAsFixed(5)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
