import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/appointment.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();

  DatabaseService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addAppointment(Appointment appointment) async {
    await _supabase.from('appointments').insert({
      'id': appointment.id,
      'client_name': appointment.clientName,
      'price': appointment.price,
      'description': appointment.description,
      'nail_length': appointment.nailLength,
      'date_time': appointment.dateTime.toIso8601String(),
      'status': appointment.status.name,
    });
  }

  Future<List<Appointment>> getAppointments() async {
    final data = await _supabase
        .from('appointments')
        .select()
        .order('date_time', ascending: true);

    return data.map((map) {
      return Appointment(
        id: map['id'],
        clientName: map['client_name'],
        price: map['price'],
        description: map['description'],
        nailLength: map['nail_length'],
        dateTime: DateTime.parse(map['date_time']),
        status: AppointmentStatus.values.firstWhere(
          (status) => status.name == map['status'],
        ),
        cancellationReason: map['cancellation_reason'],
      );
    }).toList();
  }

  Future<void> updateAppointment(Appointment appointment) async {
    await _supabase
        .from('appointments')
        .update({
          'client_name': appointment.clientName,
          'price': appointment.price,
          'description': appointment.description,
          'nail_length': appointment.nailLength,
          'date_time': appointment.dateTime.toIso8601String(),
          'status': appointment.status.name,
          'cancellation_reason': appointment.cancellationReason,
        })
        .eq('id', appointment.id);
  }
}
