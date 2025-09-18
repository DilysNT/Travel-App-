import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../model/media.dart';
import '../model/tour.dart';
import '../service/listtour.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_state.dart';
import 'BookingScreen.dart';
import 'LoginScreens.dart';
import 'TourSheduleScreen.dart';

class DestinationScreen extends StatefulWidget {
  final Tour tour;

  const DestinationScreen({super.key, required this.tour});

  @override
  State<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> {
  int _currentImage = 0;
  List<MediaTour> _mediaList = [];
  bool _isLoading = true;
  final TourRepository _tourRepository = TourRepository();
  final CarouselSliderController _carouselController = CarouselSliderController();
  DateTime? _selectedDepartureDate;

  @override
  void initState() {
    super.initState();
    if (widget.tour.ngayKhoiHanh != null && widget.tour.ngayKhoiHanh!.isNotEmpty) {
      _selectedDepartureDate = widget.tour.ngayKhoiHanh!.first.ngayKhoiHanh;
    }
    _fetchMedia();
  }

  Future<void> _fetchMedia() async {
    try {
      final media = await _tourRepository.fetchMediaByTourId(widget.tour.tourId);
      setState(() {
        _mediaList = media;
        _isLoading = false;
      });
      print('Image URLs for tour ${widget.tour.tourId}: ${media.map((m) => m.urlMedia).toList()}');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error fetching media: $e');
    }
  }

  void _handleBooking(BuildContext context) {
    final state = context.read<AppBloc>().state;
    print("Current AppBloc state: $state");

    if (state is AuthAuthenticated) {
      print("User ID: ${state.userId}");
      if (state.userId != 0) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingScreen(
              tour: widget.tour,
              selectedDepartureDate: _selectedDepartureDate, // Pass selected date
            ),
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: const [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 8),
                Text('Yêu cầu đăng nhập'),
              ],
            ),
            content: const Text(
              'Bạn cần đăng nhập để tiếp tục đặt tour.\nBạn có muốn chuyển đến trang đăng nhập không?',
              textAlign: TextAlign.justify,
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: const Text('Đăng nhập'),
              ),
            ],
          ),
        );
      }
    }
  }

  Widget _buildInfoColumn(String label, String value, String unit, {Color? valueColor, double? valueFontSize}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.notoSans(fontSize: 12, color: Colors.grey),
        ),
        RichText(
          text: TextSpan(
            text: value,
            style: GoogleFonts.notoSans(
              fontSize: valueFontSize ?? 16,
              color: valueColor ?? Colors.black,
              fontWeight: FontWeight.bold,
            ),
            children: [
              TextSpan(
                text: unit,
                style: GoogleFonts.notoSans(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDepartureDateDropdown() {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final departureDates = widget.tour.ngayKhoiHanh ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ngày khởi hành',
          style: GoogleFonts.notoSans(fontSize: 12, color: Colors.grey),
        ),
        departureDates.isNotEmpty
            ? SizedBox(
          width: double.infinity, // Explicit width constraint
          child: DropdownButton<DateTime>(
            value: _selectedDepartureDate,
            isExpanded: true,
            hint: const Text('Chọn ngày khởi hành'),
            items: departureDates.map((DepartureDate date) {
              return DropdownMenuItem<DateTime>(
                value: date.ngayKhoiHanh,
                child: Text(dateFormat.format(date.ngayKhoiHanh)),
              );
            }).toList(),
            onChanged: (DateTime? newValue) {
              setState(() {
                _selectedDepartureDate = newValue;
                print('Selected departure date: ${dateFormat.format(newValue!)}');
              });
            },
            style: GoogleFonts.notoSans(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            dropdownColor: Colors.white,
            underline: Container(
              height: 1,
              color: Colors.grey,
            ),
          ),
        )
            : Text(
          'Chưa xác định',
          style: GoogleFonts.notoSans(
            fontSize: 16,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tour = widget.tour;
    final dateFormat = DateFormat('dd/MM/yyyy');
    final endDate = tour.ngayKetThuc != null ? dateFormat.format(tour.ngayKetThuc!) : 'Chưa xác định';
    final status = (tour.soLuongConTrong ?? 0) > 0 ? 'Còn chỗ' : 'Hết chỗ';
    final slotsLeft = tour.soLuongConTrong?.toString() ?? 'N/A';

    final imageList = _mediaList.isNotEmpty
        ? _mediaList.map((media) => 'http://10.0.2.2:5000${media.urlMedia}').toList()
        : [tour.image != null ? 'http://10.0.2.2:5000${tour.image}' : 'assets/images/hinh1.jpg'];

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Stack(
            children: [
              CarouselSlider(
                carouselController: _carouselController,
                options: CarouselOptions(
                  height: 350,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: imageList.length > 1,
                  onPageChanged: (index, reason) {
                    setState(() {
                      _currentImage = index;
                      print('Carousel moved to index: $_currentImage');
                    });
                  },
                ),
                items: imageList.map((imageUrl) {
                  print('Loading image: $imageUrl');
                  return imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) {
                      print('Network image load error for $imageUrl: $error');
                      return Image.asset(
                        'assets/images/hinh1.jpg',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          print('Placeholder image load error: $error');
                          return const Icon(Icons.broken_image, size: 100, color: Colors.grey);
                        },
                      );
                    },
                  )
                      : Image.asset(
                    imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      print('Asset image load error for $imageUrl: $error');
                      return const Icon(Icons.broken_image, size: 100, color: Colors.grey);
                    },
                  );
                }).toList(),
              ),
              Positioned(
                top: 40,
                left: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.white70,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              if (imageList.length > 1 && _currentImage > 0)
                Positioned(
                  top: 150,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white70,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios, size: 24),
                      onPressed: () {
                        setState(() {
                          _currentImage--;
                          _carouselController.animateToPage(_currentImage,
                              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                          print('Moving to left, new index: $_currentImage');
                        });
                      },
                    ),
                  ),
                ),
              if (imageList.length > 1 && _currentImage < imageList.length - 1)
                Positioned(
                  top: 150,
                  right: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white70,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 24),
                      onPressed: () {
                        setState(() {
                          _currentImage++;
                          _carouselController.animateToPage(_currentImage,
                              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                          print('Moving to right, new index: $_currentImage');
                        });
                      },
                    ),
                  ),
                ),
              if (imageList.length > 1)
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: imageList.asMap().entries.map((entry) {
                      return Container(
                        width: 8.0,
                        height: 8.0,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentImage == entry.key ? Colors.orange : Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tour.tenTour,
                            style: GoogleFonts.notoSans(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Icon(Icons.bookmark, color: Colors.orange),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          tour.diemDen,
                          style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Điểm khởi hành:',
                          style: GoogleFonts.notoSans(
                            fontSize: 14,
                            color: Colors.black45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tour.diemKhoiHanh.isNotEmpty ? tour.diemKhoiHanh : 'Chưa xác định',
                          style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: _buildDepartureDateDropdown()),
                        Expanded(child: _buildInfoColumn("Ngày kết thúc", endDate, "")),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildInfoColumn(
                          "Trạng thái",
                          status,
                          "",
                          valueColor: (tour.soLuongConTrong ?? 0) > 0 ? Colors.green : Colors.red,
                        ),
                        _buildInfoColumn("Số lượng còn trống", slotsLeft, " chỗ"),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Mô tả",
                      style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tour.moTa,
                      style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Giá tiền",
                      style: GoogleFonts.notoSans(
                        fontSize: 14,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        text: "${NumberFormat("#,##0", "vi_VN").format(tour.gia)}₫",
                        style: GoogleFonts.notoSans(
                          fontSize: 24,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: " /người",
                            style: GoogleFonts.notoSans(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _handleBooking(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Đặt ngay",
                              style: GoogleFonts.notoSans(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TourScheduleScreen(tour: widget.tour),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.blue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          foregroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          "Xem lịch trình",
                          style: GoogleFonts.notoSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}