import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart';
import 'package:intl/intl.dart';
import '../model/dat_tour_extended.dart';
import '../model/thong_bao.dart';
import '../service/api_service.dart';
import '../model/booking.dart';
import 'app_event.dart';
import 'app_state.dart';
import '../model/tour.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final ApiService apiService;

  AppBloc(this.apiService)
      : super(BookingFormState(
          listPerson: [
            {"name": TextEditingController(), "phone": TextEditingController()}
          ],
          bookings: [],
          isSubmit: false,
          error: null,
          pageIndex: 0,
          favorites: const [],
          datTours: const [],
        )) {
    on<NavigateToLoginEvent>(_onNavigateToLogin);
    on<NavigateToRegisterEvent>(_onNavigateToRegister);
    on<NavigateToHomeAsGuestEvent>(_onNavigateToHomeAsGuest);
    on<ChangePageEvent>(_onChangePage);
    on<LoginEvent>(_onLogin);
    on<GoogleSignInEvent>(_onGoogleSignIn);
    on<RegisterEvent>(_onRegister);
    on<LogoutEvent>(_onLogout);
    on<SearchToursEvent>(_onSearchTours);
    on<CreateBookingEvent>(_onCreateBooking);
    on<AddPersonEvent>(_onAddPerson);
    on<RemovePersonEvent>(_onRemovePerson);
    on<SubmitBookingEvent>(_onSubmitBooking);
    on<AddFavoriteEvent>(_onAddFavorite);
    on<RemoveFavoriteEvent>(_onRemoveFavorite);
    on<AddDatTourEvent>(_onAddDatTour);
    on<LoadDatToursEvent>(_onLoadDatTours);
    on<RemoveDatTourEvent>(_onRemoveDatTour);
    on<AppLoginEvent>(_onAppLogin);
    on<FetchChatGroupEvent>(_onFetchChatGroup);
    on<FetchMessagesEvent>(_onFetchMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<NavigateToTicketScreenEvent>(_onNavigateToTicketScreen);
    on<NavigateToAssignedEvent>(_onNavigateToAssigned);
    on<FetchTourAssignmentsEvent>(_onFetchTourAssignments);
    on<LoadDatTourDetailEvent>(_onLoadDatTourDetail);
    on<SendCheckInRequestEvent>(_onSendCheckInRequest);
    on<ConfirmCheckInEvent>(_onConfirmCheckIn);
    on<FetchNotificationsEvent>(_onFetchNotifications);
    on<MarkNotificationAsReadEvent>(_onMarkNotificationAsRead);
    on<AddFcmNotificationEvent>(_onAddFcmNotification);
    on<GuideNotificationEvent>(_onGuideNotification);
  }

  void _onNavigateToLogin(NavigateToLoginEvent event, Emitter<AppState> emit) {
    emit(NavigateToLoginState());
  }

  void _onNavigateToRegister(
      NavigateToRegisterEvent event, Emitter<AppState> emit) {
    emit(NavigateToRegisterState());
  }

  void _onNavigateToHomeAsGuest(
      NavigateToHomeAsGuestEvent event, Emitter<AppState> emit) {
    emit(const NavigateToHomeState());
  }

  void _onAddFcmNotification(
      AddFcmNotificationEvent event, Emitter<AppState> emit) {
    print('Adding FCM notification: ${event.notification}'); // Log mới
    List<Map<String, dynamic>> updatedFcmNotifications = [];
    if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is TourAssignmentsLoading) {
      final currentState = state as TourAssignmentsLoading;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is TourAssignmentsLoaded) {
      final currentState = state as TourAssignmentsLoaded;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is TourAssignmentsError) {
      final currentState = state as TourAssignmentsError;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is DatTourDetailLoading) {
      final currentState = state as DatTourDetailLoading;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is DatTourDetailLoaded) {
      final currentState = state as DatTourDetailLoaded;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is DatTourDetailError) {
      final currentState = state as DatTourDetailError;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is CheckInLoading) {
      final currentState = state as CheckInLoading;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is CheckInSuccess) {
      final currentState = state as CheckInSuccess;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is CheckInError) {
      final currentState = state as CheckInError;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is NotificationsLoading) {
      final currentState = state as NotificationsLoading;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is NotificationsLoaded) {
      final currentState = state as NotificationsLoaded;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    } else if (state is NotificationsError) {
      final currentState = state as NotificationsError;
      updatedFcmNotifications = List.from(currentState.fcmNotifications)
        ..add(event.notification);
      emit(currentState.copyWith(fcmNotifications: updatedFcmNotifications));
    }
  }
  Future<void> _onFetchNotifications(
      FetchNotificationsEvent event, Emitter<AppState> emit) async {
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId;

    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    }

    emit(NotificationsLoading(
      pageIndex: pageIndex,
      favorites: favorites,
      datTours: datTours,
      token: token,
      ten_dang_nhap: ten_dang_nhap,
      ho_ten: ho_ten,
      email: email,
      so_dien_thoai: so_dien_thoai,
      vai_tro: vai_tro,
      userId: userId,
    ));

    try {
      final notificationsData =
      await apiService.fetchNotifications(event.userId, datTourId: event.datTourId);
      final notifications = notificationsData.map((json) => ThongBao.fromJson(json)).toList();
      emit(NotificationsLoaded(
        notifications: notifications,
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    } catch (e) {
      emit(NotificationsError(
        message: 'Lỗi khi tải thông báo: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    }
  }
  Future<void> _onMarkNotificationAsRead(
      MarkNotificationAsReadEvent event, Emitter<AppState> emit) async {
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId;
    List<ThongBao> notifications = [];

    if (state is NotificationsLoaded) {
      final currentState = state as NotificationsLoaded;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
      notifications = currentState.notifications;
    } else if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
    }

    try {
      await apiService.markNotificationAsRead(event.notificationId);
      final notificationsData = await apiService.fetchNotifications(userId ?? 0);
      notifications = notificationsData.map((json) => ThongBao.fromJson(json)).toList();
      emit(NotificationsLoaded(
        notifications: notifications,
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    } catch (e) {
      emit(NotificationsError(
        message: 'Lỗi khi đánh dấu thông báo: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    }
  }
  Future<void> _onSendCheckInRequest(
      SendCheckInRequestEvent event, Emitter<AppState> emit) async {
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId;
    List<Map<String, dynamic>> fcmNotifications = [];

    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
      fcmNotifications = currentState.fcmNotifications;
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      fcmNotifications = currentState.fcmNotifications;
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      fcmNotifications = currentState.fcmNotifications;
    }

    emit(CheckInLoading(
      pageIndex: pageIndex,
      favorites: favorites,
      datTours: datTours,
      token: token,
      ten_dang_nhap: ten_dang_nhap,
      ho_ten: ho_ten,
      email: email,
      so_dien_thoai: so_dien_thoai,
      vai_tro: vai_tro,
      userId: userId,
      fcmNotifications: fcmNotifications,
    ));

    try {
      final response = await apiService.createCheckInRequest(
        datTourId: event.datTourId,
        tourId: event.tourId,
        nguoiDungId: event.nguoiDungId,
      );
      final diemDanhId = response['diem_danh_id']?.toString();
      if (diemDanhId == null) {
        throw Exception('No diem_danh_id returned');
      }

      // Gửi thông báo FCM đến người dùng
      await apiService.sendFcmNotification(
        userId: event.nguoiDungId,
        title: 'Yêu cầu điểm danh',
        body: 'Vui lòng xác nhận điểm danh cho tour ${event.tourId}',
        data: {
          'type': 'CHECK_IN_REQUEST',
          'dat_tour_id': event.datTourId,
          'tour_id': event.tourId.toString(),
          'diem_danh_id': diemDanhId,
          'screen': 'TourDetailScreen',
        },
        context: event.context,
      );

      // Cập nhật danh sách thông báo FCM
      fcmNotifications = List.from(fcmNotifications)
        ..add({
          'type': 'CHECK_IN_REQUEST',
          'dat_tour_id': event.datTourId,
          'tour_id': event.tourId.toString(),
          'diem_danh_id': diemDanhId,
          'screen': 'TourDetailScreen',
        });

      add(LoadDatToursEvent());
      emit(CheckInSuccess(
        message: 'Yêu cầu điểm danh đã được gửi thành công',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));
    } catch (e) {
      emit(CheckInError(
        message: 'Lỗi khi gửi yêu cầu điểm danh: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));
    }
  }
  Future<void> _onConfirmCheckIn(
      ConfirmCheckInEvent event, Emitter<AppState> emit) async {
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId;
    List<Map<String, dynamic>> fcmNotifications = [];

    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
      fcmNotifications = currentState.fcmNotifications;
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      fcmNotifications = currentState.fcmNotifications;
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      fcmNotifications = currentState.fcmNotifications;
    }

    emit(CheckInLoading(
      pageIndex: pageIndex,
      favorites: favorites,
      datTours: datTours,
      token: token,
      ten_dang_nhap: ten_dang_nhap,
      ho_ten: ho_ten,
      email: email,
      so_dien_thoai: so_dien_thoai,
      vai_tro: vai_tro,
      userId: userId,
      fcmNotifications: fcmNotifications,
    ));

    try {
      final checkInStatus = await apiService.getCheckInStatus(event.datTourId);
      final diemDanhIdStr = checkInStatus['diem_danh_id']?.toString();
      if (diemDanhIdStr == null) {
        throw Exception('Không tìm thấy diem_danh_id để xác nhận');
      }

      // Parse diemDanhId to int
      final diemDanhId = int.tryParse(diemDanhIdStr);
      if (diemDanhId == null) {
        throw Exception('ID điểm danh không hợp lệ: $diemDanhIdStr');
      }

      // Verify event.diemDanhId matches checkInStatus diemDanhId
      if (event.diemDanhId != diemDanhIdStr) {
        throw Exception('ID điểm danh từ sự kiện không khớp: ${event.diemDanhId} != $diemDanhIdStr');
      }

      await apiService.confirmCheckInWithDiemDanhId(
        diemDanhId: diemDanhId, // Pass as int
        status: 'CoMat',
      );

      // Fetch guide ID for the tour
      final tourData = await apiService.fetchDatTourDetail(event.datTourId);
      final guideId = tourData['guide_id'] as int?;
      if (guideId == null) {
        throw Exception('No tour guide assigned to tour ${event.tourId}');
      }

      // Send FCM notification to guide
      await apiService.sendFcmNotification(
        userId: guideId,
        title: 'Xác nhận điểm danh',
        body: 'Khách hàng ${ho_ten ?? 'Khách hàng'} đã điểm danh cho tour ${event.tourId}',
        data: {
          'type': 'CHECK_IN_CONFIRMED',
          'dat_tour_id': event.datTourId,
          'tour_id': event.tourId.toString(),
          'diem_danh_id': diemDanhIdStr,
          'user_name': ho_ten ?? 'Khách hàng',
          'screen': 'TourDetailScreen',
        },
        context: event.context,
      );

      // Update FCM notifications list
      fcmNotifications = List.from(fcmNotifications)
        ..add({
          'type': 'CHECK_IN_CONFIRMED',
          'dat_tour_id': event.datTourId,
          'tour_id': event.tourId.toString(),
          'diem_danh_id': diemDanhIdStr,
          'user_name': ho_ten ?? 'Khách hàng',
          'screen': 'TourDetailScreen',
        });

      // Trigger GuideNotificationEvent
      add(GuideNotificationEvent(
        datTourId: event.datTourId,
        tourId: event.tourId,
        diemDanhId: diemDanhIdStr,
        userName: ho_ten ?? 'Khách hàng',
      ));

      add(LoadDatToursEvent());
      emit(CheckInSuccess(
        message: 'Đã điểm danh thành công',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));
    } catch (e) {
      emit(CheckInError(
        message: 'Lỗi khi xác nhận điểm danh: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));
    }
  }
  Future<void> _onGuideNotification(
      GuideNotificationEvent event, Emitter<AppState> emit) async {
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId;
    List<Map<String, dynamic>> fcmNotifications = [];

    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
      fcmNotifications = currentState.fcmNotifications;
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      fcmNotifications = currentState.fcmNotifications;
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      fcmNotifications = currentState.fcmNotifications;
    }

    // Thêm thông báo vào trạng thái
    fcmNotifications = List.from(fcmNotifications)
      ..add({
        'type': 'CHECK_IN_CONFIRMED',
        'dat_tour_id': event.datTourId,
        'tour_id': event.tourId.toString(),
        'diem_danh_id': event.diemDanhId,
        'user_name': event.userName,
        'screen': 'TourDetailScreen',
      });

    emit(GuideNotificationLoading(
      pageIndex: pageIndex,
      favorites: favorites,
      datTours: datTours,
      token: token,
      ten_dang_nhap: ten_dang_nhap,
      ho_ten: ho_ten,
      email: email,
      so_dien_thoai: so_dien_thoai,
      vai_tro: vai_tro,
      userId: userId,
      fcmNotifications: fcmNotifications,
    ));

    try {
      // Làm mới danh sách phân công tour để phản ánh trạng thái điểm danh cập nhật
      final assignments = await apiService.fetchTourAssignments(userId ?? 0);
      emit(GuideNotificationSuccess(
        message: 'Nhận thông báo xác nhận điểm danh từ ${event.userName}',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));

      // Cập nhật danh sách tour assignments
      emit(TourAssignmentsLoaded(
        assignments: assignments,
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));
    } catch (e) {
      emit(GuideNotificationError(
        message: 'Lỗi khi xử lý thông báo xác nhận điểm danh: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
        fcmNotifications: fcmNotifications,
      ));
    }
  }
  Future<void> _onLoadDatTourDetail(
      LoadDatTourDetailEvent event, Emitter<AppState> emit) async {
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];

    // Lưu giữ thông tin state hiện tại
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    }

    emit(DatTourDetailLoading(
      pageIndex: pageIndex,
      favorites: favorites,
      datTours: datTours,
    ));

    try {
      final data = await apiService.fetchDatTourDetail(event.datTourId);
      final datTourDetail = DatTourExtended.fromJson(data);
      emit(DatTourDetailLoaded(
        datTourDetail: datTourDetail,
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    } catch (e) {
      emit(DatTourDetailError(
        message: 'Lỗi khi tải chi tiết đơn đặt tour: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    }
  }

  void _onNavigateToAssigned(NavigateToAssignedEvent event, Emitter<AppState> emit) {
    int? userId;
    if (state is AuthAuthenticated) {
      userId = (state as AuthAuthenticated).userId;
    } else if (state is TourAssignmentsLoaded) {
      userId = (state as TourAssignmentsLoaded).userId;
    } else {
      final authInfo = apiService.getCurrentUserInfoSync();
      if (authInfo != null && authInfo['userId'] != null) {
        userId = authInfo['userId'];
      }
    }

    if (userId == null) {
      print('No valid userId found, emitting AuthUnauthenticated');
      emit(AuthUnauthenticated());
      return;
    }

    print('Navigating to AssignedToursScreen, fetching assignments for userId: $userId');
    add(FetchTourAssignmentsEvent(userId));
  }

  Future<void> _onFetchTourAssignments(FetchTourAssignmentsEvent event, Emitter<AppState> emit) async {
    print('Fetching tour assignments for userId: ${event.userId}');
    int pageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId = event.userId;

    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      pageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
      print('AuthAuthenticated: userId=$userId, ho_ten=$ho_ten');
    } else {
      final authInfo = await apiService.getCurrentUserInfo();
      print('ApiService authInfo: $authInfo');
      if (authInfo != null && authInfo['userId'] != null) {
        userId = authInfo['userId'] as int?;
        token = authInfo['token'] as String?;
        ten_dang_nhap = authInfo['ten_dang_nhap']?.toString();
        ho_ten = authInfo['ho_ten']?.toString();
        email = authInfo['email']?.toString();
        so_dien_thoai = authInfo['so_dien_thoai']?.toString();
        vai_tro = authInfo['vai_tro']?.toString() ?? 'KhachHang';
        print('ApiService user info: userId=$userId, ho_ten=$ho_ten, email=$email');
      } else {
        emit(AuthUnauthenticated());
        return;
      }
    }

    if (userId == null) {
      emit(AuthUnauthenticated());
      return;
    }

    emit(TourAssignmentsLoading(
      pageIndex: pageIndex,
      favorites: favorites,
      datTours: datTours,
      token: token,
      ten_dang_nhap: ten_dang_nhap,
      ho_ten: ho_ten,
      email: email,
      so_dien_thoai: so_dien_thoai,
      vai_tro: vai_tro,
      userId: userId,
    ));

    try {
      final data = await apiService.fetchTourAssignments(userId);
      print('Tour assignments fetched: $data');
      emit(TourAssignmentsLoaded(
        assignments: data,
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    } catch (e) {
      print('Error fetching tour assignments: $e');
      emit(TourAssignmentsError(
        message: 'Error fetching tour assignments: $e',
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    }
  }
  void _onChangePage(ChangePageEvent event, Emitter<AppState> emit) {
    print(
        'Handling ChangePageEvent with index: ${event.pageIndex}, current state: ${state.runtimeType}');

    int currentPageIndex = 0;
    List<Tour> favorites = [];
    List<DatTourExtended> datTours = [];
    Map<String, dynamic>? assignments;
    String? token;
    String? ten_dang_nhap;
    String? ho_ten;
    String? email;
    String? so_dien_thoai;
    String? vai_tro;
    int? userId;

    if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    } else if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
    } else if (state is TourAssignmentsLoaded) {
      final currentState = state as TourAssignmentsLoaded;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      assignments = currentState.assignments;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
    } else if (state is TourAssignmentsLoading) {
      final currentState = state as TourAssignmentsLoading;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
    } else if (state is TourAssignmentsError) {
      final currentState = state as TourAssignmentsError;
      currentPageIndex = currentState.pageIndex;
      favorites = currentState.favorites;
      datTours = currentState.datTours;
      token = currentState.token;
      ten_dang_nhap = currentState.ten_dang_nhap;
      ho_ten = currentState.ho_ten;
      email = currentState.email;
      so_dien_thoai = currentState.so_dien_thoai;
      vai_tro = currentState.vai_tro;
      userId = currentState.userId;
    }

    if (currentPageIndex == event.pageIndex) {
      print('Page index unchanged, skipping emission: ${event.pageIndex}');
      return;
    }

    if (state is TourAssignmentsLoaded) {
      emit(TourAssignmentsLoaded(
        assignments: assignments ?? {},
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    } else if (state is TourAssignmentsLoading) {
      emit(TourAssignmentsLoading(
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    } else if (state is TourAssignmentsError) {
      final currentState = state as TourAssignmentsError;
      emit(TourAssignmentsError(
        message: currentState.message,
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
        token: token,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        userId: userId,
      ));
    } else if (state is NavigateToHomeState) {
      emit(NavigateToHomeState(
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    } else if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      emit(AuthAuthenticated(
        currentState.token,
        ten_dang_nhap: currentState.ten_dang_nhap,
        ho_ten: currentState.ho_ten,
        email: currentState.email,
        so_dien_thoai: currentState.so_dien_thoai,
        vai_tro: currentState.vai_tro,
        pageIndex: event.pageIndex,
        favorites: favorites,
        userId: currentState.userId,
        datTours: datTours,
        fcmNotifications: currentState.fcmNotifications,

      ));
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      emit(BookingFormState(
        listPerson: currentState.listPerson,
        bookings: currentState.bookings,
        isSubmit: currentState.isSubmit,
        error: currentState.error,
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      emit(ChatLoaded(
        chatGroup: currentState.chatGroup,
        messages: currentState.messages,
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    } else {
      emit(NavigateToHomeState(
        pageIndex: event.pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    }
    print('Emitted new state with pageIndex: ${event.pageIndex}');
  }
  Future<void> _onLogin(LoginEvent event, Emitter<AppState> emit) async {
    emit(AuthLoading());
    try {
      print('Attempting login for ten_dang_nhap: ${event.ten_dang_nhap}'); // Log mới
      final response = await apiService.postLogin(event.ten_dang_nhap, event.mat_khau);
      if (response == null) {
        emit(AuthError('Login response is null'));
        return;
      }

      final user = response['user'] as Map<String, dynamic>?;
      if (user == null) {
        emit(AuthError('No user data returned'));
        return;
      }

      final userId = int.tryParse(user['nguoi_dung_id']?.toString() ?? '');
      if (userId == null) {
        emit(AuthError('Invalid user ID'));
        return;
      }

      final String? token = response['token'] as String?;
      if (token == null || token.isEmpty) {
        emit(AuthError('No valid token received'));
        return;
      }

      final String validToken = token;
      apiService.setToken(
        validToken,
        userId: userId,
        vaiTro: user['vai_tro']?.toString() ?? 'KhachHang',
        ten_dang_nhap: user['ten_dang_nhap']?.toString() ?? '',
        ho_ten: user['ho_ten']?.toString() ?? '',
        email: user['email']?.toString() ?? '',
        so_dien_thoai: user['so_dien_thoai']?.toString() ?? '',
      );

      List<DatTourExtended> datTours = [];
      try {
        final dynamicList = await apiService.getBookings(userId);
        print('API response for api/booking/my-bookings/$userId: $dynamicList'); // Log mới
        datTours = dynamicList.map((json) => DatTourExtended.fromJson(json)).toList();
        print('Loaded datTours during login: ${datTours.length} items'); // Log mới
      } catch (e) {
        print('Failed to load datTours during login: $e'); // Log mới
      }

      emit(AuthAuthenticated(
        validToken,
        ten_dang_nhap: user['ten_dang_nhap']?.toString() ?? '',
        ho_ten: user['ho_ten']?.toString() ?? '',
        email: user['email']?.toString() ?? '',
        so_dien_thoai: user['so_dien_thoai']?.toString() ?? '',
        vai_tro: user['vai_tro']?.toString() ?? 'KhachHang',
        pageIndex: 0,
        favorites: state is BookingFormState ? (state as BookingFormState).favorites : [],
        userId: userId,
        datTours: datTours,
        fcmNotifications: state is AuthAuthenticated
            ? (state as AuthAuthenticated).fcmNotifications
            : (state is BookingFormState
            ? (state as BookingFormState).fcmNotifications
            : []),
      ));
      print('Login successful, FCM token should have been sent'); // Log mới
    } catch (e) {
      print('Login failed: $e'); // Log mới
      emit(AuthError('Login failed: $e'));
    }
  }
  Future<void> _onGoogleSignIn(GoogleSignInEvent event, Emitter<AppState> emit) async {
    emit(AuthLoading());
    try {
      final String token = event.token;
      if (token.isEmpty) {
        emit(AuthError('No valid token provided'));
        return;
      }

      if (event.userId == null) {
        emit(AuthError('No valid userId provided'));
        return;
      }

      apiService.setToken(
        token,
        userId: event.userId,
        vaiTro: event.vai_tro,
        ten_dang_nhap: event.ten_dang_nhap,
        ho_ten: event.ho_ten,
        email: event.email ?? '',
        so_dien_thoai: event.so_dien_thoai,
      );

      List<DatTourExtended> datTours = [];
      try {
        final dynamicList = await apiService.getBookings(event.userId!); // Sửa ở đây
        print('API response for api/booking/my-bookings/${event.userId}: $dynamicList');
        datTours = dynamicList.map((json) => DatTourExtended.fromJson(json)).toList();
        print('Loaded datTours during GoogleSignIn: ${datTours.length} items');
      } catch (e) {
        print('Failed to load datTours during GoogleSignIn: $e');
      }

      emit(AuthAuthenticated(
        token,
        ten_dang_nhap: event.ten_dang_nhap,
        ho_ten: event.ho_ten,
        email: event.email ?? '',
        so_dien_thoai: event.so_dien_thoai,
        vai_tro: event.vai_tro,
        pageIndex: 0,
        favorites: state is BookingFormState ? (state as BookingFormState).favorites : [],
        userId: event.userId!,
        datTours: datTours,
        fcmNotifications: state is BookingFormState
            ? (state as BookingFormState).fcmNotifications
            : [],
      ));
    } catch (e) {
      emit(AuthError('Lỗi đăng nhập Google: $e'));
    }
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AppState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiService.register(
        event.ten_dang_nhap,
        event.ho_ten,
        event.email,
        event.so_dien_thoai,
        event.mat_khau,
      );

      final String? token = response['token'] as String?;
      if (token == null || token.isEmpty) {
        emit(AuthError('No valid token received'));
        return;
      }

      final String validToken = token; // Promote to String after validation
      final user = response['user'] as Map<String, dynamic>? ?? {};
      final userId = user['id'] as int? ?? 0;
      final vai_tro = user['vai_tro']?.toString() ?? 'KhachHang';
      final ten_dang_nhap = user['ten_dang_nhap']?.toString() ?? '';
      final ho_ten = user['ho_ten']?.toString() ?? '';
      final email = user['email']?.toString() ?? '';
      final so_dien_thoai = user['so_dien_thoai']?.toString() ?? '';

      apiService.setToken(
        validToken,
        userId: userId,
        vaiTro: vai_tro,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
      );

      emit(AuthAuthenticated(
        validToken,
        ten_dang_nhap: ten_dang_nhap,
        ho_ten: ho_ten,
        email: email,
        so_dien_thoai: so_dien_thoai,
        vai_tro: vai_tro,
        pageIndex: 0,
        favorites: state is BookingFormState ? (state as BookingFormState).favorites : [],
        userId: userId,
        datTours: state is BookingFormState ? (state as BookingFormState).datTours : [],
        fcmNotifications: [], // Added required parameter with empty list
      ));
    } catch (e) {
      emit(AuthError('Registration failed: $e'));
    }
  }
  Future<void> _onLogout(LogoutEvent event, Emitter<AppState> emit) async {
    apiService.setToken('');
    emit(AuthUnauthenticated());
  }

  Future<void> _onSearchTours(
      SearchToursEvent event, Emitter<AppState> emit) async {
    emit(TourLoading());
    try {
      final dynamicList = await apiService.searchTours(
          event.destination ?? '', event.tourGroup ?? '');
      final tours = dynamicList
          .where((json) {
            bool matchesDeparture = event.departure == null ||
                (json['diem_khoi_hanh'] as String?) == event.departure;
            bool matchesPrice = true;
            if (event.minPrice != null || event.maxPrice != null) {
              double price = (json['gia'] as num?)?.toDouble() ?? 0.0;
              matchesPrice =
                  (event.minPrice == null || price >= event.minPrice!) &&
                      (event.maxPrice == null || price <= event.maxPrice!);
            }
            bool matchesDuration = true;
            if (event.duration != null) {
              DateTime startDate = DateTime.parse(
                  json['ngay_khoi_hanh']?.first['ngay_khoi_hanh'] ??
                      DateTime.now().toIso8601String());
              DateTime endDate = DateTime.parse(json['ngay_ket_thuc'] ??
                  DateTime.now()
                      .add(const Duration(days: 7))
                      .toIso8601String());
              int tourDuration = endDate.difference(startDate).inDays;
              matchesDuration = tourDuration >= (event.duration! - 1) &&
                  tourDuration <= (event.duration! + 1);
            }
            return matchesDeparture && matchesPrice && matchesDuration;
          })
          .map((json) => Tour.fromJson(json))
          .toList();
      emit(TourLoaded(tours));
    } catch (e) {
      emit(TourError(e.toString()));
    }
  }

  Future<void> _onCreateBooking(
      CreateBookingEvent event, Emitter<AppState> emit) async {
    emit(BookingLoading());
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      final formattedDepartureDate = event.departureDate != null
          ? dateFormat.format(event.departureDate!)
          : dateFormat.format(DateTime.now().add(const Duration(days: 7)));

      final booking = Booking(
        nguoiDungId: event.userId,
        tourId: event.tourId,
        ngayKhoiHanh: formattedDepartureDate,
        soLuongNguoiLon: event.adultQuantity,
        soLuongTreEm: event.childQuantity,
        phuongThuc: event.paymentMethod,
        tongTien: event.totalPrice,
        trangThaiThanhToan: 'Chưa Thanh Toán',
      );
      await apiService.createBooking(booking);
      emit(BookingSuccess());
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }

  void _onAddPerson(AddPersonEvent event, Emitter<AppState> emit) {
    if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      final newList = List<Map<String, TextEditingController>>.from(
          currentState.listPerson);
      newList.add(
          {"name": TextEditingController(), "phone": TextEditingController()});
      emit(BookingFormState(
        listPerson: newList,
        bookings: currentState.bookings,
        isSubmit: false,
        error: null,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: currentState.datTours,
      ));
    }
  }

  void _onRemovePerson(RemovePersonEvent event, Emitter<AppState> emit) {
    if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      if (currentState.listPerson.length > 1) {
        final newList = List<Map<String, TextEditingController>>.from(
            currentState.listPerson);
        final removedPerson = newList.removeLast();
        removedPerson["name"]?.dispose();
        removedPerson["phone"]?.dispose();
        emit(BookingFormState(
          listPerson: newList,
          bookings: currentState.bookings,
          isSubmit: false,
          error: null,
          pageIndex: currentState.pageIndex,
          favorites: currentState.favorites,
          datTours: currentState.datTours,
        ));
      }
    }
  }

  Future<void> _onSubmitBooking(SubmitBookingEvent event, Emitter<AppState> emit) async {
    if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      bool allFilled = true;
      String? newError;

      for (var person in event.participants) {
        if (person['name']!.isEmpty || person['phone']!.isEmpty) {
          allFilled = false;
          newError = "Vui lòng cung cấp đầy đủ thông tin";
          break;
        }
      }

      if (allFilled) {
        final bookingDate = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
        int userId = 0;
        String? email;
        String? vaiTro;
        if (state is AuthAuthenticated) {
          final authState = state as AuthAuthenticated;
          userId = authState.userId;
          email = authState.email;
          vaiTro = authState.vai_tro;
        }
        if (userId == 0) {
          newError = "Vui lòng đăng nhập để đặt tour";
          emit(BookingFormState(
            listPerson: currentState.listPerson,
            bookings: currentState.bookings,
            isSubmit: false,
            error: newError,
            pageIndex: currentState.pageIndex,
            favorites: currentState.favorites,
            datTours: currentState.datTours,
          ));
          return;
        }

        final newBooking = event.participants
            .map((p) => {
          "name": p['name']!.toString(),
          "phone": p['phone']!.toString(),
          "tourName": (event.tour.tenTour ?? 'Unknown Tour').toString(),
          "bookingDate": bookingDate.toString(),
          "paymentMethod": (event.paymentMethod ?? 'Unknown').toString(),
        })
            .toList();
        final newBookings = List<List<Map<String, String>>>.from(
            currentState.bookings.map((booking) => booking
                .map((item) => item
                .map((key, value) => MapEntry(key, value.toString())))
                .toList()))
          ..add(newBooking);

        final BuildContext context = event.context;
        FocusScope.of(context).unfocus();

        try {
          final totalPrice = (event.tour.gia ?? 0.0) *
              (event.participants.length + event.childQuantity * 0.5);
          final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
          final tourDate = event.selectedDepartureDate != null
              ? dateFormat.format(event.selectedDepartureDate!)
              : (event.tour.ngayKhoiHanh?.isNotEmpty == true
              ? dateFormat.format(event.tour.ngayKhoiHanh!.first.ngayKhoiHanh)
              : dateFormat
              .format(DateTime.now().add(const Duration(days: 7))));

          final booking = Booking(
            nguoiDungId: userId,
            tourId: event.tour.tourId ?? 0,
            ngayKhoiHanh: tourDate,
            soLuongNguoiLon: event.participants.length,
            soLuongTreEm: event.childQuantity,
            phuongThuc: event.paymentMethod ?? 'Unknown',
            tongTien: totalPrice,
            trangThaiThanhToan: 'Chưa Thanh Toán',
          );
          await apiService.createBooking(booking);

          final smtpServer = gmail('ngoctuyen24@gmail.com', 'tech bldq yfk wdem');
          final mailerMessage = mailer.Message()
            ..from = mailer.Address('ngoctuyen24@gmail.com', 'bookingtung')
            ..recipients.addAll(
                [email ?? 'ngoctuyen24@gmail.com', 'nhokdragon4a@gmail.com'])
            ..subject = 'Thông tin đặt tour'
            ..html = '''
            <h2>Thông tin đặt tour</h2>
            <p>Thời gian đặt: $bookingDate</p>
            <p>Ngày khởi hành: ${event.selectedDepartureDate != null ? DateFormat('dd/MM/yyyy').format(event.selectedDepartureDate!) : (event.tour.ngayKhoiHanh?.isNotEmpty == true ? DateFormat('dd/MM/yyyy').format(event.tour.ngayKhoiHanh!.first.ngayKhoiHanh) : 'Chưa xác định')}</p>
            <p>Phương thức thanh toán: ${event.paymentMethod ?? 'Unknown'}</p>
            <p>Số lượng người lớn: ${event.participants.length}</p>
            <p>Số lượng trẻ em: ${event.childQuantity}</p>
            <p>Tổng giá: ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(totalPrice)}</p>
            <p>Tour: ${event.tour.tenTour ?? 'Unknown Tour'}</p>
            <p>Thông tin người tham gia:</p>
            <ul>
              ${newBooking.map((p) => "<li>Tên: ${p["name"]}, SĐT: ${p["phone"]}</li>").join("\n")}
            </ul>
            ''';

          await mailer.send(mailerMessage, smtpServer);
          print('Email đã được gửi thành công');
          if (event.paymentMethod == 'VNPay') {
            final paymentUrl =
            await apiService.createVNPayPayment(booking.tourId, totalPrice);
            // Handle paymentUrl
          } else if (event.paymentMethod == 'Momo') {
            // Handle Momo payment
          } else if (event.paymentMethod == 'ZaloPay') {
            // Handle ZaloPay payment
          }

          if (vaiTro == 'KhachHang') {
            try {
              await apiService.addUserToChatGroup(event.tour.tourId ?? 0, userId);
            } catch (e) {
              print('Failed to add user to chat group: $e');
            }
          }

          emit(BookingFormState(
            listPerson: [
              {"name": TextEditingController(), "phone": TextEditingController()}
            ],
            bookings: newBookings,
            isSubmit: true,
            error: null,
            pageIndex: currentState.pageIndex,
            favorites: currentState.favorites,
            datTours: currentState.datTours,
          ));

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đặt tour thành công!')),
          );

          // Tải lại datTours sau khi đặt tour
          add(LoadDatToursEvent());
        } catch (e) {
          print("Lỗi khi đặt tour: $e");
          newError = "Không thể đặt tour: $e";
          emit(BookingFormState(
            listPerson: currentState.listPerson,
            bookings: newBookings,
            isSubmit: true,
            error: newError,
            pageIndex: currentState.pageIndex,
            favorites: currentState.favorites,
            datTours: currentState.datTours,
          ));
        }
      } else {
        emit(BookingFormState(
          listPerson: currentState.listPerson,
          bookings: currentState.bookings,
          isSubmit: false,
          error: newError,
          pageIndex: currentState.pageIndex,
          favorites: currentState.favorites,
          datTours: currentState.datTours,
        ));
      }
    }
  }

  void _onAddFavorite(AddFavoriteEvent event, Emitter<AppState> emit) {
    List<Tour> updatedFavorites = [];
    if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      updatedFavorites = List.from(currentState.favorites)..add(event.tour);
      emit(NavigateToHomeState(
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    } else if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      updatedFavorites = List.from(currentState.favorites)..add(event.tour);
      emit(AuthAuthenticated(
        currentState.token,
        ten_dang_nhap: currentState.ten_dang_nhap,
        ho_ten: currentState.ho_ten,
        email: currentState.email,
        so_dien_thoai: currentState.so_dien_thoai,
        vai_tro: currentState.vai_tro,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        userId: currentState.userId,
        datTours: currentState.datTours,
        fcmNotifications: currentState.fcmNotifications,
      ));
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      updatedFavorites = List.from(currentState.favorites)..add(event.tour);
      emit(BookingFormState(
        listPerson: currentState.listPerson,
        bookings: currentState.bookings,
        isSubmit: currentState.isSubmit,
        error: currentState.error,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      updatedFavorites = List.from(currentState.favorites)..add(event.tour);
      emit(ChatLoaded(
        chatGroup: currentState.chatGroup,
        messages: currentState.messages,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    } else if (state is TourAssignmentsLoaded) {
      final currentState = state as TourAssignmentsLoaded;
      updatedFavorites = List.from(currentState.favorites)..add(event.tour);
      emit(TourAssignmentsLoaded(
        assignments: currentState.assignments,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    }
  }

  void _onRemoveFavorite(RemoveFavoriteEvent event, Emitter<AppState> emit) {
    List<Tour> updatedFavorites = [];
    if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      updatedFavorites = List.from(currentState.favorites)
        ..removeWhere((t) => t.tourId == event.tour.tourId);
      emit(NavigateToHomeState(
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    } else if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      updatedFavorites = List.from(currentState.favorites)
        ..removeWhere((t) => t.tourId == event.tour.tourId);
      emit(AuthAuthenticated(
        currentState.token,
        ten_dang_nhap: currentState.ten_dang_nhap,
        ho_ten: currentState.ho_ten,
        email: currentState.email,
        so_dien_thoai: currentState.so_dien_thoai,
        vai_tro: currentState.vai_tro,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        userId: currentState.userId,
        datTours: currentState.datTours,
        fcmNotifications: currentState.fcmNotifications,

      ));
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      updatedFavorites = List.from(currentState.favorites)
        ..removeWhere((t) => t.tourId == event.tour.tourId);
      emit(BookingFormState(
        listPerson: currentState.listPerson,
        bookings: currentState.bookings,
        isSubmit: currentState.isSubmit,
        error: currentState.error,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      updatedFavorites = List.from(currentState.favorites)
        ..removeWhere((t) => t.tourId == event.tour.tourId);
      emit(ChatLoaded(
        chatGroup: currentState.chatGroup,
        messages: currentState.messages,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    } else if (state is TourAssignmentsLoaded) {
      final currentState = state as TourAssignmentsLoaded;
      updatedFavorites = List.from(currentState.favorites)
        ..removeWhere((t) => t.tourId == event.tour.tourId);
      emit(TourAssignmentsLoaded(
        assignments: currentState.assignments,
        pageIndex: currentState.pageIndex,
        favorites: updatedFavorites,
        datTours: currentState.datTours,
      ));
    }
  }

  Future<void> _onAddDatTour(
      AddDatTourEvent event, Emitter<AppState> emit) async {
    List<DatTourExtended> updatedDatTours = [];
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      updatedDatTours = List.from(currentState.datTours)
        ..add(DatTourExtended(
          datTour: event.datTour,
          tourInfo: event.tourInfo,
          participants: event.participants,
          transactionId: event.transactionId,
          bankCode: event.bankCode,
          payDate: event.payDate,
          totalPrice: event.totalPrice,
        ));
      emit(AuthAuthenticated(
        currentState.token,
        ten_dang_nhap: currentState.ten_dang_nhap,
        ho_ten: currentState.ho_ten,
        email: currentState.email,
        so_dien_thoai: currentState.so_dien_thoai,
        vai_tro: currentState.vai_tro,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        userId: currentState.userId,
        datTours: updatedDatTours,
        fcmNotifications: currentState.fcmNotifications,
      ));
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      updatedDatTours = List.from(currentState.datTours)
        ..add(DatTourExtended(
          datTour: event.datTour,
          tourInfo: event.tourInfo,
          participants: event.participants,
          transactionId: event.transactionId,
          bankCode: event.bankCode,
          payDate: event.payDate,
          totalPrice: event.totalPrice,
        ));
      emit(NavigateToHomeState(
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      updatedDatTours = List.from(currentState.datTours)
        ..add(DatTourExtended(
          datTour: event.datTour,
          tourInfo: event.tourInfo,
          participants: event.participants,
          transactionId: event.transactionId,
          bankCode: event.bankCode,
          payDate: event.payDate,
          totalPrice: event.totalPrice,
        ));
      emit(BookingFormState(
        listPerson: currentState.listPerson,
        bookings: currentState.bookings,
        isSubmit: currentState.isSubmit,
        error: currentState.error,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      updatedDatTours = List.from(currentState.datTours)
        ..add(DatTourExtended(
          datTour: event.datTour,
          tourInfo: event.tourInfo,
          participants: event.participants,
          transactionId: event.transactionId,
          bankCode: event.bankCode,
          payDate: event.payDate,
          totalPrice: event.totalPrice,
        ));
      emit(ChatLoaded(
        chatGroup: currentState.chatGroup,
        messages: currentState.messages,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    } else if (state is TourAssignmentsLoaded) {
      final currentState = state as TourAssignmentsLoaded;
      updatedDatTours = List.from(currentState.datTours)
        ..add(DatTourExtended(
          datTour: event.datTour,
          tourInfo: event.tourInfo,
          participants: event.participants,
          transactionId: event.transactionId,
          bankCode: event.bankCode,
          payDate: event.payDate,
          totalPrice: event.totalPrice,
        ));
      emit(TourAssignmentsLoaded(
        assignments: currentState.assignments,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    }
  }

  Future<void> _onLoadDatTours(LoadDatToursEvent event, Emitter<AppState> emit) async {
    int? userId;
    String? token;
    print('Handling LoadDatToursEvent for userId: $userId');
    try {
      if (state is AuthAuthenticated) {
        final authState = state as AuthAuthenticated;
        userId = authState.userId;
        token = authState.token;
      } else {
        final authInfo = await apiService.getCurrentUserInfo();
        userId = authInfo?['userId'] as int?;
        token = authInfo?['token'] as String?;
      }
      if (userId == null || token == null) {
        print('No userId or token found, cannot load datTours');
        emit(BookingError('Không tìm thấy thông tin người dùng đã xác thực'));
        return;
      }
      print('Loading datTours for userId: $userId');
      emit(BookingLoading());
      final dynamicList = await apiService.getBookings(userId);
      print('API response from api/booking/my-bookings/$userId: $dynamicList');
      final datTours = dynamicList.map((json) {
        try {
          return DatTourExtended.fromJson(json);
        } catch (e) {
          print('Error parsing DatTourExtended: $e, JSON: $json');
          rethrow;
        }
      }).toList();
      print('Loaded datTours: ${datTours.length} items, IDs: ${datTours.map((dt) => dt.datTour.datTourId).toList()}');
      if (state is AuthAuthenticated) {
        final currentState = state as AuthAuthenticated;
        emit(AuthAuthenticated(
          currentState.token,
          ten_dang_nhap: currentState.ten_dang_nhap,
          ho_ten: currentState.ho_ten,
          email: currentState.email,
          so_dien_thoai: currentState.so_dien_thoai,
          vai_tro: currentState.vai_tro,
          pageIndex: currentState.pageIndex,
          favorites: currentState.favorites,
          userId: currentState.userId,
          datTours: datTours,
          fcmNotifications: currentState.fcmNotifications,
        ));
      } else if (state is NavigateToHomeState) {
        final currentState = state as NavigateToHomeState;
        emit(NavigateToHomeState(
          pageIndex: currentState.pageIndex,
          favorites: currentState.favorites,
          datTours: datTours,
        ));
      } else if (state is BookingFormState) {
        final currentState = state as BookingFormState;
        emit(BookingFormState(
          listPerson: currentState.listPerson,
          bookings: currentState.bookings,
          isSubmit: currentState.isSubmit,
          error: currentState.error,
          pageIndex: currentState.pageIndex,
          favorites: currentState.favorites,
          datTours: datTours,
        ));
      } else {
        print('Unhandled state for LoadDatToursEvent: ${state.runtimeType}');
        emit(BookingError('Trạng thái không hỗ trợ tải tour đã đặt'));
      }
    } catch (e) {
      print('Error loading datTours: $e');
      emit(BookingError('Lỗi tải tour đã đặt: $e'));
    }
  }

  void _onRemoveDatTour(RemoveDatTourEvent event, Emitter<AppState> emit) {
    List<DatTourExtended> updatedDatTours = [];
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      updatedDatTours = List.from(currentState.datTours)
        ..removeWhere(
            (datTour) => datTour.datTour.datTourId == event.datTourId);
      emit(AuthAuthenticated(
        currentState.token,
        ten_dang_nhap: currentState.ten_dang_nhap,
        ho_ten: currentState.ho_ten,
        email: currentState.email,
        so_dien_thoai: currentState.so_dien_thoai,
        vai_tro: currentState.vai_tro,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        userId: currentState.userId,
        datTours: updatedDatTours,
        fcmNotifications: currentState.fcmNotifications,
      ));
    } else if (state is NavigateToHomeState) {
      final currentState = state as NavigateToHomeState;
      updatedDatTours = List.from(currentState.datTours)
        ..removeWhere(
            (datTour) => datTour.datTour.datTourId == event.datTourId);
      emit(NavigateToHomeState(
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    } else if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      updatedDatTours = List.from(currentState.datTours)
        ..removeWhere(
            (datTour) => datTour.datTour.datTourId == event.datTourId);
      emit(BookingFormState(
        listPerson: currentState.listPerson,
        bookings: currentState.bookings,
        isSubmit: currentState.isSubmit,
        error: currentState.error,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    } else if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      updatedDatTours = List.from(currentState.datTours)
        ..removeWhere(
            (datTour) => datTour.datTour.datTourId == event.datTourId);
      emit(ChatLoaded(
        chatGroup: currentState.chatGroup,
        messages: currentState.messages,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    } else if (state is TourAssignmentsLoaded) {
      final currentState = state as TourAssignmentsLoaded;
      updatedDatTours = List.from(currentState.datTours)
        ..removeWhere(
            (datTour) => datTour.datTour.datTourId == event.datTourId);
      emit(TourAssignmentsLoaded(
        assignments: currentState.assignments,
        pageIndex: currentState.pageIndex,
        favorites: currentState.favorites,
        datTours: updatedDatTours,
      ));
    }
  }

  Future<void> _onAppLogin(AppLoginEvent event, Emitter<AppState> emit) async {
    emit(AuthLoading());
    try {
      final String token = event.token;
      if (token.isEmpty) {
        emit(AuthError('No valid token provided'));
        return;
      }

      if (event.userId == null) {
        emit(AuthError('No valid userId provided'));
        return;
      }

      apiService.setToken(
        token,
        userId: event.userId,
        vaiTro: event.vai_tro,
        ten_dang_nhap: event.ten_dang_nhap,
        ho_ten: event.ho_ten,
        email: event.email ?? '',
        so_dien_thoai: event.so_dien_thoai,
      );

      List<DatTourExtended> datTours = [];
      try {
        final dynamicList = await apiService.getBookings(event.userId!); // Sửa ở đây
        print('API response for api/booking/my-bookings/${event.userId}: $dynamicList');
        datTours = dynamicList.map((json) => DatTourExtended.fromJson(json)).toList();
        print('Loaded datTours during AppLogin: ${datTours.length} items');
      } catch (e) {
        print('Failed to load datTours during AppLogin: $e');
      }

      emit(AuthAuthenticated(
        token,
        ten_dang_nhap: event.ten_dang_nhap,
        ho_ten: event.ho_ten,
        email: event.email ?? '',
        so_dien_thoai: event.so_dien_thoai,
        vai_tro: event.vai_tro,
        pageIndex: 0,
        favorites: state is BookingFormState ? (state as BookingFormState).favorites : [],
        userId: event.userId!,
        datTours: datTours,
        fcmNotifications: state is BookingFormState
            ? (state as BookingFormState).fcmNotifications
            : [],
      ));
    } catch (e) {
      emit(AuthError('Lỗi xác thực: $e'));
    }
  }
  Future<void> _onFetchChatGroup(
      FetchChatGroupEvent event, Emitter<AppState> emit) async {
    try {
      print('Fetching chat group for tourId: ${event.tourId}');
      final groupData = await apiService.getChatGroup(event.tourId.toString());
      print('Group data: $groupData');
      final chatGroup = ChatGroup.fromJson(groupData);
      print('Parsed chat group: $chatGroup');
      final messages =
      await apiService.fetchMessages(chatGroup.groupId, event.tourId);
      print('Messages: $messages');
      final messageList =
      messages.map((json) => ChatMessage.fromJson(json)).toList();
      print('Parsed messages: $messageList');
      List<Tour> favorites = [];
      List<DatTourExtended> datTours = [];
      int pageIndex = 0;
      Map<String, dynamic>? assignments;

      // State preservation logic
      if (state is AuthAuthenticated) {
        final currentState = state as AuthAuthenticated;
        favorites = currentState.favorites;
        datTours = currentState.datTours;
        pageIndex = currentState.pageIndex;
      } else if (state is NavigateToHomeState) {
        final currentState = state as NavigateToHomeState;
        favorites = currentState.favorites;
        datTours = currentState.datTours;
        pageIndex = currentState.pageIndex;
      } // ... other state checks

      emit(ChatLoaded(
        chatGroup: chatGroup,
        messages: messageList,
        pageIndex: pageIndex,
        favorites: favorites,
        datTours: datTours,
      ));
    } catch (e, stackTrace) {
      print('Error in FetchChatGroupEvent: $e, Stack: $stackTrace');
      emit(ChatError('Lỗi tải nhóm chat: $e'));
    }
  }
  Future<void> _onFetchMessages(
      FetchMessagesEvent event, Emitter<AppState> emit) async {
    emit(ChatLoading());
    try {
      final messages =
          await apiService.fetchMessages(event.groupId, event.tourId);
      final messageList =
          messages.map((json) => ChatMessage.fromJson(json)).toList();

      if (state is ChatLoaded) {
        final currentState = state as ChatLoaded;
        emit(ChatLoaded(
          chatGroup: currentState.chatGroup,
          messages: messageList,
          pageIndex: currentState.pageIndex,
          favorites: currentState.favorites,
          datTours: currentState.datTours,
        ));
      } else {
        emit(ChatError('Không thể cập nhật tin nhắn: Trạng thái không hợp lệ'));
      }
    } catch (e) {
      emit(ChatError('Lỗi khi tải tin nhắn: $e'));
    }
  }

  Future<void> _onSendMessage(
      SendMessageEvent event, Emitter<AppState> emit) async {
    try {
      await apiService.sendMessage(
          event.groupId, event.content, event.isNotification, event.tourId);
      if (state is ChatLoaded) {
        add(FetchMessagesEvent(event.groupId, tourId: event.tourId));
      }
    } catch (e) {
      emit(ChatError('Lỗi gửi tin nhắn: $e'));
    }
  }

  void _onNavigateToTicketScreen(
      NavigateToTicketScreenEvent event, Emitter<AppState> emit) {
    Navigator.pushNamed(event.context, '/ticket', arguments: event.newBookings);
  }

  @override
  Future<void> close() async {
    if (state is BookingFormState) {
      final currentState = state as BookingFormState;
      for (var person in currentState.listPerson) {
        person["name"]?.dispose();
        person["phone"]?.dispose();
      }
    }
    await super.close();
  }
}
