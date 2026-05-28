enum AppointmentStatus { pending, confirmed, cancelled, completed }

class Appointment {
  final String id;
  final String professionalId;
  final String customerId;
  final DateTime dateTime;
  final String serviceDescription;
  final AppointmentStatus status;
  final double? price;

  const Appointment({
    required this.id,
    required this.professionalId,
    required this.customerId,
    required this.dateTime,
    required this.serviceDescription,
    required this.status,
    this.price,
  });
}
