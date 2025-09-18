import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../model/tour.dart';
import '../model/dat_tour.dart';

abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => [];
}

// Intro Events
class NavigateToLoginEvent extends AppEvent {}

class NavigateToRegisterEvent extends AppEvent {}

class NavigateToHomeAsGuestEvent extends AppEvent {}

// Auth Events
class LoginEvent extends AppEvent {
  final String ten_dang_nhap;
  final String mat_khau;

  const LoginEvent({required this.ten_dang_nhap, required this.mat_khau});

  @override
  List<Object?> get props => [ten_dang_nhap, mat_khau];
}

class AppLoginEvent extends AppEvent {
  final int userId;
  final String token;
  final String ten_dang_nhap;
  final String ho_ten;
  final String? email;
  final String so_dien_thoai;
  final String vai_tro;

  const AppLoginEvent({
    required this.userId,
    required this.token,
    required this.ten_dang_nhap,
    required this.ho_ten,
    this.email,
    required this.so_dien_thoai,
    required this.vai_tro,
  });

  @override
  List<Object?> get props =>
      [userId, token, ten_dang_nhap, ho_ten, email, so_dien_thoai, vai_tro];
}

class GoogleSignInEvent extends AppEvent {
  final int userId;
  final String token;
  final String ten_dang_nhap;
  final String ho_ten;
  final String? email;
  final String so_dien_thoai;
  final String vai_tro;

  const GoogleSignInEvent({
    required this.userId,
    required this.token,
    required this.ten_dang_nhap,
    required this.ho_ten,
    this.email,
    required this.so_dien_thoai,
    required this.vai_tro,
  });

  @override
  List<Object?> get props =>
      [userId, token, ten_dang_nhap, ho_ten, email, so_dien_thoai, vai_tro];
}

class EmailVerificationLoginEvent extends AppEvent {
  final String email;
  final String code;

  const EmailVerificationLoginEvent({required this.email, required this.code});

  @override
  List<Object?> get props => [email, code];
}

class EmailVerificationRegisterEvent extends AppEvent {
  final String email;
  final String code;
  final String ten_dang_nhap;
  final String ho_ten;
  final String so_dien_thoai;

  const EmailVerificationRegisterEvent({
    required this.email,
    required this.code,
    required this.ten_dang_nhap,
    required this.ho_ten,
    required this.so_dien_thoai,
  });

  @override
  List<Object?> get props =>
      [email, code, ten_dang_nhap, ho_ten, so_dien_thoai];
}

class RegisterEvent extends AppEvent {
  final String ten_dang_nhap;
  final String ho_ten;
  final String email;
  final String so_dien_thoai;
  final String mat_khau;

  const RegisterEvent({
    required this.ten_dang_nhap,
    required this.ho_ten,
    required this.email,
    required this.so_dien_thoai,
    required this.mat_khau,
  });

  @override
  List<Object?> get props =>
      [ten_dang_nhap, ho_ten, email, so_dien_thoai, mat_khau];
}

class LogoutEvent extends AppEvent {}

// Navigation Events
class ChangePageEvent extends AppEvent {
  final int pageIndex;

  const ChangePageEvent(this.pageIndex);

  @override
  List<Object?> get props => [pageIndex];
}

// Tour Events
class SearchToursEvent extends AppEvent {
  final String? destination;
  final String? departure;
  final String? tourGroup;
  final double? minPrice;
  final double? maxPrice;
  final int? duration;

  const SearchToursEvent({
    this.destination,
    this.departure,
    this.tourGroup,
    this.minPrice,
    this.maxPrice,
    this.duration,
  });

  @override
  List<Object?> get props =>
      [destination, departure, tourGroup, minPrice, maxPrice, duration];
}

// Booking Events
class CreateBookingEvent extends AppEvent {
  final int userId;
  final int tourId;
  final DateTime? departureDate;
  final int adultQuantity;
  final int childQuantity;
  final String paymentMethod;
  final double totalPrice;

  const CreateBookingEvent({
    required this.userId,
    required this.tourId,
    required this.departureDate,
    required this.adultQuantity,
    required this.childQuantity,
    required this.paymentMethod,
    required this.totalPrice,
  });

  @override
  List<Object?> get props => [
        userId,
        tourId,
        departureDate,
        adultQuantity,
        childQuantity,
        paymentMethod,
        totalPrice
      ];
}

class AddPersonEvent extends AppEvent {}

class RemovePersonEvent extends AppEvent {}

class SubmitBookingEvent extends AppEvent {
  final BuildContext context;
  final List<Map<String, String>> participants;
  final Tour tour;
  final String? paymentMethod;
  final int childQuantity;
  final DateTime? selectedDepartureDate;

  const SubmitBookingEvent({
    required this.context,
    required this.participants,
    required this.tour,
    this.paymentMethod,
    required this.childQuantity,
    this.selectedDepartureDate,
  });

  @override
  List<Object?> get props => [
        context,
        participants,
        tour,
        paymentMethod,
        childQuantity,
        selectedDepartureDate
      ];
}

