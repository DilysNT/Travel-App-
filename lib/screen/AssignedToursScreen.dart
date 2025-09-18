import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../main.dart';
import '../model/media.dart';
import '../model/tour.dart';
import '../service/api_service.dart';
import '../service/listtour.dart';
import 'ChatScreen.dart';
import 'LoginScreens.dart';
import 'NotificationsScreen.dart';
import 'RegisterScreen.dart';
import 'TourParticipantsScreen.dart';
import 'TourSheduleScreen.dart';

class AssignedToursScreen extends StatefulWidget {
  const AssignedToursScreen({super.key});

  @override
  State<AssignedToursScreen> createState() => _AssignedToursScreenState();
}

class _AssignedToursScreenState extends State<AssignedToursScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppBloc>().state;
    print('AssignedToursScreen initState: ${state.runtimeType}');
    int? userId;
    if (state is AuthAuthenticated) {
      userId = state.userId;
      print('Using userId from AuthAuthenticated: $userId');
    } else if (state is TourAssignmentsLoaded) {
      userId = state.userId;
      print('Using userId from TourAssignmentsLoaded: $userId');
    } else {
      final apiService = context.read<ApiService>();
      final authInfo = apiService.getCurrentUserInfoSync();
      if (authInfo != null && authInfo['userId'] != null) {
        userId = authInfo['userId'] as int?;
        print('Using userId from ApiService: $userId');
      }
    }
    // Gọi lại FetchTourAssignmentsEvent khi chuyển tab "Hồ sơ" (index 4)
    if (userId != null && (_currentIndex == 4 || state is! TourAssignmentsLoaded)) {
      context.read<AppBloc>().add(FetchTourAssignmentsEvent(userId));
    }
  }

  Future<List<Map<String, dynamic>>> _fetchAssignedNotifications(Tour tour) async {
    try {
      List<Map<String, dynamic>> notifications = [];
      final now = DateTime.now();
      final notificationWindow = now.add(const Duration(days: 30));

      final tourDetails = await TourRepository().fetchTourDetails(tour.tourId);
      if (!mounted) return [];

      final destinations = (tourDetails['destinations'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

      final departureDate = tour.ngayKhoiHanh?.isNotEmpty == true
          ? tour.ngayKhoiHanh!.first.ngayKhoiHanh
          : now;

      for (var dest in destinations) {
        final day = dest['day'] is int && dest['day'] > 0 ? dest['day'] as int : 1;
        final time = dest['time']?.toString() ?? '08:00';
        final location = dest['location']?.toString() ?? 'Không xác định';

        if (time.isNotEmpty && time.contains(':')) {
          final timeParts = time.padLeft(5, '0').split(':');
          final hours = int.tryParse(timeParts[0]) ?? 8;
          final minutes = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;

          final scheduleDateTime = departureDate.add(Duration(
            days: day - 1,
            hours: hours,
            minutes: minutes,
          ));

          if (scheduleDateTime.isAfter(now) && scheduleDateTime.isBefore(notificationWindow)) {
            notifications.add({
              'tieu_de': 'Đi đến $location',
              'ngay': DateFormat('dd/MM/yyyy').format(scheduleDateTime),
              'gio': time,
            });
          }
        }
      }

      notifications.sort((a, b) {
        final dateA = DateFormat('dd/MM/yyyy HH:mm').parse('${a['ngay']} ${a['gio']}');
        final dateB = DateFormat('dd/MM/yyyy HH:mm').parse('${b['ngay']} ${b['gio']}');
        return dateA.compareTo(dateB);
      });

      if (mounted) {
        print('Fetched notifications for tour ${tour.tourId}: $notifications');
      }
      return notifications;
    } catch (e) {
      if (mounted) {
        print('Error fetching notifications for tour ${tour.tourId}: $e');
      }
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _fetchItineraryForTour(int tourId, DateTime departureDate) async {
    try {
      final tourDetails = await TourRepository().fetchTourDetails(tourId);
      if (!mounted) return [];

      final destinations = (tourDetails['destinations'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

      List<Map<String, dynamic>> itinerary = [];
      for (var dest in destinations) {
        final day = dest['day'] is int && dest['day'] > 0 ? dest['day'] as int : 1;
        final time = dest['time']?.toString() ?? '08:00';
        final location = dest['location']?.toString() ?? 'Không xác định';

        itinerary.add({
          'ngay': day,
          'tieu_de': 'Đi đến $location',
          'gio': time,
        });
      }

      return itinerary;
    } catch (e) {
      if (mounted) {
        print('Error fetching itinerary for tour $tourId: $e');
      }
      return [];
    }
  }

  Future<void> _showTourSelectionDialog(List<Tour> tours, {bool forChat = false}) async {
    if (tours.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có tour nào được phân công.')),
      );
      return;
    }

    final selectedTour = await showDialog<Tour>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(forChat ? 'Chọn Tour để Chat' : 'Chọn Tour'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: tours.length,
              itemBuilder: (context, index) {
                final tour = tours[index];
                final dateFormat = DateFormat('dd/MM/yyyy');
                final departureDate = tour.ngayKhoiHanh?.isNotEmpty == true
                    ? dateFormat.format(tour.ngayKhoiHanh!.first.ngayKhoiHanh)
                    : 'Không xác định';
                return ListTile(
                  title: Text(tour.tenTour ?? 'Không xác định'),
                  subtitle: Text('Ngày khởi hành: $departureDate'),
                  onTap: () => Navigator.pop(context, tour),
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

    if (selectedTour != null && mounted) {
      if (forChat) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(tourId: selectedTour.tourId),
          ),
        );
      } else {
        try {
          final notifications = await _fetchAssignedNotifications(selectedTour);
          final itinerary = await _fetchItineraryForTour(
            selectedTour.tourId,
            selectedTour.ngayKhoiHanh?.isNotEmpty == true
                ? selectedTour.ngayKhoiHanh!.first.ngayKhoiHanh
                : DateTime.now(),
          );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NotificationsScreen(
                notifications: notifications,
                itinerary: itinerary,
                tourStartDate: selectedTour.ngayKhoiHanh?.isNotEmpty == true
                    ? selectedTour.ngayKhoiHanh!.first.ngayKhoiHanh
                    : null,
                tourId: selectedTour.tourId,
              ),
            ),
          );
        } catch (e) {
          if (mounted) {
            print('Error navigating to NotificationsScreen: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Không thể mở màn hình thông báo: $e')),
            );
          }
        }
      }
    }
  }

  Widget _buildCurrentToursScreen() {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        print('Bloc state in CurrentTours: ${state.runtimeType}, Assignments: ${(state is TourAssignmentsLoaded) ? state.assignments : 'N/A'}');
        if (state is TourAssignmentsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TourAssignmentsLoaded) {
          final tours = (state.assignments['dang_dien_ra'] as List<dynamic>?)?.map((item) {
            try {
              final tourData = Map<String, dynamic>.from(item['tour'] as Map<String, dynamic>);
              if (item['ngay_khoi_hanh'] != null) {
                tourData['ngay_khoi_hanh'] = [item['ngay_khoi_hanh']];
              } else {
                print('Warning: ngay_khoi_hanh is null for tour ${item['tour']['ten_tour']}');
                tourData['ngay_khoi_hanh'] = [];
              }
              final tour = Tour.fromJson(tourData);
              print('Parsed tour: ${tour.tenTour}, Departure: ${tour.ngayKhoiHanh?.first?.ngayKhoiHanh}');
              return tour;
            } catch (e) {
              print('Error parsing tour ${item['tour']['ten_tour']}: $e');
              return null;
            }
          }).where((tour) => tour != null).cast<Tour>().toList() ??
              [];
          print('Current tours count: ${tours.length}, Tours: $tours');
          return Scaffold(
            backgroundColor: Colors.lightBlue,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Text(
                          'Tour Đang Diễn Ra',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined, size: 30, color: Colors.white),
                          onPressed: () => _showTourSelectionDialog(tours),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: tours.isEmpty
                          ? const Center(child: Text('Không có tour đang diễn ra.', style: TextStyle(fontSize: 16)))
                          : ListView.builder(
                        key: const ValueKey('current_tour_list'),
                        padding: const EdgeInsets.all(16),
                        itemCount: tours.length,
                        itemBuilder: (context, index) {
                          final tour = tours[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TourScheduleScreen(tour: tour),
                                ),
                              );
                            },
                            child: AssignedTourCard(tour: tour),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is TourAssignmentsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    int userId = 9;
                    final currentState = context.read<AppBloc>().state;
                    if (currentState is AuthAuthenticated) {
                      userId = currentState.userId;
                    }
                    context.read<AppBloc>().add(FetchTourAssignmentsEvent(userId));
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        } else if (state is AuthUnauthenticated) {
          return const Center(child: Text('Vui lòng đăng nhập để xem tour được phân công.'));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildFutureToursScreen() {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        print('Bloc state in FutureTours: ${state.runtimeType}, Assignments: ${(state is TourAssignmentsLoaded) ? state.assignments : 'N/A'}');
        if (state is TourAssignmentsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TourAssignmentsLoaded) {
          final tours = (state.assignments['sap_toi'] as List<dynamic>?)?.map((item) {
            try {
              final tourData = Map<String, dynamic>.from(item['tour'] as Map<String, dynamic>);
              if (item['ngay_khoi_hanh'] != null) {
                tourData['ngay_khoi_hanh'] = [item['ngay_khoi_hanh']];
              } else {
                print('Warning: ngay_khoi_hanh is null for tour ${item['tour']['ten_tour']}');
                tourData['ngay_khoi_hanh'] = [];
              }
              final tour = Tour.fromJson(tourData);
              print('Parsed tour: ${tour.tenTour}, Departure: ${tour.ngayKhoiHanh?.first?.ngayKhoiHanh}');
              return tour;
            } catch (e) {
              print('Error parsing tour ${item['tour']['ten_tour']}: $e');
              return null;
            }
          }).where((tour) => tour != null).cast<Tour>().toList() ??
              [];
          print('Future tours count: ${tours.length}, Tours: $tours');
          return Scaffold(
            backgroundColor: Colors.lightBlue,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Text(
                          'Tour Sắp Tới',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined, size: 30, color: Colors.white),
                          onPressed: () => _showTourSelectionDialog(tours),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: tours.isEmpty
                          ? const Center(child: Text('Không có tour sắp tới.', style: TextStyle(fontSize: 16)))
                          : ListView.builder(
                        key: const ValueKey('future_tour_list'),
                        padding: const EdgeInsets.all(16),
                        itemCount: tours.length,
                        itemBuilder: (context, index) {
                          final tour = tours[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TourScheduleScreen(tour: tour),
                                ),
                              );
                            },
                            child: AssignedTourCard(tour: tour),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is TourAssignmentsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    int userId = 9;
                    final currentState = context.read<AppBloc>().state;
                    if (currentState is AuthAuthenticated) {
                      userId = currentState.userId;
                    }
                    context.read<AppBloc>().add(FetchTourAssignmentsEvent(userId));
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        } else if (state is AuthUnauthenticated) {
          return const Center(child: Text('Vui lòng đăng nhập để xem tour được phân công.'));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildPastToursScreen() {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        print('Bloc state in PastTours: ${state.runtimeType}, Assignments: ${(state is TourAssignmentsLoaded) ? state.assignments : 'N/A'}');
        if (state is TourAssignmentsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TourAssignmentsLoaded) {
          final tours = (state.assignments['da_huong_dan'] as List<dynamic>?)?.map((item) {
            try {
              final tourData = Map<String, dynamic>.from(item['tour'] as Map<String, dynamic>);
              if (item['ngay_khoi_hanh'] != null) {
                tourData['ngay_khoi_hanh'] = [item['ngay_khoi_hanh']];
              } else {
                print('Warning: ngay_khoi_hanh is null for tour ${item['tour']['ten_tour']}');
                tourData['ngay_khoi_hanh'] = [];
              }
              final tour = Tour.fromJson(tourData);
              print('Parsed tour: ${tour.tenTour}, Departure: ${tour.ngayKhoiHanh?.first?.ngayKhoiHanh}');
              return tour;
            } catch (e) {
              print('Error parsing tour ${item['tour']['ten_tour']}: $e');
              return null;
            }
          }).where((tour) => tour != null).cast<Tour>().toList() ??
              [];
          print('Past tours count: ${tours.length}, Tours: $tours');
          return Scaffold(
            backgroundColor: Colors.lightBlue,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Text(
                          'Tour Đã Hoàn Thành',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined, size: 30, color: Colors.white),
                          onPressed: () => _showTourSelectionDialog(tours),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: tours.isEmpty
                          ? const Center(child: Text('Không có tour đã hoàn thành.', style: TextStyle(fontSize: 16)))
                          : ListView.builder(
                        key: const ValueKey('past_tour_list'),
                        padding: const EdgeInsets.all(16),
                        itemCount: tours.length,
                        itemBuilder: (context, index) {
                          final tour = tours[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TourScheduleScreen(tour: tour),
                                ),
                              );
                            },
                            child: AssignedTourCard(tour: tour),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is TourAssignmentsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    int userId = 9;
                    final currentState = context.read<AppBloc>().state;
                    if (currentState is AuthAuthenticated) {
                      userId = currentState.userId;
                    }
                    context.read<AppBloc>().add(FetchTourAssignmentsEvent(userId));
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        } else if (state is AuthUnauthenticated) {
          return const Center(child: Text('Vui lòng đăng nhập để xem tour được phân công.'));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildChatScreen() {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        print('Bloc state in ChatScreen: ${state.runtimeType}');
        if (state is TourAssignmentsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TourAssignmentsLoaded) {
          final tours = [
            ...(state.assignments['dang_dien_ra'] as List<dynamic>?) ?? [],
            ...(state.assignments['sap_toi'] as List<dynamic>?) ?? [],
            ...(state.assignments['da_huong_dan'] as List<dynamic>?) ?? [],
          ].map((item) {
            try {
              final tourData = Map<String, dynamic>.from(item['tour'] as Map<String, dynamic>);
              if (item['ngay_khoi_hanh'] != null) {
                tourData['ngay_khoi_hanh'] = [item['ngay_khoi_hanh']];
              } else {
                tourData['ngay_khoi_hanh'] = [];
              }
              return Tour.fromJson(tourData);
            } catch (e) {
              print('Error parsing tour for chat: $e');
              return null;
            }
          }).where((tour) => tour != null).cast<Tour>().toList();

          return Scaffold(
            body: SafeArea(
              child: Center(
                child: ElevatedButton(
                  onPressed: () => _showTourSelectionDialog(tours, forChat: true),
                  child: const Text('Chọn Tour để Chat'),
                ),
              ),
            ),
          );
        } else if (state is TourAssignmentsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    int userId = 9;
                    final currentState = context.read<AppBloc>().state;
                    if (currentState is AuthAuthenticated) {
                      userId = currentState.userId;
                    }
                    context.read<AppBloc>().add(FetchTourAssignmentsEvent(userId));
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        } else if (state is AuthUnauthenticated) {
          return const Center(child: Text('Vui lòng đăng nhập để xem chat.'));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildProfileScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Hồ sơ',
          style: GoogleFonts.notoSans(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
        automaticallyImplyLeading: false,
      ),
      body: BlocConsumer<AppBloc, AppState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
        builder: (context, state) {
          print('ProfileScreen builder state: ${state.runtimeType}');
          String ten_dang_nhap = 'Không xác định';
          String ho_ten = 'Không xác định';
          String email = 'Không xác định';
          String so_dien_thoai = 'Không xác định';
          String vai_tro = 'Không xác định';
          int? userId;
          bool isAuthenticated = false;

          if (state is AuthAuthenticated) {
            ten_dang_nhap = state.ten_dang_nhap ?? 'Không xác định';
            ho_ten = state.ho_ten ?? 'Không xác định';
            email = state.email ?? 'Không xác định';
            so_dien_thoai = state.so_dien_thoai ?? 'Không xác định';
            vai_tro = state.vai_tro ?? 'Không xác định';
            userId = state.userId;
            isAuthenticated = true;
            print('AuthAuthenticated: userId=$userId, ho_ten=$ho_ten');
          } else if (state is TourAssignmentsLoaded) {
            ten_dang_nhap = state.ten_dang_nhap ?? 'Không xác định';
            ho_ten = state.ho_ten ?? 'Không xác định';
            email = state.email ?? 'Không xác định';
            so_dien_thoai = state.so_dien_thoai ?? 'Không xác định';
            vai_tro = state.vai_tro ?? 'Không xác định';
            userId = state.userId;
            isAuthenticated = userId != null;
            print('TourAssignmentsLoaded: userId=$userId, ho_ten=$ho_ten');
          }

          if (!isAuthenticated || userId == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 50, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Không thể tải thông tin người dùng',
                    style: GoogleFonts.notoSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vui lòng thử lại hoặc đăng nhập lại',
                    style: GoogleFonts.notoSans(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final apiService = context.read<ApiService>();
                      final authInfo = apiService.getCurrentUserInfoSync();
                      int? retryUserId = authInfo != null ? authInfo['userId'] as int? : null;
                      if (retryUserId != null) {
                        context.read<AppBloc>().add(FetchTourAssignmentsEvent(retryUserId));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Tải lại',
                      style: GoogleFonts.notoSans(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<AppBloc>().add(LogoutEvent());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Đăng nhập lại',
                      style: GoogleFonts.notoSans(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blueAccent,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  ho_ten,
                  style: GoogleFonts.notoSans(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  vai_tro,
                  style: GoogleFonts.notoSans(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                _buildInfoCard(
                  icon: Icons.person_outline,
                  label: 'Tên đăng nhập',
                  value: ten_dang_nhap,
                ),
                const SizedBox(height: 8),
                _buildInfoCard(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: email,
                ),
                const SizedBox(height: 8),
                _buildInfoCard(
                  icon: Icons.phone_outlined,
                  label: 'Số điện thoại',
                  value: so_dien_thoai,
                ),
                const SizedBox(height: 8),
                _buildInfoCard(
                  icon: Icons.person,
                  label: 'ID Người dùng',
                  value: userId?.toString() ?? 'Không xác định',
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    context.read<AppBloc>().add(LogoutEvent());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Đăng xuất',
                    style: GoogleFonts.notoSans(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({required IconData icon, required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.notoSans(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.notoSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      },
      child: Scaffold(
        body: BlocBuilder<AppBloc, AppState>(
          builder: (context, state) {
            final pages = [
              _buildCurrentToursScreen(),
              _buildFutureToursScreen(),
              _buildPastToursScreen(),
              _buildChatScreen(),
              _buildProfileScreen(),
            ];
            return pages[_currentIndex];
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (index) {
            print('Điều hướng đến chỉ mục: $index, State: ${context.read<AppBloc>().state.runtimeType}');
            setState(() {
              _currentIndex = index;
            });
            context.read<AppBloc>().add(ChangePageEvent(index));
          },
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          backgroundColor: Colors.white,
          elevation: 8,
          items: [
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.play_circle_outline,
                isSelected: _currentIndex == 0,
                label: 'Tour Đang Diễn Ra',
              ),
              activeIcon: _buildNavItem(
                icon: Icons.play_circle_filled,
                isSelected: true,
                label: 'Tour Đang Diễn Ra',
              ),
              label: 'Tour Đang Diễn Ra',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.event_outlined,
                isSelected: _currentIndex == 1,
                label: 'Tour Sắp Tới',
              ),
              activeIcon: _buildNavItem(
                icon: Icons.event,
                isSelected: true,
                label: 'Tour Sắp Tới',
              ),
              label: 'Tour Sắp Tới',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.check_circle_outline,
                isSelected: _currentIndex == 2,
                label: 'Tour Đã Hoàn Thành',
              ),
              activeIcon: _buildNavItem(
                icon: Icons.check_circle,
                isSelected: true,
                label: 'Tour Đã Hoàn Thành',
              ),
              label: 'Tour Đã Hoàn Thành',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.group,
                isSelected: _currentIndex == 3,
                label: 'Group Chat',
              ),
              activeIcon: _buildNavItem(
                icon: Icons.group,
                isSelected: true,
                label: 'Group Chat',
              ),
              label: 'Group Chat',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.person_outline,
                isSelected: _currentIndex == 4,
                label: 'Hồ Sơ',
              ),
              activeIcon: _buildNavItem(
                icon: Icons.person,
                isSelected: true,
                label: 'Hồ Sơ',
              ),
              label: 'Hồ Sơ',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required bool isSelected,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: isSelected ? Border.all(color: Colors.blue, width: 1.5) : null,
      ),
      child: Transform.scale(
        scale: isSelected ? 1.2 : 1.0,
        child: Icon(
          icon,
          size: 24,
          color: isSelected ? Colors.blue : Colors.grey,
        ),
      ),
    );
  }
}

class ChatScreenWidget extends StatelessWidget {
  final int tourId;

  const ChatScreenWidget({required this.tourId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextEditingController _controller = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tourId > 0) {
        context.read<AppBloc>().add(FetchChatGroupEvent(tourId));
      } else {
        print('Invalid tourId ($tourId) for chat group, skipping fetch');
      }
    });

    return BlocProvider.value(
      value: context.read<AppBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<AppBloc, AppState>(
            builder: (context, state) {
              if (state is ChatLoaded) {
                return Text(state.chatGroup.groupName);
              }
              return Text('Nhóm chat Tour $tourId');
            },
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<AppBloc, AppState>(
                builder: (context, state) {
                  if (state is ChatLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ChatLoaded) {
                    return ListView.builder(
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final message = state.messages[index];
                        final isCurrentUser = message.senderId ==
                            (state is AuthAuthenticated ? (state as AuthAuthenticated).userId : null);
                        final sender = state.chatGroup.members.firstWhere(
                              (m) => m['nguoi_dung_id'] == message.senderId,
                          orElse: () => {'ho_ten': 'Unknown'},
                        );
                        return ListTile(
                          title: Text(
                            message.content,
                            style: TextStyle(
                              color: message.isNotification ? Colors.blue : Colors.black,
                              fontWeight: message.isNotification ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            'Từ: ${sender['ho_ten']} - ${message.thoiGianGui}',
                          ),
                          trailing: isCurrentUser ? const Icon(Icons.person) : null,
                        );
                      },
                    );
                  } else if (state is ChatError) {
                    return Center(child: Text('Lỗi: ${state.message}'));
                  }
                  return const Center(child: Text('Chưa có tin nhắn'));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(hintText: 'Nhập tin nhắn...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final bloc = context.read<AppBloc>();
                      if (bloc.state is ChatLoaded && tourId > 0) {
                        final groupId = (bloc.state as ChatLoaded).chatGroup.groupId;
                        bloc.add(SendMessageEvent(
                          groupId: groupId,
                          content: _controller.text,
                          isNotification: false,
                          tourId: tourId,
                        ));
                        _controller.clear();
                      }
                    },
                  ),
                  BlocBuilder<AppBloc, AppState>(
                    builder: (context, state) {
                      if (state is AuthAuthenticated && state.vai_tro == 'HuongDanVien' && tourId > 0) {
                        final bloc = context.read<AppBloc>();
                        if (bloc.state is ChatLoaded) {
                          final groupId = (bloc.state as ChatLoaded).chatGroup.groupId;
                          return IconButton(
                            icon: const Icon(Icons.notification_add),
                            onPressed: () {
                              bloc.add(SendMessageEvent(
                                groupId: groupId,
                                content: _controller.text,
                                isNotification: true,
                                tourId: tourId,
                              ));
                              _controller.clear();
                            },
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AssignedTourCard extends StatelessWidget {
  final Tour tour;
  final TourRepository tourRepository = TourRepository();

  AssignedTourCard({super.key, required this.tour});

  @override
  Widget build(BuildContext context) {
    print('Tour ID: ${tour.tourId}, Gia: ${tour.gia}');

    const baseUrl = 'http://10.0.2.2:5000';
    const defaultImageUrl = '$baseUrl/Uploads/default.jpg';

    final dateFormat = DateFormat('dd/MM/yyyy');
    final departureDate = tour.ngayKhoiHanh?.isNotEmpty == true
        ? dateFormat.format(tour.ngayKhoiHanh!.first.ngayKhoiHanh)
        : 'Chưa xác định';

    // Lấy phan_cong_id từ state (giả định từ assignments trong AppBloc)
    int? phanCongId;
    final state = context.read<AppBloc>().state;
    if (state is TourAssignmentsLoaded) {
      final assignments = state.assignments;
      final allAssignments = [
        ...?assignments['dang_dien_ra'],
        ...?assignments['sap_toi'],
        ...?assignments['da_huong_dan'],
      ];
      final assignment = allAssignments.firstWhere(
            (item) => (item['tour'] as Map<String, dynamic>)['tour_id'] == tour.tourId,
        orElse: () => null,
      );
      if (assignment != null) {
        phanCongId = assignment['phan_cong_id'] as int?;
      }
    }

    Future<void> updateTourStatus(String status) async {
      if (phanCongId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể xác định ID phân công.')),
        );
        return;
      }

      // Kiểm tra điều kiện trước khi cập nhật
      final now = DateTime.now().toUtc();
      final tourStartDate = tour.ngayKhoiHanh?.isNotEmpty == true
          ? tour.ngayKhoiHanh!.first.ngayKhoiHanh.toUtc()
          : null;
      if (status == 'HoanThanh' && tourStartDate != null && tourStartDate.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể đánh dấu hoàn thành cho tour chưa khởi hành.')),
        );
        return;
      }

      try {
        final token = (state is AuthAuthenticated)
            ? state.token
            : (state is TourAssignmentsLoaded) ? state.token : null;
        if (token == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không có token xác thực.')),
          );
          return;
        }

        final response = await http.put(
          Uri.parse('http://10.0.2.2:5000/api/phan-cong-tour/$phanCongId/trang-thai'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'trang_thai': status}),
        );

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Cập nhật trạng thái thành công: $status')),
          );
          // Refresh data
          final userId = (state is AuthAuthenticated) ? state.userId : 9;
          context.read<AppBloc>().add(FetchTourAssignmentsEvent(userId));
        } else {
          throw Exception('Failed to update status: ${response.statusCode} - ${response.body}');
        }
      } catch (e) {
        print('Error updating tour status: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi cập nhật trạng thái: $e')),
        );
      }
    }

    return FutureBuilder<List<MediaTour>>(
      future: tourRepository.fetchMediaByTourId(tour.tourId),
      builder: (context, snapshot) {
        String imageUrl = defaultImageUrl;
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData &&
            snapshot.data!.isNotEmpty) {
          imageUrl = '$baseUrl${snapshot.data!.first.urlMedia}';
          print('Selected image URL: $imageUrl');
        } else if (snapshot.hasError) {
          print('Error fetching media for tour ${tour.tourId}: ${snapshot.error}');
        }

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 160,
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) {
                    print('Error loading image for $imageUrl: $error');
                    return Image.asset(
                      'assets/images/default.jpg',
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        print('Error loading asset image: $error');
                        return Container(
                          height: 160,
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            tour.tenTour ?? 'Không xác định',
                            style: GoogleFonts.notoSans(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade600,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            departureDate,
                            style: GoogleFonts.notoSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            tour.diemDen ?? 'Không xác định',
                            style: GoogleFonts.notoSans(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                              .format(tour.gia ?? 0),
                          style: GoogleFonts.notoSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.people, color: Colors.blueAccent, size: 28),
                              tooltip: 'Danh sách người tham gia',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TourParticipantsScreen(
                                      tourId: tour.tourId,
                                      fcmNotificationService: Provider.of<FcmNotificationService>(context, listen: false),
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.schedule, color: Colors.blueAccent, size: 28),
                              tooltip: 'Xem lịch trình',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TourScheduleScreen(tour: tour),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Thêm button Nhận Tour/Đã hoàn thành
                    if (phanCongId != null)
                      BlocBuilder<AppBloc, AppState>(
                        builder: (context, state) {
                          String currentStatus = 'ChuaNhan'; // Giả định ban đầu
                          if (state is TourAssignmentsLoaded) {
                            final assignment = state.assignments['dang_dien_ra']
                                ?.firstWhere((item) => (item['tour'] as Map<String, dynamic>)['tour_id'] == tour.tourId,
                                orElse: () => null) ??
                                state.assignments['sap_toi']
                                    ?.firstWhere((item) => (item['tour'] as Map<String, dynamic>)['tour_id'] == tour.tourId,
                                    orElse: () => null) ??
                                state.assignments['da_huong_dan']
                                    ?.firstWhere((item) => (item['tour'] as Map<String, dynamic>)['tour_id'] == tour.tourId,
                                    orElse: () => null);
                            if (assignment != null) {
                              currentStatus = assignment['trang_thai'] as String? ?? 'ChuaNhan';
                            }
                          }

                          return ElevatedButton(
                            onPressed: currentStatus == 'ChuaNhan'
                                ? () => updateTourStatus('DaNhan')
                                : currentStatus == 'DaNhan'
                                ? () => updateTourStatus('HoanThanh')
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: currentStatus == 'ChuaNhan'
                                  ? Colors.blueAccent
                                  : currentStatus == 'DaNhan'
                                  ? Colors.green
                                  : Colors.grey,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              currentStatus == 'ChuaNhan'
                                  ? 'Nhận Tour'
                                  : currentStatus == 'DaNhan'
                                  ? 'Đã hoàn thành'
                                  : 'Đã hoàn tất',
                              style: GoogleFonts.notoSans(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}