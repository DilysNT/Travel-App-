import 'package:do_an/model/tour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';

class MapScreen extends StatefulWidget {
  final Tour tour;

  const MapScreen({super.key, required this.tour});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late MapController mapController;
  LatLng? destinationLocation;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    mapController = MapController();
    _getCoordinatesFromLocation();
  }

  Future<void> _getCoordinatesFromLocation() async {
    try {
      // Check if vi_tri is available from the Tour model
      if (widget.tour.viTri != null && widget.tour.viTri!.length >= 2) {
        final lat = double.tryParse(widget.tour.viTri![0]);
        final lng = double.tryParse(widget.tour.viTri![1]);
        if (lat != null && lng != null) {
          setState(() {
            destinationLocation = LatLng(lat, lng);
            isLoading = false;
          });
          print('Using API coordinates: [$lat, $lng] for ${widget.tour.diemDen}');
          return;
        }
      }

      // Fallback to geocoding if vi_tri is invalid or unavailable
      String locationName = widget.tour.diemDen.isNotEmpty ? widget.tour.diemDen : "Unknown";
      print('Geocoding location: $locationName');
      if (locationName == "Unknown") {
        setState(() {
          destinationLocation = const LatLng(21.0285, 105.8542); // Hanoi
          errorMessage = "Địa điểm không xác định, hiển thị bản đồ mặc định (Hà Nội)";
          isLoading = false;
        });
        return;
      }

      List<Location> locations = await locationFromAddress(locationName);
      print('Found locations: $locations');
      if (locations.isNotEmpty) {
        setState(() {
          destinationLocation = LatLng(
            locations.first.latitude,
            locations.first.longitude,
          );
          isLoading = false;
        });
      } else {
        setState(() {
          destinationLocation = const LatLng(21.0285, 105.8542);
          errorMessage = "Không tìm thấy tọa độ cho địa điểm '$locationName'";
          isLoading = false;
        });
      }
    } catch (e) {
      print('Geocoding error: $e');
      setState(() {
        destinationLocation = const LatLng(21.0285, 105.8542);
        errorMessage = "Lỗi khi tìm tọa độ: $e. Hiển thị bản đồ mặc định (Hà Nội)";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bản đồ - ${widget.tour.diemDen.isNotEmpty ? widget.tour.diemDen : "Unknown"}'),
        backgroundColor: Colors.blue,
      ),
      body: isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải bản đồ...'),
          ],
        ),
      )
          : destinationLocation == null
          ? Center(
        child: Text(
          errorMessage ?? 'Không thể tải bản đồ',
          style: const TextStyle(fontSize: 16, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      )
          : Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: destinationLocation!,
              initialZoom: 13.0,
              minZoom: 3.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.app',
                // Optional: Handle tile errors with evictErrorTileStrategy
                evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                // Optional: Use fallbackUrl for alternative tiles
                fallbackUrl: 'https://{s}.tile.openstreetmap.de/{z}/{x}/{y}.png',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: destinationLocation!,
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (errorMessage != null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}