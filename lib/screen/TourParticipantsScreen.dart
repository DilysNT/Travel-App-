import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../main.dart';
import '../service/api_service.dart';

class TourParticipantsScreen extends StatefulWidget {
  final int tourId;
  final FcmNotificationService fcmNotificationService;

  const TourParticipantsScreen({
    super.key,
    required this.tourId,
    required this.fcmNotificationService,
  });

  @override
  State<TourParticipantsScreen> createState() => _TourParticipantsScreenState();
}

class _TourParticipantsScreenState extends State<TourParticipantsScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _participants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchParticipants();
  }

  Future<void> _fetchParticipants() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final participants = await _apiService.fetchParticipants(widget.tourId);
      setState(() {
        _participants = participants;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi tải danh sách khách: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _sendCheckInRequest(Map<String, dynamic> participant) async {
    try {
      final datTourId = participant['dat_tour_id']?.toString();
      final nguoiDungId = participant['user']?['nguoi_dung_id'] as int?;
      if (datTourId == null || nguoiDungId == null) {
        throw Exception('Thiếu thông tin đặt tour hoặc người dùng');
      }

      final response = await _apiService.createCheckInRequest(
        datTourId: datTourId,
        tourId: widget.tourId,
        nguoiDungId: nguoiDungId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gửi yêu cầu điểm danh thành công đến ${participant['user']?['ho_ten'] ?? 'Khách hàng'}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, stackTrace) {
      print('Error sending check-in request: $e, stackTrace: $stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi gửi yêu cầu điểm danh: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Danh sách khách tour ${widget.tourId}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _participants.length,
              itemBuilder: (context, index) {
                final participant = _participants[index];
                final checkInStatus = participant['check_in_status']
                        ?['trang_thai'] ??
                    'ChuaDiemDanh';
                return ListTile(
                  title: Text(participant['user']?['ho_ten'] ?? 'Khách hàng'),
                  subtitle: Text('Trạng thái: $checkInStatus'),
                  trailing: checkInStatus == 'CoMat'
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : ElevatedButton(
                          onPressed: () => _sendCheckInRequest(participant),
                          child: const Text('Gửi yêu cầu điểm danh'),
                        ),
                );
              },
            ),
    );
  }
}
