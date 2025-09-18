import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> notifications;
  final List<Map<String, dynamic>>? itinerary;
  final DateTime? tourStartDate;
  final int tourId;

  const NotificationsScreen({
    super.key,
    required this.notifications,
    this.itinerary,
    this.tourStartDate,
    required this.tourId,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    print('Notifications input: ${widget.notifications}');
    print('Itinerary input: ${widget.itinerary}');
    print('Tour start date input: ${widget.tourStartDate}');
    print('Tour ID: ${widget.tourId}');

    final effectiveNotifications = widget.notifications.isNotEmpty
        ? widget.notifications
        : _generateNotificationsFromItinerary();

    print('Generated notifications: $effectiveNotifications');

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      "Thông báo lịch trình",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
          ),
          Positioned.fill(
            top: 100,
            child: _buildNotificationsTab(effectiveNotifications),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab(List<Map<String, dynamic>> effectiveNotifications) {
    if (effectiveNotifications.isEmpty) {
      return const Center(child: Text('Không có lịch trình sắp tới'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: effectiveNotifications.length,
      itemBuilder: (context, index) {
        final item = effectiveNotifications[index];
        final title = item['tieu_de'] ?? 'Không xác định';
        final time = item['gio'] ?? 'Chưa xác định';
        final ngay = item['ngay'] ?? 'Chưa xác định';

        DateTime scheduleDateTime;
        try {
          scheduleDateTime = DateFormat('dd/MM/yyyy HH:mm').parse('$ngay $time');
        } catch (e) {
          print('Error parsing date: $e');
          scheduleDateTime = DateTime.now();
        }
        final now = DateTime.now();
        final difference = scheduleDateTime.difference(now);
        final timeRemaining = difference.inHours > 0
            ? 'Còn ${difference.inHours} giờ'
            : difference.inMinutes > 0
            ? 'Còn ${difference.inMinutes} phút'
            : 'Đã bắt đầu';

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ListTile(
            leading: const Icon(Icons.notifications_active, color: Colors.blue),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Ngày $ngay - $time ($timeRemaining)'),
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _generateNotificationsFromItinerary() {
    if (widget.itinerary == null || widget.itinerary!.isEmpty || widget.tourStartDate == null) {
      print('Cannot generate notifications: itinerary=${widget.itinerary}, tourStartDate=${widget.tourStartDate}');
      return [];
    }

    final List<Map<String, dynamic>> generatedNotifications = [];
    for (var item in widget.itinerary!) {
      final day = item['ngay'] as int?;
      final title = item['tieu_de'] as String?;
      final time = item['gio'] as String?;

      if (day != null && title != null && time != null) {
        final scheduleDate = widget.tourStartDate!.add(Duration(days: day - 1));
        final formattedDate = DateFormat('dd/MM/yyyy').format(scheduleDate);

        generatedNotifications.add({
          'tieu_de': title,
          'gio': time,
          'ngay': formattedDate,
        });
      }
    }

    return generatedNotifications;
  }
}