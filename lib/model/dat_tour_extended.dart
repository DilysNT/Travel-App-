import 'package:do_an/model/tour.dart';
import 'package:equatable/equatable.dart';

import 'dat_tour.dart';

class DatTourExtended extends Equatable {
  final DatTour datTour;
  final Tour tourInfo;
  final List<Map<String, String>> participants;
  final String transactionId;
  final String bankCode;
  final String payDate;
  final double totalPrice;
  final String status;
  final String? startDate; // Thêm trường startDate
  final String? endDate;   // Thêm trường endDate
  final String? departureLocation; // Thêm trường departureLocation

  const DatTourExtended({
    required this.datTour,
    required this.tourInfo,
    required this.participants,
    required this.transactionId,
    required this.bankCode,
    required this.payDate,
    required this.totalPrice,
    this.status = 'pending',
    this.startDate,
    this.endDate,
    this.departureLocation,
  });

  Map<String, dynamic> toJson() {
    return {
      'datTour': datTour.toJson(),
      'tourInfo': tourInfo.toJson(),
      'participants': participants,
      'transactionId': transactionId,
      'bankCode': bankCode,
      'payDate': payDate,
      'totalPrice': totalPrice,
      'status': status,
      'startDate': startDate,
      'endDate': endDate,
      'departureLocation': departureLocation,
    };
  }

  factory DatTourExtended.fromJson(Map<String, dynamic> json) {
    final datTourJson = json['datTour'] ?? json;
    final tourJson = datTourJson['tour'] ?? {};

    return DatTourExtended(
      datTour: DatTour.fromJson(datTourJson),
      tourInfo: Tour.fromJson(tourJson),
      participants: [], // Endpoint không trả về participants
      transactionId: datTourJson['transaction_id']?.toString() ?? '',
      bankCode: datTourJson['bank_code']?.toString() ?? '',
      payDate: datTourJson['pay_date']?.toString() ?? '',
      totalPrice: double.parse(datTourJson['tong_tien']?.toString() ?? '0.0'),
      status: datTourJson['trang_thai_don'] == 'DaXacNhan' ? 'completed' : 'pending',
      startDate: datTourJson['start_date']?.toString(), // Thêm từ JSON
      endDate: datTourJson['end_date']?.toString(),     // Thêm từ JSON
      departureLocation: datTourJson['departure_location']?.toString(), // Thêm từ JSON
    );
  }

  DatTourExtended copyWith({
    DatTour? datTour,
    Tour? tourInfo,
    List<Map<String, String>>? participants,
    String? transactionId,
    String? bankCode,
    String? payDate,
    double? totalPrice,
    String? status,
    String? startDate,
    String? endDate,
    String? departureLocation,
  }) {
    return DatTourExtended(
      datTour: datTour ?? this.datTour,
      tourInfo: tourInfo ?? this.tourInfo,
      participants: participants ?? this.participants,
      transactionId: transactionId ?? this.transactionId,
      bankCode: bankCode ?? this.bankCode,
      payDate: payDate ?? this.payDate,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      departureLocation: departureLocation ?? this.departureLocation,
    );
  }

  @override
  List<Object?> get props => [
    datTour,
    tourInfo,
    participants,
    transactionId,
    bankCode,
    payDate,
    totalPrice,
    status,
    startDate,
    endDate,
    departureLocation,
  ];
}