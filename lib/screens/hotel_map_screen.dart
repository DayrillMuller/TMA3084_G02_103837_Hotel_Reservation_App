import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/hotel.dart';
import '../services/hotel_repository.dart';
import '../services/location_service.dart';

class HotelMapScreen extends StatefulWidget {
  const HotelMapScreen({
    super.key,
    required this.repository,
    required this.locationService,
    this.mapTilerKeyOverride,
    this.tileProvider,
  });

  /// FCSIT, UNIMAS, Kota Samarahan coordinates (Lesson 10 Slides 21 & 41).
  static const LatLng fcsitCenter = LatLng(1.46829, 110.42905);

  final HotelRepository repository;
  final LocationService locationService;
  final String? mapTilerKeyOverride;
  final TileProvider? tileProvider;

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  late final MapController _mapController;
  LatLng? _userLocation;
  Hotel? _selectedHotel;
  NearestHotelResult? _nearestHotel;
  String? _locationMessage;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  String get _tileUrlTemplate {
    final key = widget.mapTilerKeyOverride ??
        (dotenv.isInitialized ? (dotenv.env['MAPTILER_KEY'] ?? '') : '');
    if (key.isNotEmpty && key != 'YOUR_MAPTILER_KEY') {
      return 'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg?key=$key';
    }
    return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  }

  void _centerOnFcsit() {
    _mapController.move(HotelMapScreen.fcsitCenter, 15.0);
    _mapController.rotate(0);
  }

  void _zoomIn() {
    final next = (_mapController.camera.zoom + 1.0).clamp(10.0, 20.0);
    _mapController.move(_mapController.camera.center, next);
  }

  void _zoomOut() {
    final next = (_mapController.camera.zoom - 1.0).clamp(10.0, 20.0);
    _mapController.move(_mapController.camera.center, next);
  }

  void _rotateClockwise() {
    _mapController.rotate(_mapController.camera.rotation + 45.0);
  }

  void _selectHotel(Hotel hotel) {
    setState(() => _selectedHotel = hotel);
    _mapController.move(LatLng(hotel.latitude, hotel.longitude), 16.0);
  }

