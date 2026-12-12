class Appointment {
  final String id;
  final String clientName;
  final int price;
  final String description;
  final String nailLength;
  final DateTime dateTime;
  final AppointmentStatus status;

  /// Why it was cancelled; only set when [status] is cancelled.
  final String? cancellationReason;

  Appointment({
    required this.id,
    required this.clientName,
    required this.price,
    required this.description,
    required this.nailLength,
    required this.dateTime,
    required this.status,
    this.cancellationReason,
  });

  Appointment withStatus(AppointmentStatus newStatus, {String? reason}) {
    return Appointment(
      id: id,
      clientName: clientName,
      price: price,
      description: description,
      nailLength: nailLength,
      dateTime: dateTime,
      status: newStatus,
      cancellationReason: newStatus == AppointmentStatus.cancelled
          ? reason
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientName': clientName,
      'price': price,
      'description': description,
      'nailLength': nailLength,
      'dateTime': dateTime.toIso8601String(),
      'status': status.name,
      'cancellationReason': cancellationReason,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      clientName: map['clientName'],
      price: map['price'],
      description: map['description'],
      nailLength: map['nailLength'],
      dateTime: DateTime.parse(map['dateTime']),
      status: AppointmentStatus.values.firstWhere(
        (status) => status.name == map['status'],
      ),
      cancellationReason: map['cancellationReason'],
    );
  }
}

enum AppointmentStatus { upcoming, completed, cancelled }
