import '../model/booking.dart';
import 'ConfirmationScreen.dart';
import 'package:do_an/screen/vn_pay_webview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../model/tour.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_state.dart';
import 'vnpay_payment.dart';

class BookingScreen extends StatefulWidget {
  final Tour tour;
  final DateTime? selectedDepartureDate;

  const BookingScreen({
    Key? key,
    required this.tour,
    this.selectedDepartureDate,
  }) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int adultCount = 1;
  int childCount = 0;
  List<Map<String, TextEditingController>> participantControllers = [
    {'name': TextEditingController(), 'phone': TextEditingController()}
  ];
  DepartureDate? _selectedDepartureDate;

  @override
  void initState() {
    super.initState();
    // Initialize _selectedDepartureDate based on widget.selectedDepartureDate
    if (widget.selectedDepartureDate != null &&
        widget.tour.ngayKhoiHanh != null &&
        widget.tour.ngayKhoiHanh!.isNotEmpty) {
      // Find matching DepartureDate
      for (var date in widget.tour.ngayKhoiHanh!) {
        if (date.ngayKhoiHanh == widget.selectedDepartureDate) {
          _selectedDepartureDate = date;
          break;
        }
      }
      // If no match found, default to first date
      _selectedDepartureDate ??= widget.tour.ngayKhoiHanh!.first;
    } else if (widget.tour.ngayKhoiHanh != null &&
        widget.tour.ngayKhoiHanh!.isNotEmpty) {
      // Default to first date if no selectedDepartureDate provided
      _selectedDepartureDate = widget.tour.ngayKhoiHanh!.first;
    } else {
      // No dates available
      _selectedDepartureDate = null;
    }
    _updateParticipantCount(adultCount);
  }

  @override
  void dispose() {
    for (var controllerMap in participantControllers) {
      controllerMap['name']?.dispose();
      controllerMap['phone']?.dispose();
    }
    super.dispose();
  }

  void _updateParticipantCount(int newCount) {
    setState(() {
      if (newCount > participantControllers.length) {
        participantControllers.addAll(
          List.generate(
            newCount - participantControllers.length,
                (_) => {
              'name': TextEditingController(),
              'phone': TextEditingController()
            },
          ),
        );
      } else if (newCount < participantControllers.length) {
        for (var i = participantControllers.length - 1; i >= newCount; i--) {
          participantControllers[i]['name']?.dispose();
          participantControllers[i]['phone']?.dispose();
          participantControllers.removeAt(i);
        }
      }
      adultCount = newCount;
    });
  }

  bool _isFormValid() {
    return _selectedDepartureDate != null &&
        participantControllers.every((controller) =>
        (controller['name']?.text.trim().isNotEmpty ?? false) &&
            (controller['phone']?.text.trim().isNotEmpty ?? false));
  }

