// File: lib/service/listtour.dart
import 'dart:convert';
import 'package:do_an/model/create_dat_tour_request.dart';
import 'package:do_an/model/dat_tour.dart';
import 'package:do_an/model/media.dart';
import 'package:do_an/model/tour.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class TourRepository {
  final ApiService _apiService = ApiService();
  final String baseUrl = 'http://10.0.2.2:5000/api'; // Base URL for API

  Future<List<Tour>> fetchTours() async {
    try {
      print('Requesting: api/tours');
      final data = await _apiService.get('api/tours');
      print('API response for api/tours: $data');
      if (data == null || data.isEmpty) {
        print('No tours found');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      final tours = await Future.wait(data.asMap().entries.map((entry) async {
        final index = entry.key;
        final json = entry.value;
        try {
          if (json is! Map<String, dynamic>) {
            print('Error: Expected Map<String, dynamic> at index $index, but got ${json.runtimeType}');
            throw Exception('Invalid tour data at index $index');
          }
          print('Parsing tour at index $index: $json');

          // Fetch media for this tour
          final media = await fetchMediaByTourId(json['tour_id']);
          final primaryImage = media.isNotEmpty ? media.first.urlMedia : null;

          // Fetch departure dates for this tour
          final departures = await fetchDeparturesByTourId(json['tour_id']);
          json['ngay_khoi_hanh'] = departures;

          // Skip bookings fetch to avoid 404 error
          int? soLuongConTrong = json['so_luong_toi_da'] as int?;

          json['image'] = primaryImage;
          json['so_luong_con_trong'] = soLuongConTrong;
          return Tour.fromJson(json);
        } catch (e, stackTrace) {
          print('Error parsing tour at index $index: $json\nError: $e\nStackTrace: $stackTrace');
          rethrow;
        }
      }));

      return tours;
    } catch (e, stackTrace) {
      print('Error fetching tours: $e\nStackTrace: $stackTrace');
      throw Exception('Failed to load tours: $e');
    }
  }

  Future<List<MediaTour>> fetchMediaByTourId(int tourId) async {
    try {
      print('Requesting: api/tours/media/tour/$tourId');
      final data = await _apiService.get('api/tours/media/tour/$tourId');
      print('API response for media/tour/$tourId: $data');
      if (data == null || data.isEmpty) {
        print('No media found for tour $tourId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      return data.asMap().entries.map((entry) {
        final index = entry.key;
        final json = entry.value;
        try {
          if (json is! Map<String, dynamic>) {
            print('Error: Expected Map<String, dynamic> at index $index, but got ${json.runtimeType}');
            throw Exception('Invalid media data at index $index');
          }
          final media = MediaTour.fromJson(json);
          print('Transformed media URL: ${media.urlMedia}');
          return media;
        } catch (e) {
          print('Error parsing media at index $index: $json\nError: $e');
          rethrow;
        }
      }).toList();
    } catch (e) {
      print('Error fetching media for tour $tourId: $e');
      throw Exception('Failed to load media: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDeparturesByTourId(int tourId) async {
    try {
      print('Requesting: api/tours/$tourId/departures');
      final data = await _apiService.get('api/tours/$tourId/departures');
      print('API response for tours/$tourId/departures: $data');
      if (data == null || data.isEmpty) {
        print('No departures found for tour $tourId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      return data.map((json) {
        if (json is! Map<String, dynamic>) {
          print('Error: Expected Map<String, dynamic>, but got ${json.runtimeType}');
          throw Exception('Invalid departure data');
        }
        return json;
      }).toList();
    } catch (e, stackTrace) {
      print('Error fetching departures for tour $tourId: $e\nStackTrace: $stackTrace');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchDestinationsByTour(int tourId) async {
    try {
      print('Requesting: api/tours/$tourId/itinerary');
      final data = await _apiService.get('api/tours/$tourId/itinerary'); // Added 'api/'
      print('API response for api/tours/$tourId/itinerary: $data');

      if (data == null || data.isEmpty) {
        print('No itinerary data found for tour $tourId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      List<Map<String, dynamic>> destinations = [];
      for (var itinerary in data) {
        if (itinerary is! Map<String, dynamic>) {
          print('Invalid itinerary item: Expected Map<String, dynamic>, got ${itinerary.runtimeType}');
          continue;
        }

        final diadiems = itinerary['itinerary_diadiems'] as List? ?? [];
        if (diadiems.isEmpty) {
          print('No diadiems found in itinerary: $itinerary');
          continue;
        }

        for (var diadiem in diadiems) {
          if (diadiem is! Map<String, dynamic>) {
            print('Invalid diadiem item: Expected Map<String, dynamic>, got ${diadiem.runtimeType}');
            continue;
          }

          final viTri = diadiem['vi_tri'] != null
              ? (diadiem['vi_tri'] as String).split(',').map((e) => e.trim()).toList()
              : ['0.0', '0.0'];

          destinations.add({
            'day': itinerary['ngay'] ?? 1,
            'location': diadiem['ten_dia_diem'] ?? 'Không có địa điểm',
            'description': diadiem['mo_ta'] ?? 'Không có mô tả',
            'image': '', // Update if image is available
            'time': itinerary['gio'] ?? '',
            'vi_tri': viTri,
          });
          print('Added destination: ${destinations.last}');
        }
      }

      if (destinations.isEmpty) {
        print('No valid destinations parsed for tour $tourId');
      } else {
        print('Successfully parsed ${destinations.length} destinations for tour $tourId');
      }
      return destinations;
    } catch (e, stackTrace) {
      print('Error fetching itinerary for tour $tourId: $e\nStackTrace: $stackTrace');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchInclusionsByTour(int tourId) async {
    try {
      print('Requesting: api/tours/$tourId/inclusions');
      final data = await _apiService.get('api/tours/$tourId/inclusions');
      print('API response for tours/$tourId/inclusions: $data');
      if (data == null || data.isEmpty) {
        print('No inclusions found for tour $tourId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      return data.map((item) {
        if (item is! Map<String, dynamic>) {
          print('Invalid inclusion item: Expected Map<String, dynamic>, got ${item.runtimeType}');
          return null;
        }
        return {
          'inclusion_id': item['inclusion_id'],
          'item': item['inclusion_description'] ?? 'Không có thông tin',
        };
      }).where((item) => item != null).cast<Map<String, dynamic>>().toList();
    } catch (e) {
      print('Error fetching inclusions for tour $tourId: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchExclusionsByTour(int tourId) async {
    try {
      print('Requesting: api/tours/$tourId/exclusions');
      final data = await _apiService.get('api/tours/$tourId/exclusions');
      print('API response for api/tours/$tourId/exclusions: $data');

      if (data == null || data.isEmpty) {
        print('No exclusions found for tour $tourId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      List<Map<String, dynamic>> exclusions = data.map((item) {
        if (item is! Map<String, dynamic>) {
          print('Invalid exclusion item: Expected Map<String, dynamic>, got ${item.runtimeType}');
          return null;
        }
        return {
          'exclusion_id': item['exclusion_id'],
          'item': item['noi_dung'] ?? item['exclusion_description'] ?? 'Không có thông tin',
          'description': item['mo_ta'] ?? item['description'] ?? '',
        };
      }).where((item) => item != null).cast<Map<String, dynamic>>().toList();

      if (exclusions.isEmpty) {
        print('No valid exclusions parsed for tour $tourId');
      }
      return exclusions;
    } catch (e) {
      print('Error fetching exclusions for tour $tourId: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchHotelsByTour(int tourId) async {
    try {
      print('Requesting: api/tours/$tourId/hotels');
      final data = await _apiService.get('api/tours/$tourId/hotels');
      print('API response for tours/$tourId/hotels: $data');
      if (data == null || data.isEmpty) {
        print('No hotels found for tour $tourId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      return data.map((item) {
        if (item is! Map<String, dynamic>) {
          print('Invalid hotel item: Expected Map<String, dynamic>, got ${item.runtimeType}');
          return null;
        }
        final viTri = item['vi_tri'] != null
            ? (item['vi_tri'] as String).split(',').map((e) => e.trim()).toList()
            : ['0.0', '0.0'];
        return {
          'hotel_id': item['hotel_id'],
          'name': item['ten_khach_san'] ?? 'Không có tên',
          'location': item['dia_chi'] ?? 'Không có địa điểm',
          'description': item['mo_ta'] ?? '',
          'vi_tri': viTri,
        };
      }).where((item) => item != null).cast<Map<String, dynamic>>().toList();
    } catch (e) {
      print('Error fetching hotels for tour $tourId: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> fetchTourDetails(int tourId) async {
    try {
      print('Requesting: api/tours/$tourId');
      final data = await _apiService.get('api/tours/$tourId');
      print('API response for tours/$tourId: $data');
      if (data is! Map<String, dynamic>) {
        print('Error: Expected Map<String, dynamic>, got ${data.runtimeType}');
        throw Exception('Invalid tour details data');
      }

      final destinations = await fetchDestinationsByTour(tourId);
      final inclusions = await fetchInclusionsByTour(tourId);
      final exclusions = await fetchExclusionsByTour(tourId);
      final hotels = await fetchHotelsByTour(tourId);

      return {
        'tour': Tour.fromJson(data),
        'destinations': destinations,
        'inclusions': inclusions,
        'exclusions': exclusions,
        'hotels': hotels,
      };
    } catch (e, stackTrace) {
      print('Error fetching tour details for tour $tourId: $e\nStackTrace: $stackTrace');
      return {
        'tour': Tour(
          tourId: tourId,
          maTour: '',
          tenTour: '',
          diemKhoiHanh: '',
          diemDen: '',
          gia: 0.0,
          ngayKhoiHanh: null,
          ngayKetThuc: null,
          soLuongToiThieu: null,
          soLuongToiDa: null,
          moTa: '',
          nhomTour: '',
          trangThai: 'ChoDuyet',
          thoiGianTao: DateTime.now(),
          thoiGianCapNhat: DateTime.now(),
        ),
        'destinations': [],
        'inclusions': [],
        'exclusions': [],
        'hotels': [],
      };
    }
  }

  Future<DatTour> bookTour(CreateDatTourRequest request) async {
    try {
      print('Requesting: tours/bookings/add');
      print('Request body: ${jsonEncode(request.toJson())}');
      final data = await _apiService.post('tours/bookings/add', request.toJson());
      print('API response for tours/bookings/add: $data');
      return DatTour.fromJson(data);
    } catch (e) {
      print('Error booking tour: $e');
      rethrow;
    }
  }
  Future<List<Tour>> fetchAssignedToursByGuide(int userId) async {
    try {
      print('Requesting: api/phan-cong-tour/huong-dan-vien/$userId');
      final data = await _apiService.get('api/phan-cong-tour/huong-dan-vien/$userId');
      print('API response for phan-cong-tour/huong-dan-vien/$userId: $data');

      if (data == null || data.isEmpty) {
        print('No assigned tours found for user $userId');
        return [];
      }

      if (data is! List) {
        print('Error: Expected a List, but got ${data.runtimeType}');
        throw Exception('Invalid API response: Expected a List');
      }

      final tours = await Future.wait(data.asMap().entries.map((entry) async {
        final index = entry.key;
        final json = entry.value;
        try {
          if (json is! Map<String, dynamic>) {
            print('Error: Expected Map<String, dynamic> at index $index, but got ${json.runtimeType}');
            throw Exception('Invalid phan cong data at index $index');
          }

          // Lấy thông tin tour từ trường tour trong JSON
          final tourJson = json['tour'];
          if (tourJson == null || tourJson is! Map<String, dynamic>) {
            print('Error: Invalid tour data at index $index');
            throw Exception('Invalid tour data at index $index');
          }

          // Lấy media cho tour
          final media = await fetchMediaByTourId(tourJson['tour_id']);
          final primaryImage = media.isNotEmpty ? media.first.urlMedia : null;

          // Lấy ngày khởi hành từ phân công
          final departures = [
            {
              'ngay_khoi_hanh': json['ngay_khoi_hanh'],
              'so_luong_con_trong': tourJson['so_luong_toi_da'],
            }
          ];

          tourJson['ngay_khoi_hanh'] = departures;
          tourJson['image'] = primaryImage;
          tourJson['so_luong_con_trong'] = tourJson['so_luong_toi_da'];

          return Tour.fromJson(tourJson);
        } catch (e, stackTrace) {
          print('Error parsing tour at index $index: $json\nError: $e\nStackTrace: $stackTrace');
          rethrow;
        }
      }));

      return tours;
    } catch (e, stackTrace) {
      print('Error fetching assigned tours for user $userId: $e\nStackTrace: $stackTrace');
      throw Exception('Failed to load assigned tours: $e');
    }
  }

  Future<String> createVNPayPayment(int orderId, double amount, String orderInfo) async {
    try {
      print('Requesting: api/vnpay/create-payment');
      final uri = Uri.parse('http://10.0.2.2:5000/api/vnpay/create-payment');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'orderId': orderId,
          'amount': amount,
          'orderInfo': orderInfo,
        }),
      );

      print('VNPay create response status: ${response.statusCode}');
      print('VNPay create response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['paymentUrl'];
      } else {
        throw Exception('Failed to create VNPay payment URL: ${response.body}');
      }
    } catch (e) {
      print('Error creating VNPay payment URL: $e');
      throw Exception('Failed to create VNPay payment URL: $e');
    }
  }

}