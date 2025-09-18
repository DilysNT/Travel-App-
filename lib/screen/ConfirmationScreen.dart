import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../model/dat_tour.dart';
import '../model/dat_tour_extended.dart';
import '../model/tour.dart';
import 'HomeScreen.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String tourName;
  final String bookingDate;
  final double totalPrice;
  final List<Map<String, String>> participants;
  final int bookingId;
  final String transactionId;
  final String bankCode;
  final String payDate;
  final String? departureLocation;
  final String? startDate;
  final String? endDate;
  final double? tourPrice;
  final Tour? tour;

  const BookingConfirmationScreen({
    Key? key,
    required this.tourName,
    required this.bookingDate,
    required this.totalPrice,
    required this.participants,
    required this.bookingId,
    required this.transactionId,
    required this.bankCode,
    required this.payDate,
    this.departureLocation,
    this.startDate,
    this.endDate,
    this.tourPrice,
    this.tour,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tour != null) {
// Parse bookingDate and startDate
        DateTime parsedBookingDate;
        try {
          parsedBookingDate = DateFormat('dd/MM/yyyy').parse(bookingDate);
        } catch (e) {
          parsedBookingDate = DateTime.now();
        }

        DateTime parsedStartDate;
        try {
          parsedStartDate = DateFormat('dd/MM/yyyy').parse(startDate ??
              _formatDate(DateTime.now().add(const Duration(days: 7))));
        } catch (e) {
          parsedStartDate = DateTime.now().add(const Duration(days: 7));
        }

// Create DatTour
        final datTour = DatTour(
          datTourId: bookingId,
          nguoiDungId: _getCurrentUserId(context),
          tourId: tour!.tourId,
          ngayDat: parsedBookingDate,
          ngayKhoiHanh: parsedStartDate,
          soLuongNguoiLon: participants.length,
          soLuongTreEm: 0,
          tongTien: totalPrice,
          trangThaiDon: 'DaXacNhan',
          trangThaiThanhToan: 'DaThanhToan',
          thoiGianTao: DateTime.now(),
          thoiGianCapNhat: null,
          nguoiCapNhat: null,
        );

// Create DatTourExtended
        final datTourExtended = DatTourExtended(
          datTour: datTour,
          tourInfo: tour!,
          participants: participants,
          transactionId: transactionId,
          bankCode: bankCode,
          payDate: payDate,
          totalPrice: totalPrice,
          status: 'completed',
        );

        context.read<AppBloc>().add(AddDatTourEvent(
              datTour: datTour,
              tourInfo: tour!,
              participants: participants,
              transactionId: transactionId,
              bankCode: bankCode,
              payDate: payDate,
              totalPrice: totalPrice,
            ));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chi tiết đặt tour',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade700,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 800),
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: value,
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 80,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Đặt tour thành công!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, double value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.confirmation_number,
                                  color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              const Text(
                                'Thông tin đặt tour',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _infoRow('Tên tour', tourName),
                          _infoRow('Mã đặt tour', bookingId.toString()),
                          _infoRow('Thời gian đặt', bookingDate),
                          _infoRow(
                              'Nơi khởi hành', departureLocation ?? 'Hà Nội'),
                          _infoRow(
                              'Ngày bắt đầu',
                              startDate ??
                                  _formatDate(DateTime.now()
                                      .add(const Duration(days: 7)))),
                          _infoRow(
                              'Ngày kết thúc',
                              endDate ??
                                  _formatDate(DateTime.now()
                                      .add(const Duration(days: 10)))),
                          _infoRow(
                              'Tổng tiền',
                              NumberFormat.currency(
                                      locale: 'vi_VN', symbol: '₫')
                                  .format(totalPrice)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  builder: (context, double value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.payment, color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              const Text(
                                'Thông tin thanh toán',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _infoRow('Phương thức thanh toán', 'VNPay'),
                          _infoRow('Mã giao dịch', transactionId),
                          _infoRow('Ngân hàng', bankCode),
                          _infoRow('Thời gian thanh toán', payDate),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, double value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.people, color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              const Text(
                                'Danh sách người tham gia',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: participants.length,
                            itemBuilder: (context, index) {
                              final participant = participants[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.blue.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Người tham gia ${index + 1}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    _infoRow(
                                        'Họ tên', participant['name'] ?? 'N/A'),
                                    _infoRow(
                                        'SĐT', participant['phone'] ?? 'N/A'),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, double value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 30 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const HomeScreen()),
                              (route) => false,
                            );
                          },
                          icon: const Icon(Icons.home, color: Colors.white),
                          label: const Text(
                            'VỀ TRANG CHỦ',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD2691E),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: Colors.black.withOpacity(0.2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context
                                .read<AppBloc>()
                                .add(const ChangePageEvent(3));
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const HomeScreen()),
                              (route) => false,
                            );
                          },
                          icon: const Icon(Icons.list_alt, color: Colors.white),
                          label: const Text(
                            'XEM DANH SÁCH ĐẶT TOUR',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: Colors.black.withOpacity(0.2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _getCurrentUserId(BuildContext context) {
    final state = context.read<AppBloc>().state;
    if (state is AuthAuthenticated) {
      return state.userId;
    }
    return 0;
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
