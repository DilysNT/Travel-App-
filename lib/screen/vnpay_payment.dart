import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:intl/intl.dart';
import '../model/tour.dart';
import 'BookingScreen.dart';
import 'vn_pay_webview.dart';
import 'ConfirmationScreen.dart';

class VNPayPayment {
  static Future<Map<String, dynamic>> initiateBookingAndPayment({
    required BuildContext context,
    required int nguoiDungId,
    required int tourId,
    required String ngayKhoiHanh,
    required int soLuongAdult,
    required int soLuongChild,
    required List<Map<String, dynamic>> participants,
    required String? tourName,
    required double price,
    required String userEmail,
    required String paymentMethod,
    String? username,
    String? diemDen,
    String? ngayKetThuc,
    Tour? tour, // Made optional to fix parameter error
  }) async {
    try {
      final totalPrice = price * (soLuongAdult + soLuongChild * 0.5);
      final bookingDate = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

      // Convert participants to List<Map<String, String>>
      final List<Map<String, String>> participantsList = participants.map((participant) {
        return {
          'name': participant['name']?.toString() ?? '',
          'phone': participant['phone']?.toString() ?? '',
        };
      }).toList();

      // Prepare payload
      final payload = {
        'nguoi_dung_id': nguoiDungId,
        'tour_id': tourId,
        'ngay_khoi_hanh': ngayKhoiHanh,
        'so_luong_nguoi_lon': soLuongAdult,
        'so_luong_tre_em': soLuongChild,
        'phuong_thuc': paymentMethod,
      };

      print('Booking payload: ${jsonEncode(payload)}');

      final response = await http.post(
        Uri.parse('http://10.0.2.2:5000/api/bookings'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      print('Booking response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final bookingId = data['booking']['dat_tour_id'];
        final paymentUrl = data['paymentUrl'];

        if (paymentUrl != null) {
          // Navigate to VnPayWebView
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VnPayWebView(
                paymentUrl: paymentUrl,
                tourName: tourName ?? 'Unknown Tour',
                bookingDate: bookingDate,
                totalPrice: totalPrice,
                participants: participantsList,
                bookingId: bookingId,
              ),
            ),
          );

          // Handle the result returned from VnPayWebView
          if (result != null && result is Map) {
            switch (result['status']) {
              case 'success':
              // Navigate to ConfirmationScreen
                await Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookingConfirmationScreen(
                      tourName: tourName ?? 'Unknown Tour',
                      bookingDate: bookingDate,
                      totalPrice: totalPrice,
                      participants: participantsList,
                      bookingId: bookingId,
                      transactionId: result['transactionId'] ?? 'N/A',
                      bankCode: result['bankCode'] ?? 'N/A',
                      payDate: result['payDate'] ?? bookingDate,
                    ),
                  ),
                );
                return {'status': 'success', 'bookingId': bookingId};

              case 'fail':
              // Handle retry navigation
                if (tour != null) {
                  await Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingScreen(tour: tour),
                    ),
                  );
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Thanh toán thất bại, vui lòng thử lại'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 3),
                  ),
                );
                return {'status': 'fail'};

              case 'cancel':
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã hủy thanh toán'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 3),
                  ),
                );
                return {'status': 'cancel'};
            }
          }

          return {'status': 'success', 'bookingId': bookingId};
        } else {
          throw Exception('No payment URL returned. Response: ${response.body}');
        }
      } else {
        throw Exception('Failed to create booking: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
      return {'status': 'fail'};
    }
  }
}