  Future<void> _createBooking(BuildContext context) async {
    if (!_isFormValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
            Text('Vui lòng chọn ngày khởi hành và điền đầy đủ thông tin')),
      );
      return;
    }

    // Get user info from AppBloc, but allow booking without login
    final state = context.read<AppBloc>().state;
    int userId = 0;
    String username = 'Khách hàng';
    String userEmail = '';

    if (state is AuthAuthenticated) {
      userId = state.userId;
      username =
      (state.ten_dang_nhap.isNotEmpty) ? state.ten_dang_nhap : 'Khách hàng';
      userEmail = state.email ?? '';
    }

    final tour = widget.tour;
    final totalPrice = (tour.gia ?? 0.0) * (adultCount + childCount * 0.5);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

    final tourDate = dateFormat.format(_selectedDepartureDate!.ngayKhoiHanh);
    final endDate = tour.ngayKetThuc != null
        ? dateFormat.format(tour.ngayKetThuc!)
        : dateFormat.format(
        _selectedDepartureDate!.ngayKhoiHanh.add(const Duration(days: 3)));

    final bookingDate = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    final participants = participantControllers
        .map((c) => {
      'name': c['name']?.text.trim() ?? '',
      'phone': c['phone']?.text.trim() ?? '',
    })
        .where((participant) =>
    (participant['name']?.isNotEmpty ?? false) &&
        (participant['phone']?.isNotEmpty ?? false))
        .toList();

    print('Formatted tourDate: $tourDate');
    print('Participants: $participants');

    try {
      final result = await VNPayPayment.initiateBookingAndPayment(
        context: context,
        nguoiDungId: userId,
        tourId: tour.tourId ?? 0,
        ngayKhoiHanh: tourDate,
        soLuongAdult: adultCount,
        soLuongChild: childCount,
        participants: participants,
        tourName: tour.tenTour ?? 'Unknown Tour',
        price: tour.gia ?? 0.0,
        userEmail: userEmail,
        paymentMethod: 'VNPay',
        username: username,
        diemDen: tour.diemDen ?? '',
        ngayKetThuc: endDate,
      );

      print('VNPayPayment result: $result');

      if (result != null && result['status'] == 'success') {
        print('Payment initiated successfully');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Lỗi khi khởi tạo thanh toán: ${result?['message'] ?? 'Unknown error'}')),
        );
      }
    } catch (e) {
      print('Error in _createBooking: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi đặt tour: $e')),
      );
    }
  }

  void _showDepartureDatePicker() {
    if (widget.tour.ngayKhoiHanh == null || widget.tour.ngayKhoiHanh!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có ngày khởi hành nào')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Chọn ngày khởi hành'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.tour.ngayKhoiHanh!.length,
              itemBuilder: (context, index) {
                final date = widget.tour.ngayKhoiHanh![index];
                final formattedDate =
                DateFormat('dd/MM/yyyy').format(date.ngayKhoiHanh);
                return ListTile(
                  title: Text(formattedDate),
                  onTap: () {
                    setState(() {
                      _selectedDepartureDate = date;
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tour = widget.tour;
    final dateFormat = DateFormat('dd/MM/yyyy');

    final departureDate = _selectedDepartureDate != null
        ? dateFormat.format(_selectedDepartureDate!.ngayKhoiHanh)
        : 'Chưa xác định';
    final endDate = tour.ngayKetThuc != null
        ? dateFormat.format(tour.ngayKetThuc!)
        : 'Chưa xác định';
    final totalPrice = (tour.gia ?? 0.0) * (adultCount + childCount * 0.5);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tour.tenTour ?? 'Tour',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue.shade700,
        leading: const BackButton(color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Thông tin chi tiết tour'),
            _infoRow('Địa điểm', tour.diemDen ?? 'Chưa xác định'),
            GestureDetector(
              onTap: _showDepartureDatePicker,
              child: _infoRow(
                'Ngày khởi hành',
                departureDate,
                trailing: const Icon(Icons.calendar_today,
                    size: 16, color: Colors.grey),
              ),
            ),
            _infoRow('Ngày kết thúc', endDate),
            _infoRow('Giá mỗi người',
                '${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(tour.gia ?? 0)}'),
            const SizedBox(height: 16),
            _infoRow('Thời gian đặt',
                DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())),
            const SizedBox(height: 16),
            _sectionTitle('Số lượng khách'),
            _travelerSelector(
                'Người lớn', adultCount, (val) => _updateParticipantCount(val)),
            _travelerSelector('Trẻ em', childCount,
                    (val) => setState(() => childCount = val)),
            const SizedBox(height: 16),
            _sectionTitle('Thông tin người tham gia'),
            Expanded(
              child: ListView.builder(
                itemCount: participantControllers.length,
                itemBuilder: (context, index) => _participantForm(index),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tổng số tiền:',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(totalPrice)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isFormValid() ? Colors.blue : Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isFormValid() ? () => _createBooking(context) : null,
                child: const Text(
                  'Đặt ngay',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _infoRow(String label, String value,
      {Widget? trailing, bool isDescription = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 15, color: Colors.black),
          ),
          Flexible(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: isDescription ? 14 : 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _travelerSelector(
      String label, int count, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 24),
                  onPressed: count > (label == 'Trẻ em' ? 0 : 1)
                      ? () => onChanged(count - 1)
                      : null,
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$count',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 24),
                  onPressed: () => onChanged(count + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _participantForm(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Người tham gia ${index + 1}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: participantControllers[index]['name']!,
              decoration: const InputDecoration(
                labelText: 'Họ và tên',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: participantControllers[index]['phone']!,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại di động',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
}