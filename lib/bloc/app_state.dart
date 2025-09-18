import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../model/thong_bao.dart';
import '../model/tour.dart';
import '../model/dat_tour_extended.dart';
import 'app_event.dart';

abstract class AppState extends Equatable {
  const AppState();

  @override
  List<Object?> get props => [];
}

// Chat Models
class ChatGroup extends Equatable {
  final int groupId;
  final int tourId;
  final String groupName;
  final List<Map<String, dynamic>> members;

  const ChatGroup({
    required this.groupId,
    required this.tourId,
    required this.groupName,
    required this.members,
  });

  factory ChatGroup.fromJson(Map<String, dynamic> json) {
    return ChatGroup(
      groupId: json['group_id'] as int,
      tourId: json['tour_id'] as int,
      groupName: json['group_name'] as String,
      members: List<Map<String, dynamic>>.from(json['members'] ?? []),
    );
  }

  @override
  List<Object?> get props => [groupId, tourId, groupName, members];
}

class ChatMessage extends Equatable {
  final int messageId;
  final int groupId;
  final int senderId;
  final String content;
  final bool isNotification;
  final String thoiGianGui;

  const ChatMessage({
    required this.messageId,
    required this.groupId,
    required this.senderId,
    required this.content,
    required this.isNotification,
    required this.thoiGianGui,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      messageId: json['message_id'] as int,
      groupId: json['group_id'] as int,
      senderId: json['sender_id'] as int,
      content: json['content'] as String,
      isNotification: (json['is_notification'] is bool)
          ? json['is_notification'] as bool
          : (json['is_notification'] == 1),
      thoiGianGui: json['thoi_gian_gui'] as String,
    );
  }

  @override
  List<Object?> get props =>
      [messageId, groupId, senderId, content, isNotification, thoiGianGui];
}

// Navigation States
class NavigateToLoginState extends AppState {}

class NavigateToRegisterState extends AppState {}

class NavigateToHomeState extends AppState {
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final List<Map<String, dynamic>> fcmNotifications;

  const NavigateToHomeState({
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.fcmNotifications = const [],
  });

