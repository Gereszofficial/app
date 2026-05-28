class ProfessionalService {
  final String name;
  final String? description;
  final double priceFrom;
  final String unit;

  const ProfessionalService({
    required this.name,
    this.description,
    required this.priceFrom,
    this.unit = 'óra',
  });
}

class Professional {
  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String avatarUrl;
  final String? coverUrl;
  final double rating;
  final int reviewCount;
  final double lat;
  final double lng;
  final bool isOnline;
  final bool isVerified;
  final String bio;
  final List<ProfessionalService> services;
  final List<String> galleryUrls;
  final int yearsOfExperience;
  final double completedJobs;

  const Professional({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.avatarUrl,
    this.coverUrl,
    required this.rating,
    required this.reviewCount,
    required this.lat,
    required this.lng,
    this.isOnline = true,
    this.isVerified = false,
    required this.bio,
    required this.services,
    this.galleryUrls = const [],
    this.yearsOfExperience = 3,
    this.completedJobs = 0,
  });

  double distanceKm(double userLat, double userLng) {
    final dLat = (lat - userLat).abs();
    final dLng = (lng - userLng).abs();
    return ((dLat + dLng) * 111).roundToDouble() / 10;
  }
}
