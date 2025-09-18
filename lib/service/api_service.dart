import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import '../firebase_helper.dart';
import '../main.dart';
import '../model/booking.dart';
import '../model/media.dart';

class ApiService {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000'; // Emulator
    } else {
      return 'http://192.168.1.100:5000'; // Physical device
    }
  }

  static String get vnpayBaseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080/api/vnpay'; // Emulator
    } else {
      return 'http://192.168.1.100:8080/api/vnpay'; // Physical device
    }
  }
  //static const String vnpayBaseUrl = 'http://10.0.2.2:8080/api/vnpay';

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  ApiService._internal() {
    print('ApiService: Singleton instantiated at ${DateTime.now()}');
  }

  String? _token;
  int? _userId;
  String? _vaiTro;
  String? _ten_dang_nhap;
  String? _ho_ten;
  String? _email;
  String? _so_dien_thoai;
  final http.Client _client = http.Client();

  Map<String, String> getHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<Map<String, dynamic>> createCheckInRequest({
    required String datTourId,
    required int tourId,
    required int nguoiDungId,
    String? ngayDiemDanh,
    String? gioDiemDanh,
    String? diaDiem,
    String? ghiChu,
  }) async {
    try {
      final body = {
        'tour_id': tourId,
        'nguoi_dung_id': nguoiDungId,
        'send_fcm_notification': true,
        if (ngayDiemDanh != null) 'ngay_diem_danh': ngayDiemDanh,
        if (gioDiemDanh != null) 'gio_diem_danh': gioDiemDanh,
        if (diaDiem != null) 'dia_diem': diaDiem,
        if (ghiChu != null) 'ghi_chu': ghiChu,
      };
      print('ApiService createCheckInRequest: Sending request with body=$body');
      final response = await post('api/diem-danh/request/$datTourId', body);
      print('ApiService createCheckInRequest: Response=$response');
      if (response['message'] == 'Đã tạo yêu cầu điểm danh thành công' && response['diemDanh'] != null) {
        return response;
      }
      throw Exception(response['message'] ?? 'Tạo yêu cầu điểm danh thất bại');
    } catch (e) {
      print('ApiService createCheckInRequest error: $e');
      throw Exception('Lỗi khi tạo yêu cầu điểm danh: $e');
    }
  }


  Future<void> sendFcmNotification({
    required int userId,
    required String title,
    required String body,
    required Map<String, String> data,
    required BuildContext context,
  }) async {
    if (!isFirebaseInitialized()) {
      print('ApiService sendFcmNotification: Firebase not initialized, skipping');
      return;
    }
    try {
      final response = await get('api/fcm/tokens/$userId');
      final List<String> fcmTokens = (response['tokens'] as List<dynamic>?)
          ?.cast<String>()
          .where((token) => token.isNotEmpty)
          .toList() ??
          [];

      if (fcmTokens.isEmpty) {
        print('ApiService sendFcmNotification: No FCM tokens found for userId = $userId');
        return;
      }

      final tourId = int.tryParse(data['tour_id'] ?? '0') ?? 0;
      final userName = data['user_name'] ?? 'Khách hàng';
      final bookingData = [data];

      await Provider.of<FcmNotificationService>(context, listen: false).sendFcmNotification(
        fcmTokens,
        context,
        bookingData,
        title,
        body,
        tourId,
        userId,
        userName,
      );

      print('ApiService sendFcmNotification: Notification sent successfully to userId = $userId');
    } catch (e) {
      print('ApiService sendFcmNotification error: $e');
      throw Exception('Failed to send FCM notification: $e');
    }
  }
  void setToken(String token,
      {int? userId,
        String? vaiTro,
        String? ten_dang_nhap,
        String? ho_ten,
        String? email,
        String? so_dien_thoai}) {
    _token = token;
    _userId = userId;
    _vaiTro = vaiTro;
    _ten_dang_nhap = ten_dang_nhap;
    _ho_ten = ho_ten;
    _email = email;
    _so_dien_thoai = so_dien_thoai;
    print(
        'ApiService setToken: token=${token.substring(0, 10)}..., userId=$userId, vaiTro=$vaiTro, ten_dang_nhap=$ten_dang_nhap, ho_ten=$ho_ten, email=$email, so_dien_thoai=$so_dien_thoai');
  }

  Future<Map<String, dynamic>?> getCurrentUserInfo() async {
    try {
      print('ApiService getCurrentUserInfo: token=$_token, userId=$_userId');
      if (_token == null || _userId == null) {
        print('ApiService getCurrentUserInfo: Missing token or userId');
        return getCurrentUserInfoSync();
      }

      final url = Uri.parse('$baseUrl/api/auth/verify');
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $_token'},
      );
      print(
          'ApiService getCurrentUserInfo response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data['user'] as Map<String, dynamic>?;
        if (user != null && user['nguoi_dung_id'] != null) {
          _userId =
              int.tryParse(user['nguoi_dung_id']?.toString() ?? '') ?? _userId;
          _ten_dang_nhap = user['ten_dang_nhap']?.toString();
          _ho_ten = user['ho_ten']?.toString();
          _email = user['email']?.toString();
          _so_dien_thoai = user['so_dien_thoai']?.toString();
          _vaiTro = user['vai_tro']?.toString() ?? 'KhachHang';

          final authInfo = {
            'userId': _userId,
            'token': _token,
            'ten_dang_nhap':
            _ten_dang_nhap?.isNotEmpty == true ? _ten_dang_nhap : null,
            'ho_ten': _ho_ten?.isNotEmpty == true ? _ho_ten : null,
            'email': _email?.isNotEmpty == true ? _email : null,
            'so_dien_thoai':
            _so_dien_thoai?.isNotEmpty == true ? _so_dien_thoai : null,
            'vai_tro': _vaiTro?.isNotEmpty == true ? _vaiTro : 'KhachHang',
          };
          print('ApiService getCurrentUserInfo success: $authInfo');
          return authInfo;
        }
      }
      print('ApiService getCurrentUserInfo: Invalid response');
      return getCurrentUserInfoSync();
    } catch (e) {
      print('ApiService getCurrentUserInfo error: $e');
      return getCurrentUserInfoSync();
    }
  }

  Map<String, dynamic>? getCurrentUserInfoSync() {
    print('ApiService getCurrentUserInfoSync: userId=$_userId, token=$_token');
    if (_userId == null || _token == null) {
      print('ApiService getCurrentUserInfoSync: No user info');
      return null;
    }
    final authInfo = {
      'userId': _userId,
      'token': _token,
      'ten_dang_nhap':
      _ten_dang_nhap?.isNotEmpty == true ? _ten_dang_nhap : null,
      'ho_ten': _ho_ten?.isNotEmpty == true ? _ho_ten : null,
      'email': _email?.isNotEmpty == true ? _email : null,
      'so_dien_thoai':
      _so_dien_thoai?.isNotEmpty == true ? _so_dien_thoai : null,
      'vai_tro': _vaiTro?.isNotEmpty == true ? _vaiTro : 'KhachHang',
    };
    print('ApiService getCurrentUserInfoSync result: $authInfo');
    return authInfo;
  }

  Future<dynamic> get(String endpoint) async {
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService GET $uri with headers: $headers');
      final response = await _client.get(uri, headers: headers);
      print(
          'ApiService GET $endpoint response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to fetch $endpoint: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService GET $endpoint error: $e');
      rethrow;
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService POST $uri with headers: $headers, body: $body');
      final response =
      await _client.post(uri, headers: headers, body: jsonEncode(body));
      print(
          'ApiService POST $endpoint response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Failed to post $endpoint: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService POST $endpoint error: $e');
      throw Exception('API error: $e');
    }
  }

  Future<Map<String, dynamic>?> postLogin(
      String ten_dang_nhap, String mat_khau) async {
    try {
      final url = Uri.parse('$baseUrl/api/auth/login');
      final body = jsonEncode({
        'ten_dang_nhap': ten_dang_nhap.trim(),
        'mat_khau': mat_khau.trim(),
      });
      print('ApiService postLogin request: $url, body: $body');
      final response = await http.post(url,
          headers: {'Content-Type': 'application/json'}, body: body);
      print(
          'ApiService postLogin response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data['user'] as Map<String, dynamic>?;
        if (user == null) {
          print('ApiService postLogin error: No user data in response');
          throw Exception('No user data in response');
        }
        final userId = int.tryParse(user['nguoi_dung_id']?.toString() ??
            user['id']?.toString() ??
            user['user_id']?.toString() ??
            '');
        if (userId == null) {
          print('ApiService postLogin error: Invalid user ID');
          throw Exception('Invalid user ID');
        }
        setToken(
          data['token'],
          userId: userId,
          vaiTro: user['vai_tro']?.toString() ??
              user['role']?.toString() ??
              'KhachHang',
          ten_dang_nhap: user['ten_dang_nhap']?.toString() ?? '',
          ho_ten:
          user['ho_ten']?.toString() ?? user['full_name']?.toString() ?? '',
          email: user['email']?.toString() ?? '',
          so_dien_thoai: user['so_dien_thoai']?.toString() ??
              user['phone']?.toString() ??
              '',
        );
        await _sendFcmTokenToServer(data['token']);
        return data;
      } else {
        print(
            'ApiService postLogin failed: ${response.statusCode} - ${response.body}');
        throw Exception(
            'Đăng nhập thất bại: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService postLogin error: $e');
      throw Exception('Lỗi kết nối: $e');
    }
  }
  Future<void> initializeFcmTokenRefresh() async {
    if (!isFirebaseInitialized()) {
      print('ApiService: Firebase not initialized, skipping FCM token refresh');
      return;
    }
    try {
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        final userInfo = await getCurrentUserInfo();
        if (userInfo != null && userInfo['token'] != null) {
          await post('api/fcm/token', {'fcm_token': newToken});
          print('ApiService: Refreshed FCM token sent to backend');
        }
      });
    } catch (e, stackTrace) {
      print('ApiService: FCM token refresh initialization error: $e, stackTrace: $stackTrace');
    }
  }
  Future<void> _sendFcmTokenToServer(String userToken) async {
    if (!isFirebaseInitialized()) {
      print('ApiService _sendFcmTokenToServer: Firebase not initialized, skipping');
      return;
    }
    try {
      print('ApiService _sendFcmTokenToServer: Attempting to get FCM token');
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null) {
        print('ApiService _sendFcmTokenToServer: FCM token is null');
        return;
      }
      print('ApiService _sendFcmTokenToServer: FCM token obtained: $fcmToken');
      final response = await post(
        'api/fcm/token',
        {'fcm_token': fcmToken},
      );
      print('ApiService _sendFcmTokenToServer response: ${response}');
      if (response['message'] == 'Cập nhật FCM token thành công') {
        print('ApiService _sendFcmTokenToServer: FCM token sent successfully');
      } else {
        print('ApiService _sendFcmTokenToServer: Failed to send FCM token');
      }
    } catch (e) {
      print('ApiService _sendFcmTokenToServer error: $e');
    }
  }

  Future<Map<String, dynamic>> register(String ten_dang_nhap, String ho_ten,
      String email, String so_dien_thoai, String mat_khau) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'ten_dang_nhap': ten_dang_nhap,
          'ho_ten': ho_ten,
          'email': email,
          'so_dien_thoai': so_dien_thoai,
          'mat_khau': mat_khau,
        }),
      );
      print(
          'ApiService register response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final user = data['user'] as Map<String, dynamic>?;
        final userId = int.tryParse(user?['nguoi_dung_id']?.toString() ??
            user?['id']?.toString() ??
            '');
        setToken(
          data['token'],
          userId: userId,
          vaiTro: user?['vai_tro']?.toString() ?? 'KhachHang',
          ten_dang_nhap: user?['ten_dang_nhap']?.toString() ?? '',
          ho_ten: user?['ho_ten']?.toString() ?? '',
          email: user?['email']?.toString() ?? '',
          so_dien_thoai: user?['so_dien_thoai']?.toString() ?? '',
        );
        await _sendFcmTokenToServer(data['token']);
        return data;
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      print('ApiService register error: $e');
      throw Exception('Registration failed: $e');
    }
  }

  Future<Map<String, dynamic>> googleSignIn({
    required String idToken,
    String? ten_dang_nhap,
    String? ho_ten,
    String? so_dien_thoai,
    bool isRegister = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id_token': idToken,
          'is_register': isRegister,
          if (isRegister) ...{
            'ten_dang_nhap': ten_dang_nhap,
            'ho_ten': ho_ten,
            'so_dien_thoai': so_dien_thoai,
          },
        }),
      );
      print(
          'ApiService googleSignIn response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final user = data['user'] as Map<String, dynamic>?;
        final userId = int.tryParse(user?['nguoi_dung_id']?.toString() ??
            user?['id']?.toString() ??
            '');
        setToken(
          data['token'],
          userId: userId,
          vaiTro: user?['vai_tro']?.toString() ?? 'KhachHang',
          ten_dang_nhap: user?['ten_dang_nhap']?.toString() ?? '',
          ho_ten: user?['ho_ten']?.toString() ?? '',
          email: user?['email']?.toString() ?? '',
          so_dien_thoai: user?['so_dien_thoai']?.toString() ?? '',
        );
        await _sendFcmTokenToServer(data['token']);
        return data;
      } else {
        throw Exception('Google Sign-In failed: ${response.body}');
      }
    } catch (e) {
      print('ApiService googleSignIn error: $e');
      throw Exception('Google Sign-In failed: $e');
    }
  }

  Future<dynamic> searchTours(String destination, String tourGroup) async {
    final url = '$baseUrl/api/tours?destination=$destination';
    final response = await http.get(
      Uri.parse(url),
      headers: _token != null ? {'Authorization': 'Bearer $_token'} : {},
    );
    print(
        'ApiService searchTours response: ${response.statusCode} - ${response.body}');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to search tours: ${response.statusCode}');
    }
  }

  Future<void> createBooking(Booking booking) async {
    final body = booking.toJson();
    await post('api/bookings', body);
  }

  Future<String> createVNPayPayment(int datTourId, double amount) async {
    try {
      final uri =
      Uri.parse('$vnpayBaseUrl/create?datTourId=$datTourId&amount=$amount');
      final response =
      await http.post(uri, headers: {'Content-Type': 'application/json'});
      print(
          'ApiService createVNPayPayment response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to create VNPay payment URL: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService createVNPayPayment error: $e');
      throw Exception('Failed to create VNPay payment URL: $e');
    }
  }

  Future<bool> _hasBookedTour(int userId, int tourId) async {
    try {
      final bookings =
      await get('api/bookings?user_id=$userId&tour_id=$tourId');
      return bookings is List && bookings.isNotEmpty;
    } catch (e) {
      print('ApiService _hasBookedTour error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> getChatGroup(String tourId) async {
    try {
      final userInfo = await getCurrentUserInfo();
      if (userInfo == null) {
        print('ApiService getChatGroup: No user info available');
        throw Exception('No user info available');
      }
      final int userId = userInfo['userId'];
      final String vaiTro = userInfo['vai_tro'];
      print(
          'ApiService getChatGroup: userId=$userId, vaiTro=$vaiTro, tourId=$tourId');
      if (vaiTro != 'HuongDanVien') {
        if (vaiTro != 'KhachHang') {
          throw Exception(
              'Access denied: Only HuongDanVien or KhachHang can access chat groups.');
        }
        final hasBooked = await _hasBookedTour(userId, int.parse(tourId));
        if (!hasBooked) {
          throw Exception(
              'Access denied: You must book tour $tourId to access its chat group.');
        }
      }
      final data = await get('api/chat/groups/$tourId');
      return data;
    } catch (e) {
      print('ApiService getChatGroup error: $e');
      throw Exception('Failed to fetch chat group: $e');
    }
  }

  Future<List<dynamic>> fetchMessages(int groupId, int tourId) async {
    try {
      final userInfo = await getCurrentUserInfo();
      if (userInfo == null) {
        print('ApiService fetchMessages: No user info available');
        throw Exception('No user info available');
      }
      final int userId = userInfo['userId'];
      final String vaiTro = userInfo['vai_tro'];
      print(
          'ApiService fetchMessages: userId=$userId, vaiTro=$vaiTro, groupId=$groupId, tourId=$tourId');
      if (vaiTro != 'HuongDanVien') {
        if (vaiTro != 'KhachHang') {
          throw Exception(
              'Access denied: Only HuongDanVien or KhachHang can fetch messages.');
        }
        final hasBooked = await _hasBookedTour(userId, tourId);
        if (!hasBooked) {
          throw Exception(
              'Access denied: You must book tour $tourId to fetch messages.');
        }
      }
      final data = await get('api/chat/groups/$groupId/messages');
      final messages = data['messages'] as List<dynamic>?;
      if (messages == null) {
        print('ApiService fetchMessages: No messages found in response');
        throw Exception('No messages found in response');
      }
      print('ApiService fetchMessages: Fetched ${messages.length} messages');
      return messages;
    } catch (e) {
      print('ApiService fetchMessages error: $e');
      throw Exception('Failed to fetch messages: $e');
    }
  }

  Future<void> sendMessage(
      int groupId, String content, bool isNotification, int tourId) async {
    try {
      final userInfo = await getCurrentUserInfo();
      if (userInfo == null) {
        print('ApiService sendMessage: No user info available');
        throw Exception('No user info available');
      }
      final int userId = userInfo['userId'];
      final String vaiTro = userInfo['vai_tro'];
      print(
          'ApiService sendMessage: userId=$userId, vaiTro=$vaiTro, groupId=$groupId, tourId=$tourId');
      if (vaiTro != 'HuongDanVien') {
        if (vaiTro != 'KhachHang') {
          throw Exception(
              'Access denied: Only HuongDanVien or KhachHang can send messages.');
        }
        final hasBooked = await _hasBookedTour(userId, tourId);
        if (!hasBooked) {
          throw Exception(
              'Access denied: You must book tour $tourId to send messages.');
        }
      }
      await post('api/chat/groups/$groupId/messages', {
        'sender_id': userId,
        'content': content,
        'is_notification': isNotification,
      });
    } catch (e) {
      print('ApiService sendMessage error: $e');
      throw Exception('Failed to send message: $e');
    }
  }

  Future<void> addUserToChatGroup(int tourId, int userId) async {
    try {
      await post('api/chat/groups/$tourId/members', {'user_id': userId});
    } catch (e) {
      print('ApiService addUserToChatGroup error: $e');
      throw Exception('Failed to add user to chat group: $e');
    }
  }

  Future<Map<String, dynamic>> fetchTourAssignments(int userId) async {
    try {
      final uri = Uri.parse(
          '$baseUrl/api/phan-cong-tour/huong-dan-vien/$userId/status');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService fetchTourAssignments: GET $uri, headers: $headers');
      final response = await _client.get(uri, headers: headers);
      print(
          'ApiService fetchTourAssignments response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
            'Failed to fetch tour assignments: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService fetchTourAssignments error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchDatTourDetail(String datTourId) async {
    final uri = Uri.parse('http://10.0.2.2:5000/api/dat-tour/$datTourId');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $_token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to fetch dat tour detail: ${response.statusCode}');
  }

  Future<List<dynamic>> getBookings(int userId) async {
    try {
      final uri = Uri.parse('$baseUrl/api/booking/my-bookings/$userId');
      final headers = {
        'Authorization': _token != null ? 'Bearer $_token' : '',
        'Content-Type': 'application/json',
      };
      print(
          'ApiService getBookings: GET $uri, headers: {Authorization: Bearer ${_token?.substring(0, 10)}..., Content-Type: application/json}');
      if (_token == null) {
        print('ApiService getBookings: No token provided');
        throw Exception('No authentication token available');
      }
      final response = await http.get(uri, headers: headers);
      print(
          'ApiService getBookings response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey('datTour')) {
          print('API returned single datTour, wrapping in list');
          return [data['datTour']];
        } else if (data is List) {
          return data;
        } else {
          print('ApiService getBookings: Unexpected response format - $data');
          return [];
        }
      } else {
        throw Exception(
            'Failed to load bookings: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService getBookings error: $e');
      rethrow;
    }
  }

  Future<void> confirmCheckInWithDiemDanhId({
    required int diemDanhId,
    required String status,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/diem-danh/xac-nhan/$diemDanhId');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      final body = jsonEncode({'trang_thai': status});
      print(
          'ApiService confirmCheckInWithDiemDanhId: PUT $uri, headers: $headers, body: $body');

      final response = await _client.put(uri, headers: headers, body: body);
      print(
          'ApiService confirmCheckInWithDiemDanhId response for diemDanhId=$diemDanhId: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['message'] != 'Xác nhận điểm danh thành công') {
          throw Exception(
              decodedResponse['message'] ?? 'Xác nhận điểm danh thất bại');
        }
      } else {
        String errorMessage =
            'Failed to confirm check-in: ${response.statusCode}';
        try {
          final decodedError = jsonDecode(response.body);
          errorMessage += ' - ${decodedError['message'] ?? response.body}';
        } catch (_) {
          errorMessage += ' - ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print(
          'ApiService confirmCheckInWithDiemDanhId error for diemDanhId=$diemDanhId: $e');
      throw Exception('Lỗi khi xác nhận điểm danh: $e');
    }
  }

  Future<void> confirmCheckIn({
    required String datTourId,
    required int tourId,
  }) async {
    try {
      final response = await post(
        'api/diem-danh',
        {
          'dat_tour_id': datTourId,
          'tour_id': tourId,
          'trang_thai': 'Đã điểm danh',
        },
      );
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Xác nhận điểm danh thất bại');
      }
    } catch (e) {
      throw Exception('Lỗi khi xác nhận điểm danh: $e');
    }
  }

  Future<Map<String, dynamic>> getCheckInStatus(String datTourId) async {
    try {
      final baseUrl = await ApiService.baseUrl;
      final uri = Uri.parse('$baseUrl/api/diem-danh/status/$datTourId');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService getCheckInStatus: GET $uri, headers: $headers');

      final response = await _client.get(uri, headers: headers);
      print('ApiService getCheckInStatus response for datTourId=$datTourId: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        print('ApiService getCheckInStatus: Decoded response type: ${decodedResponse.runtimeType}, content: $decodedResponse');
        print('ApiService getCheckInStatus: diemDanh type: ${decodedResponse['diemDanh']?.runtimeType}, content: ${decodedResponse['diemDanh']}');

        if (decodedResponse['diemDanh'] != null && decodedResponse['diemDanh'] is Map<String, dynamic>) {
          return decodedResponse['diemDanh'] as Map<String, dynamic>;
        } else {
          throw Exception('Invalid or missing diemDanh field: ${decodedResponse['message'] ?? 'Unknown error'}');
        }
      } else {
        String errorMessage = 'Lấy trạng thái điểm danh thất bại: ${response.statusCode}';
        try {
          final decodedError = jsonDecode(response.body);
          errorMessage += ' - ${decodedError['message'] ?? response.body}';
        } catch (_) {
          errorMessage += ' - ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('ApiService getCheckInStatus error for datTourId=$datTourId: $e');
      throw Exception('Lỗi khi lấy trạng thái điểm danh: $e');
    }
  }

  Future<bool> markNotificationAsRead(int notificationId) async {
    try {
      final userInfo = getCurrentUserInfoSync();
      if (userInfo == null || userInfo['token'] == null) {
        print('ApiService markNotificationAsRead: No user info or token');
        return false;
      }
      final response = await http.put(
        Uri.parse('$baseUrl/api/thong-bao/$notificationId/read'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userInfo['token']}',
        },
      );
      print(
          'ApiService PUT api/thong-bao/$notificationId/read response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception(
            'Failed to mark notification $notificationId as read: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('ApiService markNotificationAsRead error: $e');
      return false;
    }
  }

  Future<List<dynamic>> fetchNotifications(int userId, {String? datTourId}) async {
    try {
      final queryParameters = <String, String>{'user_id': userId.toString()};
      if (datTourId != null) {
        queryParameters['dat_tour_id'] = datTourId;
      }
      final uri = Uri.parse('$baseUrl/api/thong-bao')
          .replace(queryParameters: queryParameters);
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService fetchNotifications: GET $uri, headers: $headers');

      final response = await _client.get(uri, headers: headers);
      print(
          'ApiService fetchNotifications response for userId=$userId, datTourId=$datTourId: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse['thongBao'] is List<dynamic>) {
          return decodedResponse['thongBao'] as List<dynamic>;
        } else {
          throw Exception('Phản hồi không hợp lệ từ API thông báo');
        }
      } else {
        String errorMessage = 'Lấy thông báo thất bại: ${response.statusCode}';
        try {
          final decodedError = jsonDecode(response.body);
          errorMessage += ' - ${decodedError['message'] ?? response.body}';
        } catch (_) {
          errorMessage += ' - ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('ApiService fetchNotifications error: $e');
      throw Exception('Lỗi khi lấy thông báo: $e');
    }
  }

  Future<List<dynamic>> fetchCheckInRequests(int userId) async {
    try {
      final uri = Uri.parse('$baseUrl/api/diem-danh/$userId/requests');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService fetchCheckInRequests: GET $uri, headers: $headers');

      final response = await _client.get(uri, headers: headers);
      print(
          'ApiService fetchCheckInRequests response for userId=$userId: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse['status'] == 'success' &&
            decodedResponse['data'] is List<dynamic>) {
          return decodedResponse['data'] as List<dynamic>;
        } else {
          throw Exception(decodedResponse['message'] ??
              'Phản hồi không hợp lệ từ API yêu cầu điểm danh');
        }
      } else {
        String errorMessage =
            'Lấy danh sách yêu cầu điểm danh thất bại: ${response.statusCode}';
        try {
          final decodedError = jsonDecode(response.body);
          errorMessage += ' - ${decodedError['message'] ?? response.body}';
        } catch (_) {
          errorMessage += ' - ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('ApiService fetchCheckInRequests error for userId=$userId: $e');
      throw Exception('Lỗi khi lấy danh sách yêu cầu điểm danh: $e');
    }
  }

  Future<List<dynamic>> fetchTourCheckInStatuses(int datTourId) async {
    try {
      final uri = Uri.parse('$baseUrl/api/diem-danh/tour/$datTourId/check-ins');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };
      print('ApiService fetchTourCheckInStatuses: GET $uri, headers: $headers');

      final response = await _client.get(uri, headers: headers);
      print(
          'ApiService fetchTourCheckInStatuses response for datTourId=$datTourId: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['message'] ==
            'Lấy danh sách trạng thái điểm danh thành công' &&
            decodedResponse['checkIns'] is List<dynamic>) {
          return decodedResponse['checkIns'] as List<dynamic>;
        } else {
          throw Exception(decodedResponse['message'] ??
              'Lấy trạng thái điểm danh thất bại');
        }
      } else {
        String errorMessage =
            'Lấy trạng thái điểm danh thất bại: ${response.statusCode}';
        try {
          final decodedError = jsonDecode(response.body);
          errorMessage += ' - ${decodedError['message'] ?? response.body}';
        } catch (_) {
          errorMessage += ' - ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print(
          'ApiService fetchTourCheckInStatuses error for datTourId=$datTourId: $e');
      throw Exception('Lỗi khi lấy trạng thái điểm danh: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchTourGuideInfo(String datTourId) async {
    final userInfo = await getCurrentUserInfo();
    if (userInfo == null || userInfo['token'] == null) {
      throw Exception('Phiên đăng nhập hết hạn');
    }
    final response = await http.get(
      Uri.parse('http://10.0.2.2:5000/api/dat-tour/$datTourId/guide'),
      headers: {'Authorization': 'Bearer ${userInfo['token']}'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchParticipants(int tourId) async {
    try {
      final baseUrl = await ApiService.baseUrl;
      final uri = Uri.parse('$baseUrl/api/phan-cong-tour/tour/$tourId/participants');
      final headers = getHeaders();
      print('ApiService fetchParticipants: GET $uri, headers: $headers');
      final response = await _client.get(uri, headers: headers);
      print('ApiService fetchParticipants response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('ApiService fetchParticipants: Parsed data type: ${data.runtimeType}, data: $data');
        if (data is Map<String, dynamic>) {
          final participants = data['participants'];
          print('ApiService fetchParticipants: Participants type: ${participants.runtimeType}, participants: $participants');
          if (participants is List) {
            return participants.cast<Map<String, dynamic>>();
          } else {
            throw Exception('Invalid response format: participants is not a list, found ${participants.runtimeType}');
          }
        } else {
          throw Exception('Invalid response format: expected Map<String, dynamic>, found ${data.runtimeType}');
        }
      }
      throw Exception('Failed to fetch participants: ${response.statusCode} - ${response.body}');
    } catch (e) {
      print('ApiService fetchParticipants error: $e');
      throw Exception('Failed to fetch participants: $e');
    }
  }

  Future<String?> fetchFCMToken(int nguoiDungId) async {
    final userInfo = await getCurrentUserInfo();
    if (userInfo == null || userInfo['token'] == null) {
      return null;
    }
    final response = await http.get(
      Uri.parse('http://10.0.2.2:5000/api/fcm-token/$nguoiDungId'),
      headers: {'Authorization': 'Bearer ${userInfo['token']}'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['fcm_token'] as String?;
    }
    return null;
  }

  void dispose() {
    _client.close();
  }
}