enum RequestType { instant, scheduled }
enum RequestStatus {
  draft,
  searching,
  accepted,
  otherTimeSuggested,
  onTheWay,
  arrived,
  inProgress,
  completed,
  cancelled,
}
enum UrgencyLevel { flexible, withinHour, rightNow }

class ServiceRequest {
  final String id;
  final String customerId;
  final String? professionalId;
  final String categoryId;
  final String categoryName;
  final String description;
  final RequestType type;
  final RequestStatus status;
  final UrgencyLevel urgency;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final double? price;
  final String? customerName;
  final String? customerAvatarUrl;
  final double? customerLat;
  final double? customerLng;

  const ServiceRequest({
    required this.id,
    required this.customerId,
    this.professionalId,
    required this.categoryId,
    required this.categoryName,
    required this.description,
    required this.type,
    required this.status,
    this.urgency = UrgencyLevel.withinHour,
    required this.createdAt,
    this.scheduledAt,
    this.price,
    this.customerName,
    this.customerAvatarUrl,
    this.customerLat,
    this.customerLng,
  });

  ServiceRequest copyWith({
    String? professionalId,
    RequestStatus? status,
    DateTime? scheduledAt,
    double? price,
  }) =>
      ServiceRequest(
        id: id,
        customerId: customerId,
        professionalId: professionalId ?? this.professionalId,
        categoryId: categoryId,
        categoryName: categoryName,
        description: description,
        type: type,
        status: status ?? this.status,
        urgency: urgency,
        createdAt: createdAt,
        scheduledAt: scheduledAt ?? this.scheduledAt,
        price: price ?? this.price,
        customerName: customerName,
        customerAvatarUrl: customerAvatarUrl,
        customerLat: customerLat,
        customerLng: customerLng,
      );
}
