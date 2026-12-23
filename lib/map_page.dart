import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:praktikum_map_osm/location.dart';

class MapPage extends StatefulWidget {
  final List<CustomLocation> savedLocation;

  const MapPage({super.key, required this.savedLocation});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController mapController = MapController();
  LatLng center = const LatLng(-7.311034, 112.728857);
  bool _isLoading = false;

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Halaman Map')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 16,
              onTap: onMapTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.praktikum_map_osm',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                  ...widget.savedLocation.map(
                    (loc) => Marker(
                      point: LatLng(loc.lat, loc.lng),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.blue,
                        size: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _isLoading
                    ? 'Mengambil alamat...'
                    : 'Tap di map untuk menambahkan lokasi',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        tooltip: 'Ke lokasi saya',
        onPressed: _moveToCurrentLocation,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  Future<void> _moveToCurrentLocation() async {
    try {
      final LatLng myLoc = await getMyLocation();
      if (!mounted) return;
      setState(() => center = myLoc);
      mapController.move(center, 16);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<LatLng> getMyLocation() async {
    // Cek GPS aktif atau tidak
    final bool isLocationEnabled =
        await Geolocator.isLocationServiceEnabled();
    if (!isLocationEnabled) {
      throw Exception('GPS belum aktif');
    }

    // Minta izin lokasi
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen, aktifkan dari Settings');
    }

    // Ambil koordinat saat ini
    final Position pos = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
    );

    return LatLng(pos.latitude, pos.longitude);
  }

  Future<void> onMapTap(TapPosition tapPosition, LatLng point) async {
    if (_isLoading) return;
    setState(() {
      center = point;
      _isLoading = true;
    });
    mapController.move(point, 18);

    try {
      final List<Placemark> placemarks =
          await Geocoding(locale: const Locale('id', 'ID'))
              .placemarkFromCoordinates(point.latitude, point.longitude);

      if (placemarks.isEmpty) {
        throw Exception('Alamat tidak ditemukan');
      }

      final place = placemarks.first;
      final parts = [
        place.name,
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
        place.postalCode,
        place.country,
      ].whereType<String>().where((e) => e.trim().isNotEmpty).toSet();

      final loc = CustomLocation(
        alamat: parts.isEmpty ? 'Alamat tidak ditemukan' : parts.join(', '),
        lat: point.latitude,
        lng: point.longitude,
      );

      if (!mounted) return;
      Navigator.of(context).pop(loc);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}