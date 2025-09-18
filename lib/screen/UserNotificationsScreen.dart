import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../service/api_service.dart';
import '../model/dat_tour_extended.dart';
import 'HomeScreen.dart';

class UserNotificationsScreen extends StatefulWidget {
  const UserNotificationsScreen({Key? key}) : super(key: key);

  @override
  _UserNotificationsScreenState createState() => _UserNotificationsScreenState();
}

class _UserNotificationsScreenState extends State<UserNotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Listen for FCM notifications when the app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('FCM Message in UserNotificationsScreen: ${message.messageId}');
      print('Notification: ${message.notification?.title} - ${message.notification?.body}');
      if (message.notification != null) {
        final notification = {
          'tieu_de': message.notification!.title ?? 'Không có tiêu đề',
          'noi_dung': message.notification!.body ?? 'Không có nội dung',
          'thoi_gian_tao': DateTime.now().toIso8601String(),
          'trang_thai': 'ChuaDoc',
          'loai_thong_bao': 'FCM',
        };
        print('Adding FCM notification: $notification');
        context.read<AppBloc>().add(AddFcmNotificationEvent(notification));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Thông báo',
          style: GoogleFonts.notoSans(fontSize: 24, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: BlocBuilder<AppBloc, AppState>(
        builder: (context, state) {
          List<DatTourExtended> datTours = [];
          List<Map<String, dynamic>> fcmNotifications = [];

          // Extract data from state
          if (state is NavigateToHomeState) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is AuthAuthenticated) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is BookingFormState) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is ChatLoaded) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is TourAssignmentsLoading) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is TourAssignmentsLoaded) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is TourAssignmentsError) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is DatTourDetailLoading) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is DatTourDetailLoaded) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          } else if (state is DatTourDetailError) {
            datTours = state.datTours;
            fcmNotifications = state.fcmNotifications;
          }

          print('UserNotificationsScreen: datTours count: ${datTours.length}');
          for (var tour in datTours) {
            print('Tour: datTourId=${tour.datTour.datTourId}, tenTour=${tour.tourInfo.tenTour}');
          }

          return FutureBuilder<List<dynamic>>(
            future: ApiService().fetchNotifications(
              ApiService().getCurrentUserInfoSync()?['userId'] ?? 0,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                print('Notifications snapshot error: ${snapshot.error}');
                if (fcmNotifications.isEmpty) {
                  return Center(
                    child: Text(
                      'Không có thông báo nào',
                      style: GoogleFonts.notoSans(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
              }

              final apiNotifications = snapshot.data ?? [];
              final allNotifications = [...apiNotifications, ...fcmNotifications];
              print('All notifications count: ${allNotifications.length}');

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: allNotifications.length,
                itemBuilder: (context, index) {
                  final notification = allNotifications[index];
                  final isRead = notification['trang_thai'] == 'DaDoc';
                  final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
                  final time = dateFormat.format(DateTime.parse(notification['thoi_gian_tao']));
                  final isCheckInNotification = notification['loai_thong_bao'] == 'DiemDanh';

                  DatTourExtended? relatedTour;
                  if (isCheckInNotification && notification['dat_tour_id'] != null) {
                    final datTourId = int.tryParse(notification['dat_tour_id'].toString());
                    if (datTourId != null) {
                      relatedTour = datTours.firstWhereOrNull(
                            (tour) => tour.datTour.datTourId == datTourId,
                      );
                      print('Matching dat_tour_id=$datTourId: ${relatedTour != null ? 'Found' : 'Not found'}');
                    }
                  }

                  if (isCheckInNotification && relatedTour == null && notification['noi_dung'] != null) {
                    final noiDung = notification['noi_dung'] as String;
                    if (noiDung.contains('tour')) {
                      final tourNameMatch = RegExp(r'tour\s+([^\.]+)').firstMatch(noiDung);
                      final tourName = tourNameMatch != null ? tourNameMatch.group(1)?.trim() : null;
                      if (tourName != null) {
                        print('Attempting to match tour name: $tourName');
                        relatedTour = datTours.firstWhereOrNull(
                              (tour) => tour.tourInfo.tenTour?.toLowerCase().contains(tourName.toLowerCase()) ?? false,
                        );
                        print('Tour name match for $tourName: ${relatedTour != null ? 'Found' : 'Not found'}');
                      }
                    }
                  }

                  return GestureDetector(
                    onTap: () {
                      if (!isRead && notification['loai_thong_bao'] != 'FCM') {
                        context.read<AppBloc>().add(MarkNotificationAsReadEvent(notification['thong_bao_id']));
                      }
                      if (isCheckInNotification && relatedTour != null) {
                        print('Navigating to TourDetailScreen for datTourId=${relatedTour.datTour.datTourId}');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TourDetailScreen(datTourExtended: relatedTour!),
                          ),
                        );
                      } else if (isCheckInNotification) {
                        print('No related tour found for notification: $notification');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Không tìm thấy tour liên quan')),
                        );
                      }
                    },
                    child: Card(
                      elevation: isRead ? 1 : 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      color: isRead ? Colors.white : Colors.blue[50],
                      child: ListTile(
                        leading: Icon(
                          isCheckInNotification ? Icons.check_circle : Icons.notifications,
                          color: isRead ? Colors.grey : Colors.blueAccent,
                        ),
                        title: Text(
                          notification['tieu_de'] ?? 'Không có tiêu đề',
                          style: GoogleFonts.notoSans(
                            fontSize: 16,
                            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                            color: isRead ? Colors.black87 : Colors.blue[800],
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification['noi_dung'] ?? 'Không có nội dung',
                              style: GoogleFonts.notoSans(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              'Thời gian: $time',
                              style: GoogleFonts.notoSans(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        trailing: !isRead
                            ? Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        )
                            : null,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

extension IterableExtension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}