  NavigateToHomeState copyWith({
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return NavigateToHomeState(
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [pageIndex, favorites, datTours, fcmNotifications];
}

// Auth States
class AuthInitial extends AppState {}

class AuthLoading extends AppState {}

class AuthAuthenticated extends AppState {
  final String token;
  final String ten_dang_nhap;
  final String ho_ten;
  final String email;
  final String so_dien_thoai;
  final String vai_tro;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final int userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const AuthAuthenticated(
      this.token, {
        required this.ten_dang_nhap,
        required this.ho_ten,
        required this.email,
        required this.so_dien_thoai,
        required this.vai_tro,
        required this.pageIndex,
        required this.favorites,
        required this.datTours,
        required this.userId,
        required this.fcmNotifications,
      });

  AuthAuthenticated copyWith({
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return AuthAuthenticated(
      token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    pageIndex,
    favorites,
    datTours,
    userId,
    fcmNotifications,
  ];
}

class AuthUnauthenticated extends AppState {
  const AuthUnauthenticated();

  @override
  List<Object?> get props => [];
}

class AuthError extends AppState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Tour States
class TourInitial extends AppState {}

class TourLoading extends AppState {}

class TourLoaded extends AppState {
  final List<Tour> tours;

  const TourLoaded(this.tours);

  @override
  List<Object?> get props => [tours];
}

class TourError extends AppState {
  final String message;

  const TourError(this.message);

  @override
  List<Object?> get props => [message];
}

// Booking States
class BookingInitial extends AppState {}

class BookingLoading extends AppState {}

class BookingSuccess extends AppState {}

class BookingError extends AppState {
  final String message;

  const BookingError(this.message);

  @override
  List<Object?> get props => [message];
}

// Booking Form State
class BookingFormState extends AppState {
  final List<Map<String, TextEditingController>> listPerson;
  final List<List<Map<String, String>>> bookings;
  final bool isSubmit;
  final String? error;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final List<Map<String, dynamic>> fcmNotifications;

  const BookingFormState({
    required this.listPerson,
    required this.bookings,
    required this.isSubmit,
    this.error,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.fcmNotifications = const [],
  });

  BookingFormState copyWith({
    List<Map<String, TextEditingController>>? listPerson,
    List<List<Map<String, String>>>? bookings,
    bool? isSubmit,
    String? error,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return BookingFormState(
      listPerson: listPerson ?? this.listPerson,
      bookings: bookings ?? this.bookings,
      isSubmit: isSubmit ?? this.isSubmit,
      error: error ?? this.error,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props =>
      [listPerson, bookings, isSubmit, error, pageIndex, favorites, datTours, fcmNotifications];
}

// Chat States
class ChatInitial extends AppState {}

class ChatLoading extends AppState {}

class ChatLoaded extends AppState {
  final ChatGroup chatGroup;
  final List<ChatMessage> messages;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final List<Map<String, dynamic>> fcmNotifications;

  const ChatLoaded({
    required this.chatGroup,
    required this.messages,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.fcmNotifications = const [],
  });

  ChatLoaded copyWith({
    ChatGroup? chatGroup,
    List<ChatMessage>? messages,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return ChatLoaded(
      chatGroup: chatGroup ?? this.chatGroup,
      messages: messages ?? this.messages,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props =>
      [chatGroup, messages, pageIndex, favorites, datTours, fcmNotifications];
}

class ChatError extends AppState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}

// Tour Assignment States
class TourAssignmentsLoading extends AppState {
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const TourAssignmentsLoading({
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  TourAssignmentsLoading copyWith({
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return TourAssignmentsLoading(
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class TourAssignmentsLoaded extends AppState {
  final Map<String, dynamic> assignments;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const TourAssignmentsLoaded({
    required this.assignments,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  TourAssignmentsLoaded copyWith({
    Map<String, dynamic>? assignments,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return TourAssignmentsLoaded(
      assignments: assignments ?? this.assignments,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    assignments,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];

  @override
  String toString() => 'TourAssignmentsLoaded(userId: $userId, ho_ten: $ho_ten, email: $email, so_dien_thoai: $so_dien_thoai, vai_tro: $vai_tro)';
}

class TourAssignmentsError extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const TourAssignmentsError({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  TourAssignmentsError copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return TourAssignmentsError(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    message,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

// DatTour Detail States
class DatTourDetailLoading extends AppState {
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final List<Map<String, dynamic>> fcmNotifications;

  const DatTourDetailLoading({
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.fcmNotifications = const [],
  });

  DatTourDetailLoading copyWith({
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return DatTourDetailLoading(
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [pageIndex, favorites, datTours, fcmNotifications];
}

class DatTourDetailLoaded extends AppState {
  final DatTourExtended datTourDetail;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final List<Map<String, dynamic>> fcmNotifications;

  const DatTourDetailLoaded({
    required this.datTourDetail,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.fcmNotifications = const [],
  });

  DatTourDetailLoaded copyWith({
    DatTourExtended? datTourDetail,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return DatTourDetailLoaded(
      datTourDetail: datTourDetail ?? this.datTourDetail,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [datTourDetail, pageIndex, favorites, datTours, fcmNotifications];
}

class DatTourDetailError extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final List<Map<String, dynamic>> fcmNotifications;

  const DatTourDetailError({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.fcmNotifications = const [],
  });

  DatTourDetailError copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return DatTourDetailError(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [message, pageIndex, favorites, datTours, fcmNotifications];
}

// Check-In States
class CheckInLoading extends AppState {
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const CheckInLoading({
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  CheckInLoading copyWith({
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return CheckInLoading(
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class CheckInSuccess extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const CheckInSuccess({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  CheckInSuccess copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return CheckInSuccess(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    message,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class CheckInError extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const CheckInError({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  CheckInError copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return CheckInError(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    message,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

// Notification States
class NotificationsLoading extends AppState {
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const NotificationsLoading({
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  NotificationsLoading copyWith({
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return NotificationsLoading(
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class NotificationsLoaded extends AppState {
  final List<ThongBao> notifications;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const NotificationsLoaded({
    required this.notifications,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  NotificationsLoaded copyWith({
    List<ThongBao>? notifications,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return NotificationsLoaded(
      notifications: notifications ?? this.notifications,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    notifications,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class NotificationsError extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const NotificationsError({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  NotificationsError copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return NotificationsError(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    message,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

// Guide Notification States
class GuideNotificationLoading extends AppState {
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const GuideNotificationLoading({
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  GuideNotificationLoading copyWith({
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return GuideNotificationLoading(
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class GuideNotificationSuccess extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const GuideNotificationSuccess({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  GuideNotificationSuccess copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return GuideNotificationSuccess(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    message,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}

class GuideNotificationError extends AppState {
  final String message;
  final int pageIndex;
  final List<Tour> favorites;
  final List<DatTourExtended> datTours;
  final String? token;
  final String? ten_dang_nhap;
  final String? ho_ten;
  final String? email;
  final String? so_dien_thoai;
  final String? vai_tro;
  final int? userId;
  final List<Map<String, dynamic>> fcmNotifications;

  const GuideNotificationError({
    required this.message,
    this.pageIndex = 0,
    this.favorites = const [],
    this.datTours = const [],
    this.token,
    this.ten_dang_nhap,
    this.ho_ten,
    this.email,
    this.so_dien_thoai,
    this.vai_tro,
    this.userId,
    this.fcmNotifications = const [],
  });

  GuideNotificationError copyWith({
    String? message,
    int? pageIndex,
    List<Tour>? favorites,
    List<DatTourExtended>? datTours,
    String? token,
    String? ten_dang_nhap,
    String? ho_ten,
    String? email,
    String? so_dien_thoai,
    String? vai_tro,
    int? userId,
    List<Map<String, dynamic>>? fcmNotifications,
  }) {
    return GuideNotificationError(
      message: message ?? this.message,
      pageIndex: pageIndex ?? this.pageIndex,
      favorites: favorites ?? this.favorites,
      datTours: datTours ?? this.datTours,
      token: token ?? this.token,
      ten_dang_nhap: ten_dang_nhap ?? this.ten_dang_nhap,
      ho_ten: ho_ten ?? this.ho_ten,
      email: email ?? this.email,
      so_dien_thoai: so_dien_thoai ?? this.so_dien_thoai,
      vai_tro: vai_tro ?? this.vai_tro,
      userId: userId ?? this.userId,
      fcmNotifications: fcmNotifications ?? this.fcmNotifications,
    );
  }

  @override
  List<Object?> get props => [
    message,
    pageIndex,
    favorites,
    datTours,
    token,
    ten_dang_nhap,
    ho_ten,
    email,
    so_dien_thoai,
    vai_tro,
    userId,
    fcmNotifications,
  ];
}