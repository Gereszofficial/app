import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/service_request.dart';
import '../models/professional.dart';
import '../data/mock_professionals.dart';

class RequestState {
  final ServiceRequest? activeRequest;
  final Professional? assignedProfessional;
  final bool isSearching;
  final List<DateTime> suggestedTimes;

  const RequestState({
    this.activeRequest,
    this.assignedProfessional,
    this.isSearching = false,
    this.suggestedTimes = const [],
  });

  RequestState copyWith({
    ServiceRequest? activeRequest,
    Professional? assignedProfessional,
    bool? isSearching,
    List<DateTime>? suggestedTimes,
    bool clearActive = false,
    bool clearProfessional = false,
  }) =>
      RequestState(
        activeRequest: clearActive ? null : (activeRequest ?? this.activeRequest),
        assignedProfessional: clearProfessional
            ? null
            : (assignedProfessional ?? this.assignedProfessional),
        isSearching: isSearching ?? this.isSearching,
        suggestedTimes: suggestedTimes ?? this.suggestedTimes,
      );
}

class RequestNotifier extends Notifier<RequestState> {
  static const _uuid = Uuid();

  @override
  RequestState build() => const RequestState();

  void startSearch({
    required String categoryId,
    required String categoryName,
    required String description,
    required UrgencyLevel urgency,
  }) {
    final req = ServiceRequest(
      id: _uuid.v4(),
      customerId: 'user-001',
      categoryId: categoryId,
      categoryName: categoryName,
      description: description,
      type: RequestType.instant,
      status: RequestStatus.searching,
      urgency: urgency,
      createdAt: DateTime.now(),
      customerName: 'Tóth Márton',
      customerAvatarUrl: 'https://picsum.photos/seed/12/300/300',
      customerLat: 47.4979,
      customerLng: 19.0402,
    );
    state = state.copyWith(activeRequest: req, isSearching: true);
  }

  void acceptByProfessional(String professionalId) {
    final pro = mockProfessionals.firstWhere((p) => p.id == professionalId);
    final updated = state.activeRequest?.copyWith(
      professionalId: professionalId,
      status: RequestStatus.accepted,
    );
    state = state.copyWith(
      activeRequest: updated,
      assignedProfessional: pro,
      isSearching: false,
    );
  }

  void updateStatus(RequestStatus status) {
    final updated = state.activeRequest?.copyWith(status: status);
    state = state.copyWith(activeRequest: updated);
  }

  void setSuggestedTimes(List<DateTime> times) {
    final updated = state.activeRequest?.copyWith(
      status: RequestStatus.otherTimeSuggested,
    );
    state = state.copyWith(
      activeRequest: updated,
      suggestedTimes: times,
      isSearching: false,
    );
  }

  void scheduleRequest({
    required String categoryId,
    required String categoryName,
    required String description,
    required DateTime scheduledAt,
  }) {
    final req = ServiceRequest(
      id: _uuid.v4(),
      customerId: 'user-001',
      categoryId: categoryId,
      categoryName: categoryName,
      description: description,
      type: RequestType.scheduled,
      status: RequestStatus.accepted,
      createdAt: DateTime.now(),
      scheduledAt: scheduledAt,
      customerName: 'Tóth Márton',
      customerAvatarUrl: 'https://picsum.photos/seed/12/300/300',
    );
    state = state.copyWith(activeRequest: req);
  }

  void cancelRequest() {
    state = state.copyWith(clearActive: true, clearProfessional: true);
  }
}

final requestProvider = NotifierProvider<RequestNotifier, RequestState>(
  RequestNotifier.new,
);
