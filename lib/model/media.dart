class MediaTour {
  final int id;
  final int tourId;
  final String imageUrl;

  MediaTour({
    required this.id,
    required this.tourId,
    required this.imageUrl,
  });

  factory MediaTour.fromJson(Map<String, dynamic> json) {
    String urlMedia = json['url_media'].toString().trim();
    // Ensure the URL starts with /uploads/
    if (!urlMedia.startsWith('/uploads/')) {
      if (urlMedia.startsWith('uploads/')) {
        urlMedia = '/$urlMedia';
      } else {
        urlMedia = '/uploads/$urlMedia';
      }
    }
    print('Transformed media URL: $urlMedia'); // Debug log
    return MediaTour(
      id: json['media_id'] ?? 0,
      tourId: json['tour_id'] ?? 0,
      imageUrl: urlMedia, // Store relative path, e.g., /uploads/da_lat3.jpeg
    );
  }

  String get urlMedia => imageUrl;

  String? get loaiMedia => null;
}