class NavigateToTicketScreenEvent extends AppEvent {
  final BuildContext context;
  final List<List<Map<String, String>>> newBookings;

  const NavigateToTicketScreenEvent(this.context, {required this.newBookings});

  @override
  List<Object?> get props => [context, newBookings];
}

// Favorite Events
class AddFavoriteEvent extends AppEvent {
  final Tour tour;

  const AddFavoriteEvent(this.tour);

  @override
  List<Object?> get props => [tour];
}

class RemoveFavoriteEvent extends AppEvent {
  final Tour tour;

  const RemoveFavoriteEvent(this.tour);

  @override
  List<Object?> get props => [tour];
}

// DatTour Events
class AddDatTourEvent extends AppEvent {
  final DatTour datTour;
  final Tour tourInfo;
  final List<Map<String, String>> participants;
  final String transactionId;
  final String bankCode;
  final String payDate;
  final double totalPrice;

  const AddDatTourEvent({
    required this.datTour,
    required this.tourInfo,
    required this.participants,
    required this.transactionId,
    required this.bankCode,
    required this.payDate,
    required this.totalPrice,
  });

  @override
  List<Object?> get props => [
        datTour,
        tourInfo,
        participants,
        transactionId,
        bankCode,
        payDate,
        totalPrice
      ];
}

class LoadDatToursEvent extends AppEvent {}

class RemoveDatTourEvent extends AppEvent {
  final int datTourId;

  const RemoveDatTourEvent(this.datTourId);

  @override
  List<Object?> get props => [datTourId];
}

// Chat Events
class FetchChatGroupEvent extends AppEvent {
  final int tourId;

  const FetchChatGroupEvent(this.tourId);

  @override
  List<Object?> get props => [tourId];
}

class FetchMessagesEvent extends AppEvent {
  final int groupId;
  final int tourId;

  const FetchMessagesEvent(this.groupId, {required this.tourId});

  @override
  List<Object?> get props => [groupId, tourId];
}

class SendMessageEvent extends AppEvent {
  final int groupId;
  final String content;
  final bool isNotification;
  final int tourId;

  const SendMessageEvent({
    required this.groupId,
    required this.content,
    required this.isNotification,
    required this.tourId,
  });

  @override
  List<Object?> get props => [groupId, content, isNotification, tourId];
}

// Tour Assignment Events
class NavigateToAssignedEvent extends AppEvent {
  const NavigateToAssignedEvent();

  @override
  List<Object?> get props => [];
}

class FetchTourAssignmentsEvent extends AppEvent {
  final int userId;

  const FetchTourAssignmentsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
class UpdateProfileEvent extends AppEvent {
  final String hoTen;
  final String? email;
  final String soDienThoai;

  const UpdateProfileEvent({
    required this.hoTen,
    this.email,
    required this.soDienThoai,
  });

  @override
  List<Object?> get props => [hoTen, email, soDienThoai];
}
class LoadDatTourDetailEvent extends AppEvent {
  final String datTourId; // Sửa thành String

  const LoadDatTourDetailEvent(this.datTourId);

  @override
  List<Object?> get props => [datTourId];
}

// Check-In Events
// Trong app_event.dart
class SendCheckInRequestEvent extends AppEvent {
  final String datTourId;
  final int tourId;
  final int nguoiDungId;
  final BuildContext context; // Added context

  const SendCheckInRequestEvent({
    required this.datTourId,
    required this.tourId,
    required this.nguoiDungId,
    required this.context,
  });

  @override
  List<Object?> get props => [datTourId, tourId, nguoiDungId, context];
}

class ConfirmCheckInEvent extends AppEvent {
  final String datTourId;
  final String diemDanhId; // Add this
  final int tourId;
  final BuildContext context;

  const ConfirmCheckInEvent({
    required this.datTourId,
    required this.diemDanhId,
    required this.tourId,
    required this.context,
  });

  @override
  List<Object?> get props => [datTourId, diemDanhId, tourId, context];
}
class FetchNotificationsEvent extends AppEvent {
  final int userId;
  final String? datTourId; // Thay int? bằng String?

  const FetchNotificationsEvent(this.userId, {this.datTourId});

  @override
  List<Object?> get props => [userId, datTourId];
}

class MarkNotificationAsReadEvent extends AppEvent {
  final int notificationId;
  MarkNotificationAsReadEvent(this.notificationId);
}
class AddFcmNotificationEvent extends AppEvent {
  final Map<String, dynamic> notification;

  const AddFcmNotificationEvent(this.notification);

  @override
  List<Object?> get props => [notification];
}
class GuideNotificationEvent extends AppEvent {
  final String datTourId;
  final int tourId;
  final String diemDanhId;
  final String userName;

  const GuideNotificationEvent({
    required this.datTourId,
    required this.tourId,
    required this.diemDanhId,
    required this.userName,
  });

  @override
  List<Object?> get props => [datTourId, tourId, diemDanhId, userName];
}
class AppStartedEvent extends AppEvent {}