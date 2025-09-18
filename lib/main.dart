import 'package:do_an/firebase_helper.dart';
import 'package:do_an/screen/HomeScreen.dart';
import 'package:do_an/screen/TourParticipantsScreen.dart';
import 'package:do_an/screen/UserNotificationsScreen.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'bloc/app_bloc.dart';
import 'bloc/app_event.dart';
import 'screen/intro_screen.dart';
import 'service/api_service.dart';
import 'model/dat_tour_extended.dart';
import 'dart:convert';
import 'firebase_options.dart';

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!isFirebaseInitialized()) {
    try {
      await initializeFirebase();
      print('Background handler: Firebase initialized');
    } catch (e, stackTrace) {
      print('Background handler: Firebase initialization failed: $e, stackTrace: $stackTrace');
      return;
    }
  }
  print('Handling a background message: ${message.messageId}');
  print('Message data: ${message.data}');
}

class FcmNotificationService {
  FirebaseMessaging? _messaging;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();
  final GlobalKey<NavigatorState> navigatorKey;
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey;
  final ApiService _apiService;
  final AppBloc _appBloc;

  FcmNotificationService(this.navigatorKey, this.scaffoldMessengerKey, this._apiService, this._appBloc);

  Future<void> initialize() async {
    if (!isFirebaseInitialized()) {
      print('FcmNotificationService: Firebase not initialized, skipping');
      return;
    }
    try {
      print('Initializing FcmNotificationService');
      _messaging = FirebaseMessaging.instance;
      final permission = await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      print('Notification permission status: $permission');

      final fcmToken = await _messaging!.getToken();
      print('FCM Token: $fcmToken');

      final userInfo = await _apiService.getCurrentUserInfo();
      if (userInfo != null && userInfo['token'] != null && fcmToken != null) {
        await _apiService.post(
          'api/fcm/token',
          {'fcm_token': fcmToken},
        );
        print('FCM token saved to backend');
      }

      const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          print('Notification clicked with payload: ${response.payload}');
          _handleNotificationNavigation(response.payload);
        },
      );
      print('Local notifications initialized successfully');

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Got a foreground message: ${message.messageId}');
        print('Message data: ${message.data}');
        if (message.notification != null) {
          _showNotification(message);
          if (scaffoldMessengerKey.currentState != null) {
            scaffoldMessengerKey.currentState!.showSnackBar(
              SnackBar(
                content: Text(
                  '${message.notification?.title}: ${message.notification?.body}',
                ),
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
        _dispatchFcmNotification(message.data);
      });

      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      final initialMessage = await _messaging!.getInitialMessage();
      if (initialMessage != null) {
        print('Handling initial message: ${initialMessage.messageId}');
        _handleNotificationNavigation(jsonEncode(initialMessage.data));
        _dispatchFcmNotification(initialMessage.data);
      } else {
        print('No initial message found');
      }

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('Message opened from background: ${message.messageId}');
        _handleNotificationNavigation(jsonEncode(message.data));
        _dispatchFcmNotification(message.data);
      });