  Future<void> _locateMe(List<Hotel> hotels) async {
    setState(() {
      _locating = true;
      _locationMessage = null;
    });
    try {
      final result = await widget.locationService.getCurrentLocation();
      if (!mounted) return;
      if (!result.isGranted) {
        final message = switch (result.status) {
          LocationStatus.denied =>
            'Location permission is denied. Enable location access to find the nearest hotel; the hotel list still works.',
          LocationStatus.deniedForever =>
            'Location permission is permanently denied. Enable it in device settings; the hotel list still works.',
          LocationStatus.serviceDisabled =>
            'Location services are turned off. Enable GPS to find the nearest hotel; the hotel list still works.',
          LocationStatus.granted => null,
        };
        setState(() {
          _locationMessage = message;
          _nearestHotel = null;
        });
        return;
      }
      final userLat = result.latitude!;
      final userLng = result.longitude!;
      final nearest = findNearestHotel(userLat, userLng, hotels);
      setState(() {
        _userLocation = LatLng(userLat, userLng);
        _nearestHotel = nearest;
        _locationMessage = null;
        if (nearest != null) {
          _selectedHotel = nearest.hotel;
        }
      });
      _mapController.move(LatLng(userLat, userLng), 16.0);
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.map_rounded,
              color: HotelReservationApp.goldAccent,
            ),
            SizedBox(width: 10),
            Text('Hotel Map • FCSIT'),
          ],
        ),
      ),
      body: StreamBuilder<List<Hotel>>(
        stream: widget.repository.watchHotels(),
        initialData: defaultHotels,
        builder: (context, snapshot) {
          final hotels =
              (snapshot.data == null || snapshot.data!.isEmpty)
                  ? defaultHotels
                  : snapshot.data!;
          final markers = <Marker>[
            const Marker(
              point: HotelMapScreen.fcsitCenter,
              width: 44,
              height: 44,
              child: Tooltip(
                message: 'FCSIT, UNIMAS (Kota Samarahan)',
                child: Icon(
                  Icons.school_rounded,
                  color: HotelReservationApp.navyPrimary,
                  size: 32,
                ),
              ),
            ),
            for (final hotel in hotels)
              Marker(
                point: LatLng(hotel.latitude, hotel.longitude),
                width: 44,
                height: 44,
                child: GestureDetector(
                  onTap: () => _selectHotel(hotel),
                  child: Tooltip(
                    message: '${hotel.name} (RM ${hotel.pricePerNight}/night)',
                    child: Icon(
                      Icons.location_pin,
                      color: _selectedHotel?.id == hotel.id
                          ? HotelReservationApp.goldAccent
                          : Colors.red.shade700,
                      size: _selectedHotel?.id == hotel.id ? 40 : 34,
                    ),
                  ),
                ),
              ),
            if (_userLocation != null)
              Marker(
                point: _userLocation!,
                width: 40,
                height: 40,
                child: const Tooltip(
                  message: 'Your current GPS location',
                  child: Icon(
                    Icons.my_location_rounded,
                    color: Colors.blueAccent,
                    size: 30,
                  ),
                ),
              ),
          ];

          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: const MapOptions(
                        initialCenter: HotelMapScreen.fcsitCenter,
                        initialZoom: 15.0,
                        minZoom: 10.0,
                        maxZoom: 20.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: _tileUrlTemplate,
                          userAgentPackageName:
                              'com.example.hotel_reservation_app',
                          tileProvider: widget.tileProvider,
                        ),
                        MarkerLayer(
                          rotate: true,
                          markers: markers,
                        ),
                      ],
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Tooltip(
                            message: 'Center map on FCSIT, UNIMAS',
                            child: ElevatedButton.icon(
                              key: const ValueKey('btn_center_fcsit'),
                              onPressed: _centerOnFcsit,
                              icon: const Icon(Icons.school_outlined, size: 18),
                              label: const Text('FCSIT'),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Tooltip(
                            message: 'Zoom in on the map',
                            child: ElevatedButton.icon(
                              key: const ValueKey('btn_zoom_in'),
                              onPressed: _zoomIn,
                              icon: const Icon(Icons.zoom_in_rounded, size: 18),
                              label: const Text('Zoom in'),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Tooltip(
                            message: 'Zoom out on the map',
                            child: ElevatedButton.icon(
                              key: const ValueKey('btn_zoom_out'),
                              onPressed: _zoomOut,
                              icon:
                                  const Icon(Icons.zoom_out_rounded, size: 18),
                              label: const Text('Zoom out'),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Tooltip(
                            message: 'Rotate map 45 degrees clockwise',
                            child: ElevatedButton.icon(
                              key: const ValueKey('btn_rotate'),
                              onPressed: _rotateClockwise,
                              icon: const Icon(Icons.rotate_right_rounded,
                                  size: 18),
                              label: const Text('Rotate 45°'),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Tooltip(
                            message: 'Find my GPS location and nearest hotel',
                            child: FilledButton.icon(
                              key: const ValueKey('btn_locate_me'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              onPressed:
                                  _locating ? null : () => _locateMe(hotels),
                              icon: const Icon(Icons.my_location_rounded,
                                  size: 18),
                              label: Text(
                                _locating ? 'Locating...' : 'Locate me',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_locationMessage != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Container(
                          key: const ValueKey('location_denied_banner'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4E5),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.red.shade700,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_off_rounded,
                                color: Colors.red.shade700,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _locationMessage!,
                                  style: TextStyle(
                                    color: Colors.red.shade900,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Dismiss message',
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () =>
                                    setState(() => _locationMessage = null),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_nearestHotel != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Container(
                          key: const ValueKey('nearest_hotel_banner'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: HotelReservationApp.navyPrimary,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: HotelReservationApp.goldAccent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.near_me_rounded,
                                color: HotelReservationApp.goldAccent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Nearest hotel: ${_nearestHotel!.hotel.name} '
                                  '(${_nearestHotel!.distanceKm.toStringAsFixed(2)} km away)',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedHotel == null
                          ? 'Tap a hotel below or pin on map (centred on FCSIT)'
                          : 'Selected: ${_selectedHotel!.name} — RM ${_selectedHotel!.pricePerNight}/night',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: HotelReservationApp.navyPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 82,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: hotels.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final hotel = hotels[index];
                          final selected = _selectedHotel?.id == hotel.id;
                          return InkWell(
                            onTap: () => _selectHotel(hotel),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 200,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? HotelReservationApp.goldAccent
                                        .withValues(alpha: 0.16)
                                    : HotelReservationApp.warmSurface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? HotelReservationApp.goldAccent
                                      : HotelReservationApp.navyPrimary
                                          .withValues(alpha: 0.14),
                                  width: selected ? 1.6 : 1.0,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    hotel.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: HotelReservationApp.navyPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'RM ${hotel.pricePerNight}/night',
                                    style: const TextStyle(
                                      color: HotelReservationApp.goldAccent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  Text(
                                    '${hotel.latitude.toStringAsFixed(4)}, ${hotel.longitude.toStringAsFixed(4)}',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
