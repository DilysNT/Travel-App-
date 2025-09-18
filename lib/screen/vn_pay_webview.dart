// File: lib/vn_pay_webview.dart
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'ConfirmationScreen.dart';
import 'HomeScreen.dart';

class VnPayWebView extends StatefulWidget {
  final String paymentUrl;
  final String returnUrl;
  final String tourName;
  final String bookingDate;
  final double totalPrice;
  final List<Map<String, String>> participants;
  final int bookingId;
  final String? departureLocation;
  final String? startDate;
  final String? endDate;
  final double? tourPrice;

  const VnPayWebView({
    Key? key,
    required this.paymentUrl,
    this.returnUrl = 'http://10.0.2.2:5000/api/vnpay/return',
    required this.tourName,
    required this.bookingDate,
    required this.totalPrice,
    required this.participants,
    required this.bookingId,
    this.departureLocation,
    this.startDate,
    this.endDate,
    this.tourPrice,
  }) : super(key: key);

  @override
  _VnPayWebViewState createState() => _VnPayWebViewState();
}

class _VnPayWebViewState extends State<VnPayWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  // Thông tin thanh toán
  String _transactionId = 'N/A';
  String _bankCode = 'N/A';
  String _payDate = '';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() => _isLoading = true);
            print('Started loading: $url');
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
            print('Finished loading: $url');

            // Kiểm tra URL có chứa kết quả thanh toán không
            if (url.contains('/api/vnpay/payment-result') || url.contains('/api/vnpay/return')) {
              _handlePaymentResult(url);
            }
          },
          onWebResourceError: (WebResourceError error) {
            setState(() => _isLoading = false);
            print('Web error: ${error.description}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi tải trang: ${error.description}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
            Future.delayed(const Duration(seconds: 1), () {
              Navigator.pop(context, {'status': 'fail'});
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            print('Navigation request: ${request.url}');

            // Xử lý URL scheme từ backend HTML
            if (request.url.startsWith('myapp://close-webview')) {
              Navigator.pop(context, {'status': 'cancel'});
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(widget.paymentUrl),
        headers: {
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          'User-Agent':
          'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.120 Mobile Safari/537.36',
        },
      );
  }

  void _handlePaymentResult(String url) {
    try {
      final uri = Uri.parse(url);
      final responseCode = uri.queryParameters['vnp_ResponseCode'];
      final transactionId = uri.queryParameters['vnp_TransactionNo'];
      final bankTranNo = uri.queryParameters['vnp_BankTranNo'];
      final bankCode = uri.queryParameters['vnp_BankCode'];
      final payDate = uri.queryParameters['vnp_PayDate'];
      final amount = uri.queryParameters['vnp_Amount'];
      final orderId = uri.queryParameters['vnp_TxnRef'];

      print('Payment result - Response Code: $responseCode');
      print('Transaction ID: $transactionId');
      print('Bank Code: $bankCode');
      print('Pay Date: $payDate');

      if (responseCode == '00') {
        // Thanh toán thành công
        // Lưu thông tin thanh toán
        _transactionId = bankTranNo ?? transactionId ?? 'N/A';
        _bankCode = bankCode ?? 'N/A';
        _payDate = payDate ?? DateFormat('yyyyMMddHHmmss').format(DateTime.now());

        // Chuyển hướng trực tiếp đến BookingConfirmationScreen
        _navigateToConfirmation();
      } else {
        // Thanh toán thất bại
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pop(context, {'status': 'fail'});
        });
      }
    } catch (e) {
      print('Error parsing payment result: $e');
      Navigator.pop(context, {'status': 'fail'});
    }
  }

  // Chuyển đến trang xem kết quả đặt tour
  void _navigateToConfirmation() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => BookingConfirmationScreen(
          tourName: widget.tourName,
          bookingDate: widget.bookingDate,
          totalPrice: widget.totalPrice,
          participants: widget.participants,
          bookingId: widget.bookingId,
          transactionId: _transactionId,
          bankCode: _bankCode,
          payDate: _formatPaymentTime(_payDate),
          departureLocation: widget.departureLocation,
          startDate: widget.startDate,
          endDate: widget.endDate,
          tourPrice: widget.tourPrice,
        ),
      ),
    );
  }

  String _formatPaymentTime(String payDate) {
    try {
      if (payDate.isEmpty) {
        return DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
      }

      // Nếu payDate đã được format sẵn từ backend
      if (payDate.contains('/') && payDate.contains(':')) {
        return payDate;
      }

      // VNPay format: yyyyMMddHHmmss
      if (payDate.length == 14) {
        final year = int.parse(payDate.substring(0, 4));
        final month = int.parse(payDate.substring(4, 6));
        final day = int.parse(payDate.substring(6, 8));
        final hour = int.parse(payDate.substring(8, 10));
        final minute = int.parse(payDate.substring(10, 12));
        final second = int.parse(payDate.substring(12, 14));

        final dateTime = DateTime(year, month, day, hour, minute, second);
        return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
      }
    } catch (e) {
      print('Error parsing payDate: $e');
    }

    return DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, {'status': 'cancel'});
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Thanh toán VNPay',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.blue.shade700,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context, {'status': 'cancel'});
            },
          ),
          elevation: 0,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: Colors.blue,
                  strokeWidth: 4,
                ),
              ),
          ],
        ),
      ),
    );
  }
}