import 'package:cached_network_image/cached_network_image.dart';
import 'package:do_an/model/tour.dart';
import 'package:do_an/model/media.dart';
import 'package:do_an/service/listtour.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geocoding/geocoding.dart';

import 'MapScreen.dart';

class TourScheduleScreen extends StatefulWidget {
  final Tour tour;

  const TourScheduleScreen({super.key, required this.tour});

  @override
  State<TourScheduleScreen> createState() => _TourScheduleScreenState();
}

class _TourScheduleScreenState extends State<TourScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> destinations = [];
  List<Map<String, dynamic>> inclusions = [];
  List<Map<String, dynamic>> exclusions = [];
  List<Map<String, dynamic>> hotels = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      print('Tab changed to index: ${_tabController.index}');
    });
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => isLoading = true);
    try {
      final tourRepository = TourRepository();
      final detailedTour = await tourRepository.fetchTourDetails(widget.tour.tourId);
      print('Detailed tour data: $detailedTour');

      setState(() {
        destinations = (detailedTour['destinations'] ?? []).map<Map<String, dynamic>>((item) => ({
          'day': item['day'] ?? 1,
          'location': item['location'] ?? 'Không xác định',
          'description': item['description'] ?? '',
          'image': item['image'] ?? '',
          'time': item['time'] ?? '', // Map the gio field
          'vi_tri': item['vi_tri'] is String
              ? item['vi_tri'].split(',').map((e) => e.trim()).toList()
              : item['vi_tri'] is List
              ? List<String>.from(item['vi_tri'])
              : [],
        })).toList();
        inclusions = detailedTour['inclusions']?.cast<Map<String, dynamic>>() ?? [];
        exclusions = detailedTour['exclusions']?.cast<Map<String, dynamic>>() ?? [];
        hotels = (detailedTour['hotels'] ?? []).map<Map<String, dynamic>>((item) => ({
          'name': item['name'] ?? 'Không xác định',
          'location': item['location'] ?? 'Không xác định',
        })).toList();
        print('Parsed destinations: $destinations');
        print('Parsed hotels: $hotels');
        isLoading = false;
      });
    } catch (e, stackTrace) {
      print('Error fetching data: $e\n$stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải dữ liệu: $e')),
      );
      setState(() => isLoading = false);
    }
  }

  Future<void> _showMap(String location, dynamic viTri) async {
    print('Showing map for location: $location, vi_tri: $viTri');
    try {
      List<String>? coordsToUse;

      // Try to use vi_tri for destinations (Itinerary tab)
      if (viTri is String && viTri.isNotEmpty) {
        final parts = viTri.split(',').map((e) => e.trim()).toList();
        if (parts.length >= 2) {
          final lat = double.tryParse(parts[0]);
          final lng = double.tryParse(parts[1]);
          if (lat != null && lng != null) {
            coordsToUse = parts;
          } else {
            print('Invalid coordinates format: $parts');
          }
        } else {
          print('Invalid vi_tri string: $viTri');
        }
      } else if (viTri is List && viTri.length >= 2) {
        final lat = double.tryParse(viTri[0].toString());
        final lng = double.tryParse(viTri[1].toString());
        if (lat != null && lng != null) {
          coordsToUse = [viTri[0].toString(), viTri[1].toString()];
        } else {
          print('Invalid coordinates: $viTri');
        }
      }

      // If no valid vi_tri (e.g., for hotels), geocode the location
      if (coordsToUse == null && location.isNotEmpty && location != 'Không xác định') {
        try {
          final locations = await locationFromAddress(location);
          if (locations.isNotEmpty) {
            final placemark = locations.first;
            coordsToUse = [placemark.latitude.toString(), placemark.longitude.toString()];
            print('Geocoded $location to $coordsToUse');
          } else {
            throw Exception('Không tìm thấy tọa độ cho địa chỉ: $location');
          }
        } catch (geocodeError) {
          print('Geocoding error: $geocodeError');
          throw Exception('Không thể lấy tọa độ cho $location: $geocodeError');
        }
      }

      if (coordsToUse == null) {
        throw Exception('Không có tọa độ hợp lệ để hiển thị bản đồ');
      }

      final tempTour = Tour(
        tourId: 0,
        maTour: 'TEMP_$location',
        tenTour: location,
        diemDen: location,
        viTri: coordsToUse,
        gia: 0,
        soLuongConTrong: 0,
        ngayKhoiHanh: null,
        ngayKetThuc: null,
        diemKhoiHanh: location,
        soLuongToiThieu: 1,
        soLuongToiDa: 50,
        moTa: 'Temporary tour for map view',
        nhomTour: '',
        trangThai: 'Active',
        thoiGianTao: DateTime.now(),
        thoiGianCapNhat: DateTime.now(),
        image: null,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MapScreen(tour: tempTour),
        ),
      );
    } catch (e) {
      print('Error in _showMap: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể hiển thị bản đồ cho $location: $e')),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final departureDate = widget.tour.ngayKhoiHanh != null && widget.tour.ngayKhoiHanh!.isNotEmpty
        ? dateFormat.format(widget.tour.ngayKhoiHanh!.first.ngayKhoiHanh)
        : 'Chưa xác định';

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FutureBuilder<List<MediaTour>>(
              future: TourRepository().fetchMediaByTourId(widget.tour.tourId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(color: Colors.grey.shade200);
                } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                  return Image.asset(
                    'assets/images/hinh1.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      print('Asset image load error: $error');
                      return Container(
                        color: Colors.grey.shade400,
                        child: const Center(child: Text('Image not found')),
                      );
                    },
                  );
                } else {
                  final media = snapshot.data!.firstWhere(
                        (m) => m.loaiMedia == 'HinhAnh',
                    orElse: () => snapshot.data!.first,
                  );
                  return CachedNetworkImage(
                    imageUrl: 'http://10.0.2.2:5000${media.urlMedia}',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.shade200,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) {
                      print('Network image load error for ${media.urlMedia}: $error');
                      return Image.asset(
                        'assets/images/hinh1.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('Asset image load error: $error');
                          return Container(
                            color: Colors.grey.shade400,
                            child: const Center(child: Text('Image not found')),
                          );
                        },
                      );
                    },
                  );
                }
              },
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        "Lịch trình tour",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Ngày khởi hành: $departureDate',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
          ),
          Positioned(
            top: 118,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              height: 50,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.blue,
                labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                tabs: const [
                  Tab(text: "Hành trình"),
                  Tab(text: "Bao gồm"),
                  Tab(text: "Loại trừ"),
                  Tab(text: "Danh sách Khách sạn"),
                ],
              ),
            ),
          ),
          Positioned.fill(
            top: 170,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildItineraryTab(),
                _buildInclusionsTab(),
                _buildExclusionsTab(),
                _buildHotelsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryTab() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (destinations.isEmpty) {
      return const Center(child: Text('Không có thông tin điểm đến'));
    }

    final groupedDestinations = <int, List<Map<String, dynamic>>>{};
    for (var dest in destinations) {
      final day = (dest['day'] is int && dest['day'] > 0) ? dest['day'] : 1;
      groupedDestinations[day] = groupedDestinations[day] ?? [];
      groupedDestinations[day]!.add(dest);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: groupedDestinations.length,
      itemBuilder: (context, index) {
        final day = groupedDestinations.keys.elementAt(index);
        final items = groupedDestinations[day]!;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ExpansionTile(
            title: Text(
              day <= 0 ? 'Không xác định' : 'Ngày $day',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            children: items.map<Widget>((dest) {
              return ListTile(
                leading: dest['image']?.isNotEmpty == true
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: 'http://10.0.2.2:5000${dest['image']}',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey.shade200,
                    ),
                    errorWidget: (context, url, error) =>
                    const Icon(Icons.image_not_supported, size: 50),
                  ),
                )
                    : null,
                title: Text(
                  dest['location'] ?? 'Không xác định',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dest['description'] ?? 'Không có mô tả'),
                    if (dest['time']?.isNotEmpty == true)
                      Text(
                        'Thời gian: ${dest['time']}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                onTap: () => _showMap(dest['location'] ?? '', dest['vi_tri']),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildInclusionsTab() {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : inclusions.isEmpty
        ? const Center(child: Text('Không có thông tin bao gồm'))
        : ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: inclusions.length,
      itemBuilder: (context, index) {
        final item = inclusions[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListTile(
            leading: const Icon(Icons.check, color: Colors.green, size: 24),
            title: Text(item['item'] ?? 'Không có thông tin'),
          ),
        );
      },
    );
  }

  Widget _buildExclusionsTab() {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : exclusions.isEmpty
        ? const Center(child: Text('Không có thông tin loại trừ'))
        : ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: exclusions.length,
      itemBuilder: (context, index) {
        final item = exclusions[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListTile(
            leading: const Icon(Icons.close, color: Colors.black, size: 24),
            title: Text(item['item'] ?? 'Không xác định'),
            subtitle: item['description']?.isNotEmpty == true
                ? Text(
              item['description'],
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildHotelsTab() {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : hotels.isEmpty
        ? const Center(child: Text('Không có khách sạn'))
        : ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: hotels.length,
      itemBuilder: (context, index) {
        final hotel = hotels[index];
        final hasValidLocation = hotel['location']?.isNotEmpty ?? false;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListTile(
            title: Text(
              hotel['name'] ?? 'Không xác định',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(hotel['location'] ?? 'Không xác định'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              if (hasValidLocation) {
                _showMap(hotel['location'] ?? '', null);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Không có địa điểm hợp lệ cho ${hotel['name'] ?? 'khách sạn này'}'),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }
}