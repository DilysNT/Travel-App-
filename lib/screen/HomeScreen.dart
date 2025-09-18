import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../model/dat_tour_extended.dart';
import '../model/tour.dart';
import '../model/media.dart';
import '../service/api_service.dart';
import '../service/listtour.dart';
import 'ChatScreen.dart';
import 'DestinationScreen.dart';
import 'LoginScreens.dart';
import 'UserNotificationsScreen.dart';
import 'SearchScreen.dart';
import 'RegisterScreen.dart';
import 'intro_screen.dart';
import 'TourSheduleScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      const HomeContentScreen(),
      const BookTourScreen(),
      const SearchScreen(showBottomNav: false),
      const FavoriteScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listener: (context, state) {
        if (state is BookingFormState &&
            state.isSubmit &&
            state.error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đặt tour thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is BookingFormState && state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is AuthInitial) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const IntroScreen()),
          );
        }
      },
      child: Scaffold(
        body: BlocBuilder<AppBloc, AppState>(
          builder: (context, state) {
            int currentIndex = 0;
            if (state is NavigateToHomeState) {
              currentIndex = state.pageIndex;
            } else if (state is AuthAuthenticated) {
              currentIndex = state.pageIndex;
            } else if (state is BookingFormState) {
              currentIndex = state.pageIndex;
            }
            print('Hiển thị trang: $currentIndex');
            return IndexedStack(
              key: ValueKey(currentIndex),
              index: currentIndex,
              children: pages,
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<AppBloc, AppState>(
          builder: (context, state) {
            int currentIndex = 0;
            if (state is NavigateToHomeState) {
              currentIndex = state.pageIndex;
            } else if (state is AuthAuthenticated) {
              currentIndex = state.pageIndex;
            } else if (state is BookingFormState) {
              currentIndex = state.pageIndex;
            }
            return BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: currentIndex,
              onTap: (index) {
                print('Điều hướng đến chỉ mục: $index');
                if (index == 1) {
                  print('Kích hoạt LoadDatToursEvent');
                  context.read<AppBloc>().add(LoadDatToursEvent());
                }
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
                    icon: Icons.home_outlined,
                    isSelected: currentIndex == 0,
                    label: 'Trang chủ',
                  ),
                  activeIcon: _buildNavItem(
                    icon: Icons.home,
                    isSelected: true,
                    label: 'Trang chủ',
                  ),
                  label: 'Trang chủ',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavItem(
                    icon: Icons.calendar_today_outlined,
                    isSelected: currentIndex == 1,
                    label: 'Đặt tour',
                  ),
                  activeIcon: _buildNavItem(
                    icon: Icons.calendar_today,
                    isSelected: true,
                    label: 'Đặt tour',
                  ),
                  label: 'Đặt tour',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavItem(
                    icon: Icons.search,
                    isSelected: currentIndex == 2,
                    label: 'Tìm kiếm',
                  ),
                  activeIcon: _buildNavItem(
                    icon: Icons.search_sharp,
                    isSelected: true,
                    label: 'Tìm kiếm',
                  ),
                  label: 'Tìm kiếm',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavItem(
                    icon: Icons.favorite_border,
                    isSelected: currentIndex == 3,
                    label: 'Yêu thích',
                  ),
                  activeIcon: _buildNavItem(
                    icon: Icons.favorite,
                    isSelected: true,
                    label: 'Yêu thích',
                  ),
                  label: 'Yêu thích',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavItem(
                    icon: Icons.person_outline,
                    isSelected: currentIndex == 4,
                    label: 'Cá nhân',
                  ),
                  activeIcon: _buildNavItem(
                    icon: Icons.person,
                    isSelected: true,
                    label: 'Cá nhân',
                  ),
                  label: 'Cá nhân',
                ),
              ],
            );
          },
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
      child: SizedBox(
        width: 48, // Explicit width
        height: 36, // Explicit height
        child: Center(
          child: Transform.scale(
            scale: isSelected ? 1.2 : 1.0,
            child: Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.blue : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

class HomeContentScreen extends StatefulWidget {
  const HomeContentScreen({Key? key}) : super(key: key);

  @override
  State<HomeContentScreen> createState() => _HomeContentScreenState();
}

class _HomeContentScreenState extends State<HomeContentScreen> {
  List<Tour> destinations = [];
  bool isLoading = true;
  final TourRepository _tourRepository = TourRepository();
  late final Future<List<Tour>> _toursFuture;

  final List<Map<String, dynamic>> trendingDestinations = [
    {
      'name': 'HaNoi',
      'image':
          'https://images.unsplash.com/photo-1509023464722-18d996393ca8?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
      'isBookmarked': false,
    },
    {
      'name': 'HoChiMinh',
      'image':
          'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
      'isBookmarked': true,
    },
    {
      'name': 'Hà Giang',
      'image':
          'https://images.unsplash.com/photo-1544551763-46a013bb70d5?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
      'isBookmarked': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _toursFuture = _fetchDestinations();
    print('Đã khởi tạo _toursFuture');
  }

  Future<List<Tour>> _fetchDestinations() async {
    try {
      final tours = await _tourRepository.fetchTours();
      print('Các tour đã tải về: $tours');
      return tours.where((tour) => (tour.soLuongToiDa ?? 0) > 0).toList();
    } catch (e) {
      print('Lỗi khi tải các điểm đến: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không thể tải danh sách tour: $e'),
            action: SnackBarAction(
              label: 'Thử lại',
              onPressed: () {
                setState(() {
                  _toursFuture = _fetchDestinations();
                });
              },
            ),
          ),
        );
      }
      return [];
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height, // Ensure bounded height
          child: FutureBuilder<List<Tour>>(
            future: _toursFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'Không có tour nào khả dụng',
                    style:
                        GoogleFonts.notoSans(fontSize: 16, color: Colors.grey),
                  ),
                );
              }
              destinations = snapshot.data!;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BlocBuilder<AppBloc, AppState>(
                                builder: (context, state) {
                                  String username = 'Người dùng';
                                  if (state is AuthAuthenticated &&
                                      state.ten_dang_nhap.isNotEmpty) {
                                    username = state.ten_dang_nhap;
                                  }
                                  return Text(
                                    'Hey $username,',
                                    style: GoogleFonts.notoSans(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w400,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Bạn muốn đi đâu?',
                                style: GoogleFonts.notoSans(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          BlocBuilder<AppBloc, AppState>(
                            builder: (context, state) {
                              print(
                                  'HomeContentScreen state: ${state.runtimeType}');
                              List<DatTourExtended> datTours = [];
                              if (state is NavigateToHomeState) {
                                datTours =
                                    (state as NavigateToHomeState).datTours;
                              } else if (state is AuthAuthenticated) {
                                datTours =
                                    (state as AuthAuthenticated).datTours;
                              } else if (state is BookingFormState) {
                                datTours = (state as BookingFormState).datTours;
                              } else if (state is ChatLoaded) {
                                datTours = (state as ChatLoaded).datTours;
                              } else if (state is TourAssignmentsLoading) {
                                datTours =
                                    (state as TourAssignmentsLoading).datTours;
                              } else if (state is TourAssignmentsLoaded) {
                                datTours =
                                    (state as TourAssignmentsLoaded).datTours;
                              } else if (state is TourAssignmentsError) {
                                datTours =
                                    (state as TourAssignmentsError).datTours;
                              } else if (state is DatTourDetailLoading) {
                                datTours =
                                    (state as DatTourDetailLoading).datTours;
                              } else if (state is DatTourDetailLoaded) {
                                datTours =
                                    (state as DatTourDetailLoaded).datTours;
                              } else if (state is DatTourDetailError) {
                                datTours =
                                    (state as DatTourDetailError).datTours;
                              } else {
                                print(
                                    'State ${state.runtimeType} không có datTours');
                              }
                              return FutureBuilder<List<dynamic>>(
                                future: ApiService().fetchNotifications(
                                    ApiService().getCurrentUserInfoSync()?[
                                            'userId'] ??
                                        0),
                                builder: (context, snapshot) {
                                  int unreadCount = 0;
                                  if (snapshot.hasData) {
                                    unreadCount = snapshot.data!
                                        .where((notif) =>
                                            notif['trang_thai'] == 'ChuaDoc')
                                        .length;
                                  }
                                  return GestureDetector(
                                    onTap: () {
                                      print(
                                          'Navigating to UserNotificationsScreen');
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              UserNotificationsScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.05),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        children: [
                                          Icon(
                                            unreadCount > 0
                                                ? Icons.notifications_active
                                                : Icons.notifications_outlined,
                                            color: unreadCount > 0
                                                ? Colors.blueAccent
                                                : Colors.grey[700],
                                            size: 24,
                                          ),
                                          if (unreadCount > 0)
                                            Positioned(
                                              right: 0,
                                              top: 0,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(2),
                                                decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                constraints:
                                                    const BoxConstraints(
                                                  minWidth: 16,
                                                  minHeight: 16,
                                                ),
                                                child: Text(
                                                  '$unreadCount',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: GestureDetector(
                        onTap: () {
                          context.read<AppBloc>().add(const ChangePageEvent(2));
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search,
                                  color: Colors.grey[400], size: 20),
                              const SizedBox(width: 12),
                              Text(
                                'Tìm kiếm',
                                style: GoogleFonts.notoSans(
                                  color: Colors.grey[400],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Trending Destinations
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Điểm Đến Thịnh hành',
                            style: GoogleFonts.notoSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Xem tất cả',
                            style: GoogleFonts.notoSans(
                              fontSize: 14,
                              color: Colors.blue[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: trendingDestinations.length,
                        itemBuilder: (context, index) {
                          final destination = trendingDestinations[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: TrendingDestinationCard(
                              name: destination['name'],
                              imageUrl: destination['image'],
                              isBookmarked: destination['isBookmarked'],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Popular Destinations
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tour Phổ Biến',
                            style: GoogleFonts.notoSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Xem tất cả',
                            style: GoogleFonts.notoSans(
                              fontSize: 14,
                              color: Colors.blue[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        itemCount:
                            destinations.length > 6 ? 6 : destinations.length,
                        itemBuilder: (context, index) {
                          final tour = destinations[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DestinationScreen(tour: tour),
                                ),
                              );
                            },
                            child: PopularDestinationCard(tour: tour),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 100), // Bottom padding for scroll
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class TrendingDestinationCard extends StatelessWidget {
  final String name;
  final String imageUrl;
  final bool isBookmarked;

  const TrendingDestinationCard({
    Key? key,
    required this.name,
    required this.imageUrl,
    required this.isBookmarked,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: 120,
              height: 140,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 120,
                height: 140,
                color: Colors.grey[300],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) {
                print('Lỗi tải hình ảnh mạng cho $imageUrl: $error');
                return Container(
                  width: 120,
                  height: 140,
                  color: Colors.grey[300],
                  child: Icon(
                    Icons.landscape,
                    size: 40,
                    color: Colors.grey[500],
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.star,
                size: 16,
                color: Colors.orange[600],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Text(
              name,
              style: GoogleFonts.notoSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PopularDestinationCard extends StatelessWidget {
  final Tour tour;

  const PopularDestinationCard({Key? key, required this.tour})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        List<Tour> favorites = [];
        if (state is NavigateToHomeState) {
          favorites = state.favorites;
        } else if (state is AuthAuthenticated) {
          favorites = state.favorites;
        } else if (state is BookingFormState) {
          favorites = state.favorites;
        }
        bool isFavorite = favorites.any((t) => t.tourId == tour.tourId);

        final imageUrl = tour.image != null && tour.image!.isNotEmpty
            ? 'http://10.0.2.2:5000/${tour.image!.startsWith('/') ? tour.image!.substring(1) : tour.image}'
            : null;

        final dateFormat = DateFormat('dd/MM/yyyy');
        final departureDate = tour.ngayKhoiHanh?.isNotEmpty == true
            ? dateFormat.format(tour.ngayKhoiHanh!.first.ngayKhoiHanh)
            : 'Chưa xác định';

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: double.infinity,
                          height: double.infinity,
                          color: Colors.grey[300],
                          child:
                              const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) {
                          print('Network image load error for $url: $error');
                          return Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.broken_image,
                              size: 60,
                              color: Colors.grey[500],
                            ),
                          );
                        },
                      )
                    : Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.broken_image,
                          size: 60,
                          color: Colors.grey[500],
                        ),
                      ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () {
                    if (isFavorite) {
                      context.read<AppBloc>().add(RemoveFavoriteEvent(tour));
                    } else {
                      context.read<AppBloc>().add(AddFavoriteEvent(tour));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: isFavorite ? Colors.red : Colors.grey[600],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tour.tenTour ?? 'Không xác định',
                      style: GoogleFonts.notoSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            tour.diemDen ?? 'Không xác định',
                            style: GoogleFonts.notoSans(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          departureDate,
                          style: GoogleFonts.notoSans(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Text(
                          'Giá: ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(tour.gia ?? 0)}',
                            style: GoogleFonts.notoSans(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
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

class BookTourScreen extends StatelessWidget {
  const BookTourScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tourRepository = TourRepository();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Đặt tour',
          style: GoogleFonts.notoSans(fontSize: 24, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: BlocConsumer<AppBloc, AppState>(
        listener: (context, state) {
          if (state is DatTourDetailLoaded) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TourDetailScreen(
                  datTourExtended: state.datTourDetail,
                ),
              ),
            );
          } else if (state is DatTourDetailError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is BookingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lỗi tải tour đã đặt: ${state.message}')),
            );
          }
        },
        builder: (context, state) {
          print('BookTourScreen state: ${state.runtimeType}');
          if (state is BookingLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is BookingError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Colors.red[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Lỗi tải tour đã đặt',
                    style: GoogleFonts.notoSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: GoogleFonts.notoSans(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<AppBloc>().add(LoadDatToursEvent());
                    },
                    child: const Text('Thử lại'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          List<DatTourExtended> datTours = [];
          String? userRole;
          if (state is NavigateToHomeState) {
            datTours = (state as NavigateToHomeState).datTours;
          } else if (state is AuthAuthenticated) {
            datTours = (state as AuthAuthenticated).datTours;
            userRole = (state as AuthAuthenticated).vai_tro;
          } else if (state is ChatLoaded) {
            datTours = (state as ChatLoaded).datTours;
          } else if (state is TourAssignmentsLoading) {
            datTours = (state as TourAssignmentsLoading).datTours;
          } else if (state is TourAssignmentsLoaded) {
            datTours = (state as TourAssignmentsLoaded).datTours;
          } else if (state is TourAssignmentsError) {
            datTours = (state as TourAssignmentsError).datTours;
          } else if (state is DatTourDetailLoading) {
            datTours = (state as DatTourDetailLoading).datTours;
          } else if (state is DatTourDetailLoaded) {
            datTours = (state as DatTourDetailLoaded).datTours;
          } else if (state is DatTourDetailError) {
            datTours = (state as DatTourDetailError).datTours;
          } else {
            print('State ${state.runtimeType} không có datTours');
          }
          if (datTours.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có chuyến tham quan nào được đặt',
                    style: GoogleFonts.notoSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hãy khám phá và đặt chuyến tham quan yêu thích của bạn!',
                    style: GoogleFonts.notoSans(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<AppBloc>().add(const ChangePageEvent(0));
                    },
                    icon: const Icon(Icons.explore, color: Colors.white),
                    label: const Text(
                      'Khám phá tour',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue.shade50, Colors.white],
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade600, Colors.blue.shade800],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.confirmation_number,
                        label: 'Tổng tour',
                        value: datTours.length.toString(),
                      ),
                      // Chỉ hiển thị thống kê trạng thái nếu là HuongDanVien
                      if (userRole == 'HuongDanVien') ...[
                        Container(
                          height: 40,
                          width: 1,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        _buildStatItem(
                          icon: Icons.check_circle,
                          label: 'Hoàn thành',
                          value: datTours
                              .where(
                                  (t) => t.datTour.trangThaiDon == 'completed')
                              .length
                              .toString(),
                        ),
                        Container(
                          height: 40,
                          width: 1,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        _buildStatItem(
                          icon: Icons.schedule,
                          label: 'Đang chờ',
                          value: datTours
                              .where((t) => t.datTour.trangThaiDon == 'pending')
                              .length
                              .toString(),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: state is DatTourDetailLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: datTours.length,
                          itemBuilder: (context, index) {
                            final datTourExtended = datTours[index];
                            return GestureDetector(
                              onTap: () {
                                context.read<AppBloc>().add(
                                  LoadDatTourDetailEvent(datTourExtended.datTour.datTourId.toString()),
                                );
                              },
                              child: BookedTourCard(
                                datTourExtended: datTourExtended,
                                tourRepository: tourRepository,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class BookedTourCard extends StatelessWidget {
  final DatTourExtended datTourExtended;
  final TourRepository tourRepository;

  const BookedTourCard({
    super.key,
    required this.datTourExtended,
    required this.tourRepository,
  });

  @override
  Widget build(BuildContext context) {
    final tour = datTourExtended.tourInfo;
    final dateFormat = DateFormat('dd/MM/yyyy');
    final departureDate = datTourExtended.startDate != null
        ? datTourExtended.startDate!
        : (tour.ngayKhoiHanh?.isNotEmpty == true
            ? dateFormat.format(tour.ngayKhoiHanh!.first.ngayKhoiHanh)
            : 'Chưa xác định');
    final endDate = datTourExtended.endDate != null
        ? datTourExtended.endDate!
        : (tour.ngayKetThuc != null
            ? dateFormat.format(tour.ngayKetThuc!)
            : 'Chưa xác định');
    final departureLocation = datTourExtended.departureLocation ?? 'Hà Nội';

    const baseUrl = 'http://10.0.2.2:5000';
    const defaultImageUrl = '$baseUrl/Uploads/default.jpg';

    return FutureBuilder<List<dynamic>>(
      future: ApiService().fetchCheckInRequests(
          ApiService().getCurrentUserInfoSync()?['userId'] ?? 0),
      builder: (context, snapshot) {
        bool hasPendingCheckIn = snapshot.hasData &&
            snapshot.data!.any((request) =>
                request['dat_tour_id'].toString() ==
                    datTourExtended.datTour.datTourId.toString() &&
                request['trang_thai'] == 'ChuaDiemDanh');
        return FutureBuilder<List<MediaTour>>(
          future: tourRepository.fetchMediaByTourId(tour.tourId),
          builder: (context, mediaSnapshot) {
            String imageUrl = defaultImageUrl;
            if (mediaSnapshot.connectionState == ConnectionState.done &&
                mediaSnapshot.hasData &&
                mediaSnapshot.data!.isNotEmpty) {
              imageUrl = '$baseUrl${mediaSnapshot.data!.first.urlMedia}';
            } else if (mediaSnapshot.hasError) {
              print('Error fetching media: ${mediaSnapshot.error}');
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
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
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
                        print('Network image error for $url: $error');
                        return Image.asset(
                          'assets/images/default.jpg',
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('Asset image error: $error');
                            return Container(
                              height: 160,
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.broken_image,
                                size: 80,
                                color: Colors.grey,
                              ),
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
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
                            Icon(Icons.location_on,
                                size: 16, color: Colors.grey[600]),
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
                        if (departureLocation != 'Hà Nội') ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.flight_takeoff,
                                  size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Khởi hành: $departureLocation',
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
                        ],
                        if (endDate != 'Chưa xác định') ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Kết thúc: $endDate',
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
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              NumberFormat.currency(
                                      locale: 'vi_VN', symbol: '₫')
                                  .format(datTourExtended.totalPrice),
                              style: GoogleFonts.notoSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.redAccent,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Stack(
                                    children: [
                                      const Icon(Icons.check_circle,
                                          color: Colors.blueAccent, size: 28),
                                      if (hasPendingCheckIn)
                                        Positioned(
                                          right: 0,
                                          top: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 16,
                                              minHeight: 16,
                                            ),
                                            child: const Text(
                                              '1',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  tooltip: 'Xác nhận điểm danh',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => TourDetailScreen(
                                            datTourExtended: datTourExtended),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.chat,
                                      color: Colors.blueAccent, size: 28),
                                  tooltip: 'Chat nhóm',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ChatScreen(
                                            tourId: tour.tourId ?? 0),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.schedule,
                                      color: Colors.blueAccent, size: 28),
                                  tooltip: 'Xem lịch trình',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            TourScheduleScreen(tour: tour),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class TourDetailScreen extends StatefulWidget {
  final DatTourExtended datTourExtended;

  const TourDetailScreen({Key? key, required this.datTourExtended})
      : super(key: key);

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  DepartureDate? selectedDepartureDate;

  @override
  void initState() {
    super.initState();
    print('TourDetailScreen initiated with datTourId: ${widget.datTourExtended.datTour.datTourId}');
    selectedDepartureDate = widget.datTourExtended.startDate != null
        ? DepartureDate(
        ngayKhoiHanh: DateFormat('dd/MM/yyyy')
            .parse(widget.datTourExtended.startDate!))
        : widget.datTourExtended.tourInfo.ngayKhoiHanh?.isNotEmpty == true
        ? widget.datTourExtended.tourInfo.ngayKhoiHanh!.first
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final tour = widget.datTourExtended.tourInfo;
    final datTour = widget.datTourExtended.datTour;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tour.tenTour ?? 'Chi tiết đặt tour',
          style: GoogleFonts.notoSans(fontSize: 24, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailCard(
              title: 'Thông tin tour',
              icon: Icons.confirmation_number,
              children: [
                _buildDetailRow('Tên tour', tour.tenTour ?? 'Không xác định'),
                _buildDetailRow('Mã đặt tour', datTour.datTourId.toString()),
                _buildDetailRow(
                    'Thời gian đặt', dateFormat.format(datTour.ngayDat)),
                _buildDetailRow(
                    'Điểm khởi hành',
                    widget.datTourExtended.departureLocation ?? 'Hà Nội'),
                DropdownButtonFormField<DepartureDate>(
                  value: selectedDepartureDate,
                  decoration: InputDecoration(
                    labelText: 'Ngày khởi hành',
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  items: tour.ngayKhoiHanh?.map((date) {
                    return DropdownMenuItem<DepartureDate>(
                      value: date,
                      child: Text(dateFormat.format(date.ngayKhoiHanh)),
                    );
                  }).toList() ??
                      [],
                  onChanged: (DepartureDate? value) {
                    setState(() {
                      selectedDepartureDate = value;
                    });
                  },
                  hint: const Text('Chọn ngày khởi hành'),
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  'Ngày kết thúc',
                  widget.datTourExtended.endDate != null
                      ? widget.datTourExtended.endDate!
                      : (tour.ngayKetThuc != null
                      ? dateFormat.format(tour.ngayKetThuc!)
                      : 'Chưa xác định'),
                ),
                _buildDetailRow(
                  'Số lượng người',
                  '${datTour.soLuongNguoiLon + datTour.soLuongTreEm} (Người lớn: ${datTour.soLuongNguoiLon}, Trẻ em: ${datTour.soLuongTreEm})',
                ),
                _buildDetailRow(
                  'Tổng tiền',
                  NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                      .format(widget.datTourExtended.totalPrice),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Check-in status section
            FutureBuilder<Map<String, dynamic>>(
              future: ApiService().getCheckInStatus(widget.datTourExtended.datTour.datTourId.toString()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  print('TourDetailScreen check-in status error: ${snapshot.error}');
                  return _buildDetailCard(
                    title: 'Trạng thái điểm danh',
                    icon: Icons.check_circle,
                    children: [
                      Text(
                        'Lỗi khi tải trạng thái: ${snapshot.error}',
                        style: GoogleFonts.notoSans(fontSize: 14, color: Colors.red),
                      ),
                      Text(
                        'Vui lòng thử lại sau hoặc liên hệ hướng dẫn viên.',
                        style: GoogleFonts.notoSans(fontSize: 14, color: Colors.red),
                      ),
                    ],
                  );
                }
                final checkInData = snapshot.data ?? {};
                final checkInStatus = checkInData['trang_thai'] as String? ?? 'ChuaDiemDanh';
                final diemDanhId = checkInData['diem_danh_id'] as int?;
                final ngayDiemDanh = checkInData['ngay_diem_danh'] as String?;
                final ghiChu = checkInData['ghi_chu'] as String?;
                final tourName = checkInData['tour']?['ten_tour'] as String?;
                final guideName = checkInData['huong_dan_vien']?['ho_ten'] as String?;
                final guidePhone = checkInData['huong_dan_vien']?['so_dien_thoai'] as String?;

                print('TourDetailScreen check-in status for datTourId=${widget.datTourExtended.datTour.datTourId}: $checkInStatus, diemDanhId=$diemDanhId');

                final userInfo = ApiService().getCurrentUserInfoSync();
                final userId = userInfo != null ? userInfo['userId'] as int? : null;
                if (userId == null) {
                  return _buildDetailCard(
                    title: 'Trạng thái điểm danh',
                    icon: Icons.check_circle,
                    children: [
                      Text(
                        'Lỗi: Không thể lấy thông tin người dùng.',
                        style: GoogleFonts.notoSans(fontSize: 14, color: Colors.red),
                      ),
                    ],
                  );
                }

                return _buildDetailCard(
                  title: 'Trạng thái điểm danh',
                  icon: Icons.check_circle,
                  children: [
                    _buildDetailRow('Trạng thái', checkInStatus),
                    if (ngayDiemDanh != null)
                      _buildDetailRow('Ngày điểm danh', dateFormat.format(DateTime.parse(ngayDiemDanh))),
                    if (ghiChu != null && ghiChu.isNotEmpty) _buildDetailRow('Ghi chú', ghiChu),
                    if (tourName != null) _buildDetailRow('Tên tour', tourName),
                    if (guideName != null) _buildDetailRow('Hướng dẫn viên', guideName),
                    if (guidePhone != null) _buildDetailRow('SĐT hướng dẫn', guidePhone),
                    if (checkInStatus == 'ChuaDiemDanh' && diemDanhId != null)
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            final userInfo = await ApiService().getCurrentUserInfo();
                            if (userInfo == null || userInfo['token'] == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              context.read<AppBloc>().add(LogoutEvent());
                              return;
                            }
                            await ApiService().confirmCheckInWithDiemDanhId(
                              diemDanhId: diemDanhId,
                              status: 'CoMat',
                            );
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Xác nhận điểm danh thành công! Hướng dẫn viên đã được thông báo.'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e, stackTrace) {
                            print('TourDetailScreen confirm check-in error: $e, stackTrace: $stackTrace');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Lỗi xác nhận điểm danh: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Xác nhận điểm danh'),
                      ),
                    if (checkInStatus == 'CoMat')
                      Text(
                        'Bạn đã xác nhận điểm danh.',
                        style: GoogleFonts.notoSans(fontSize: 14, color: Colors.green),
                      ),
                    if (checkInStatus == 'VangMat')
                      Text(
                        'Bạn đã được ghi nhận vắng mặt.',
                        style: GoogleFonts.notoSans(fontSize: 14, color: Colors.red),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _buildDetailCard(
              title: 'Thông tin thanh toán',
              icon: Icons.payment,
              children: [
                _buildDetailRow('Phương thức', 'VNPay'),
                _buildDetailRow('Mã giao dịch',
                    widget.datTourExtended.transactionId ?? 'N/A'),
                _buildDetailRow(
                    'Ngân hàng', widget.datTourExtended.bankCode ?? 'N/A'),
                _buildDetailRow('Thời gian thanh toán',
                    widget.datTourExtended.payDate ?? 'N/A'),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailCard(
              title: 'Người tham gia',
              icon: Icons.person,
              children: [
                ...widget.datTourExtended.participants
                    .asMap()
                    .entries
                    .map((entry) {
                  int index = entry.key;
                  Map<String, String> attendee = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Người tham gia ${index + 1}',
                          style: GoogleFonts.notoSans(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildDetailRow('Họ tên', attendee['name'] ?? 'N/A'),
                        _buildDetailRow('SĐT', attendee['phone'] ?? 'N/A'),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.blue.shade600, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.notoSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style:
              GoogleFonts.notoSans(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: GoogleFonts.notoSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Yêu thích',
            style: GoogleFonts.notoSans(fontSize: 24, color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<AppBloc, AppState>(
        builder: (context, state) {
          List<Tour> favorites = [];
          if (state is NavigateToHomeState) {
            favorites = state.favorites;
          } else if (state is AuthAuthenticated) {
            favorites = state.favorites;
          } else if (state is BookingFormState) {
            favorites = state.favorites;
          }
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite, size: 64, color: Colors.redAccent),
                  const SizedBox(height: 16),
                  Text(
                    'Danh sách yêu thích',
                    style: GoogleFonts.notoSans(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chưa có tour nào được yêu thích',
                    style:
                        GoogleFonts.notoSans(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DestinationScreen(tour: favorites[index]),
                        ),
                      );
                    },
                    child: DestinationCard(tour: favorites[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Hồ sơ',
          style: GoogleFonts.notoSans(
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<AppBloc, AppState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.ho_ten.isNotEmpty ? state.ho_ten : 'Khách hàng',
                    style: GoogleFonts.notoSans(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.vai_tro,
                    style: GoogleFonts.notoSans(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildInfoCard(
                    icon: Icons.person_outline,
                    label: 'Tên đăng nhập',
                    value: state.ten_dang_nhap,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: state.email ?? 'N/A',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.phone_outlined,
                    label: 'Số điện thoại',
                    value: state.so_dien_thoai.isNotEmpty
                        ? state.so_dien_thoai
                        : 'Chưa cung cấp',
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AppBloc>().add(LogoutEvent());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Đăng xuất',
                        style: GoogleFonts.notoSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.person_off,
                      size: 80,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Bạn chưa đăng nhập',
                      style: GoogleFonts.notoSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Đăng nhập hoặc đăng ký để cá nhân hóa trải nghiệm',
                      style: GoogleFonts.notoSans(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Đăng nhập',
                          style: GoogleFonts.notoSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.lightBlue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Đăng ký',
                          style: GoogleFonts.notoSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.indigoAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4ECDC4), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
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
          ),
        ],
      ),
    );
  }
}

class DestinationCard extends StatelessWidget {
  final Tour tour;

  const DestinationCard({Key? key, required this.tour}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        List<Tour> favorites = [];
        if (state is NavigateToHomeState) {
          favorites = state.favorites;
        } else if (state is AuthAuthenticated) {
          favorites = state.favorites;
        } else if (state is BookingFormState) {
          favorites = state.favorites;
        }
        bool isFavorite = favorites.any((t) => t.tourId == tour.tourId);
        final imageUrl = tour.image ?? 'assets/images/hinh1.jpg';
        final dateFormat = DateFormat('dd/MM/yyyy');
        final departureDate = tour.ngayKhoiHanh?.isNotEmpty == true
            ? dateFormat.format(tour.ngayKhoiHanh!.first.ngayKhoiHanh)
            : 'Chưa xác định';

        return Container(
          width: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 6, spreadRadius: 1),
            ],
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                    child: imageUrl.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              height: 220,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: const Center(
                                  child: CircularProgressIndicator()),
                            ),
                            errorWidget: (context, url, error) {
                              print(
                                  'Lỗi tải hình ảnh mạng cho $imageUrl: $error');
                              return Image.asset(
                                'assets/images/hinh1.jpg',
                                height: 220,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  print('Lỗi tải hình ảnh tài sản: $error');
                                  return const Icon(Icons.broken_image,
                                      size: 100);
                                },
                              );
                            },
                          )
                        : Image.asset(
                            imageUrl,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              print(
                                  'Lỗi tải hình ảnh tài sản cho $imageUrl: $error');
                              return const Icon(Icons.broken_image, size: 100);
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tour.tenTour ?? 'Không xác định',
                          style: GoogleFonts.notoSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                tour.diemDen ?? 'Không xác định',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              departureDate,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(tour.gia ?? 0)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 19,
                  child: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                      size: 24,
                    ),
                    onPressed: () {
                      if (isFavorite) {
                        context.read<AppBloc>().add(RemoveFavoriteEvent(tour));
                      } else {
                        context.read<AppBloc>().add(AddFavoriteEvent(tour));
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