      _messaging!.onTokenRefresh.listen((newToken) async {
        print('FCM Token Refreshed: $newToken');
        final userInfo = await _apiService.getCurrentUserInfo();
        if (userInfo != null && userInfo['token'] != null) {
          await _apiService.post(
            'api/fcm/token',
            {'fcm_token': newToken},
          );
          print('Refreshed FCM token saved to backend');
        }
      });
    } catch (e, stackTrace) {
      print('FcmNotificationService initialization error: $e, stackTrace: $stackTrace');
    }
  }

  Future<void> sendFcmNotification(
      List<String> fcmTokens,
      BuildContext context,
      List<Map<String, String>> bookingData,
      String title,
      String body,
      int tourId,
      int userId,
      String userName,
      ) async {
    if (!isFirebaseInitialized()) {
      print('FcmNotificationService sendFcmNotification: Firebase not initialized, skipping');
      return;
    }
    try {
      await _saveNotificationToDatabase(
        tourId,
        userId,
        title,
        body,
        bookingData[0]['type']!,
        userName,
      );
      print('FCM notification saved to database');
    } catch (e, stackTrace) {
      print('Error saving FCM notification: $e, stackTrace: $stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi lưu thông báo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveNotificationToDatabase(
      int tourId,
      int userId,
      String title,
      String body,
      String type,
      String userName,
      ) async {
    try {
      final userInfo = await _apiService.getCurrentUserInfo();
      if (userInfo == null || userInfo['token'] == null) {
        return;
      }
      await _apiService.post(
        'api/thong-bao',
        {
          'tour_id': tourId,
          'nguoi_dung_id': userId,
          'tieu_de': title,
          'noi_dung': body,
          'loai_thong_bao': type,
          'user_name': userName,
        },
      );
    } catch (e) {
      print('Failed to save notification to database: $e');
    }
  }

  Future<void> _showNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final payload = message.data.isNotEmpty ? jsonEncode(message.data) : null;
    print('Showing notification with payload: $payload');

    await _flutterLocalNotificationsPlugin.show(
      message.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'check_in_channel',
          'Check-In Notifications',
          channelDescription: 'Notifications for check-in requests and confirmations',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        ),
      ),
      payload: payload,
    );
  }

  void _dispatchFcmNotification(Map<String, dynamic> data) {
    print('Dispatching FCM notification to AppBloc: $data');
    _appBloc.add(AddFcmNotificationEvent(data));
  }

  void _handleNotificationNavigation(String? payload) {
    if (payload == null || payload.isEmpty) {
      print('No payload provided for navigation');
      return;
    }
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      print('Notification payload data: $data');
      final type = data['type'];
      final userInfo = _apiService.getCurrentUserInfoSync();
      final userRole = userInfo?['vai_tro'] ?? 'KhachHang';

      if (type == 'CHECK_IN_REQUEST') {
        final datTourId = data['dat_tour_id']?.toString();
        final tourId = data['tour_id']?.toString();
        final diemDanhId = data['diem_danh_id']?.toString();
        if (datTourId != null && tourId != null && diemDanhId != null) {
          _navigateToTourDetailScreen(
            datTourId: datTourId,
            tourId: tourId,
            diemDanhId: diemDanhId,
            userName: data['user_name'] ?? 'User',
          );
          if (userInfo != null && userInfo['userId'] != null) {
            try {
              final userId = int.parse(userInfo['userId'].toString());
              _appBloc.add(FetchNotificationsEvent(
                userId,
                datTourId: datTourId,
              ));
            } catch (e) {
              print('Error parsing userId: ${userInfo['userId']}, error: $e');
            }
          }
        } else {
          print('Missing required fields for CHECK_IN_REQUEST: $data');
          _navigateToNotificationsScreen();
        }
      } else if (type == 'CHECK_IN_CONFIRMED') {
        final datTourId = data['dat_tour_id']?.toString();
        final tourId = data['tour_id']?.toString();
        final diemDanhId = data['diem_danh_id']?.toString();
        final userName = data['user_name'] ?? 'Unknown User';
        if (datTourId != null && tourId != null && diemDanhId != null) {
          try {
            if (userInfo != null && userInfo['userId'] != null) {
              final userId = int.parse(userInfo['userId'].toString());
              _appBloc.add(GuideNotificationEvent(
                datTourId: datTourId,
                tourId: int.parse(tourId),
                diemDanhId: diemDanhId,
                userName: userName,
              ));
            }
            if (userRole == 'HuongDanVien') {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (context) => TourParticipantsScreen(
                    tourId: int.parse(tourId),
                    fcmNotificationService: Provider.of<FcmNotificationService>(context, listen: false),
                  ),
                ),
              );
            } else {
              _navigateToTourDetailScreen(
                datTourId: datTourId,
                tourId: tourId,
                diemDanhId: diemDanhId,
                userName: userName,
              );
            }
          } catch (e) {
            print('Error processing CHECK_IN_CONFIRMED: $data, error: $e');
            _navigateToNotificationsScreen();
          }
        } else {
          print('Missing required fields for CHECK_IN_CONFIRMED: $data');
          _navigateToNotificationsScreen();
        }
      } else {
        print('Unknown notification type: $type');
        _navigateToNotificationsScreen();
      }
    } catch (e, stackTrace) {
      print('Error decoding notification payload: $payload, error: $e, stackTrace: $stackTrace');
      _navigateToNotificationsScreen();
    }
  }

  void _navigateToNotificationsScreen() {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => const UserNotificationsScreen(),
      ),
    );
  }

  Future<void> _navigateToTourDetailScreen({
    required String datTourId,
    required String tourId,
    required String diemDanhId,
    required String userName,
  }) async {
    try {
      final datTourDetailJson = await _apiService.fetchDatTourDetail(datTourId);
      final datTourDetail = DatTourExtended.fromJson(datTourDetailJson);
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => TourDetailScreen(datTourExtended: datTourDetail),
        ),
      );
    } catch (e, stackTrace) {
      print('Error fetching DatTourExtended for datTourId: $datTourId, error: $e, stackTrace: $stackTrace');
      _navigateToNotificationsScreen();
    }
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final apiService = ApiService();
  final appBloc = AppBloc(apiService);
  final fcmNotificationService = FcmNotificationService(navigatorKey, scaffoldMessengerKey, apiService, appBloc);
  try {
    print('Main: Starting Firebase initialization');
    await initializeFirebase();
    // Initialize Firebase Analytics to prevent "analytics library is missing" error
    await FirebaseAnalytics.instance.logAppOpen();
    print('Main: Firebase and Analytics initialized successfully');
    print('Main: Initializing FCM token refresh');
    await apiService.initializeFcmTokenRefresh();
    print('Main: Initializing FCM notification service');
    await fcmNotificationService.initialize();
    print('Main: FCM notification service initialized');
  } catch (e, stackTrace) {
    print('Main: Initialization error: $e, stackTrace: $stackTrace');
  }
  runApp(MyApp(
    apiService: apiService,
    appBloc: appBloc,
    fcmNotificationService: fcmNotificationService,
  ));
}

class MyApp extends StatefulWidget {
  final ApiService apiService;
  final AppBloc appBloc;
  final FcmNotificationService fcmNotificationService;

  const MyApp({
    super.key,
    required this.apiService,
    required this.appBloc,
    required this.fcmNotificationService,
  });

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    printFCMToken();
  }

  void printFCMToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    print("FCM Token: $token");
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => widget.apiService,
          dispose: (_, service) => service.dispose(),
        ),
        Provider<FcmNotificationService>(
          create: (_) => widget.fcmNotificationService,
        ),
        BlocProvider<AppBloc>(
          create: (_) => widget.appBloc,
        ),
      ],
      child: MaterialApp(
        title: 'Travel Tour',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          primaryColor: const Color(0xFF4ECDC4),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Roboto',
        ),
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: const IntroScreen(),
        routes: {
          '/favorites': (context) => const FavoriteScreen(),
        },
      ),
    );
  }
}