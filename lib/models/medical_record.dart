import 'package:healora/models/lab_report.dart';
import 'package:healora/models/prescription.dart';
import 'package:healora/models/vitals.dart';
import 'dart:developer' as developer;

class MedicalRecord {
  final String id;
  final String patientId;
  final DateTime visitDate;
  final String? diagnosis;
  final String? notes;
  final Vitals? vitals;
  final List<LabReport>? labReports;
  final List<Prescription>? prescriptions;
  final String? symptoms;

  MedicalRecord({
    required this.id,
    required this.patientId,
    required this.visitDate,
    this.diagnosis,
    this.notes,
    this.vitals,
    this.labReports,
    this.prescriptions,
    this.symptoms,
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    developer.log('Creating MedicalRecord from JSON: ${json['id']}',
        name: 'MedicalRecord');

    // Parse visit date
    DateTime visitDate;
    try {
      if (json['visitDate'] != null) {
        visitDate = DateTime.parse(json['visitDate']);
      } else if (json['visit_date'] != null) {
        // Handle different date formats
        String dateStr = json['visit_date'].toString();
        String timeStr = json['visit_time']?.toString() ?? '00:00:00';
        visitDate = DateTime.parse('$dateStr $timeStr');
      } else {
        visitDate = DateTime.now();
      }
    } catch (e) {
      developer.log('Error parsing visit date: $e',
          name: 'MedicalRecord', error: e);
      visitDate = DateTime.now();
    }

    // Parse vitals
    Vitals? vitals;
    if (json['vitals'] != null) {
      try {
        vitals = Vitals.fromJson(json['vitals']);
      } catch (e) {
        developer.log('Error parsing vitals: $e',
            name: 'MedicalRecord', error: e);
      }
    }

    // Parse lab reports
    List<LabReport>? labReports;
    if (json['labReports'] != null) {
      try {
        labReports = (json['labReports'] as List)
            .map((item) => LabReport.fromJson(item))
            .toList();
      } catch (e) {
        developer.log('Error parsing lab reports: $e',
            name: 'MedicalRecord', error: e);
      }
    }

    // Parse prescriptions
    List<Prescription>? prescriptions;
    if (json['prescriptions'] != null) {
      try {
        prescriptions = (json['prescriptions'] as List)
            .map((item) => Prescription.fromJson(item))
            .toList();
      } catch (e) {
        developer.log('Error parsing prescriptions: $e',
            name: 'MedicalRecord', error: e);
      }
    }

    // Get symptoms from vitals if available
    String? symptoms;
    if (json['vitals'] != null && json['vitals']['symptoms'] != null) {
      symptoms = json['vitals']['symptoms'];
    }

    return MedicalRecord(
      id: json['id']?.toString() ?? '',
      patientId:
          json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      visitDate: visitDate,
      diagnosis: json['diagnosis'],
      notes: json['notes'],
      vitals: vitals,
      labReports: labReports,
      prescriptions: prescriptions,
      symptoms: symptoms,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'visitDate': visitDate.toIso8601String(),
      'diagnosis': diagnosis,
      'notes': notes,
      'vitals': vitals?.toJson(),
      'labReports': labReports?.map((report) => report.toJson()).toList(),
      'prescriptions':
          prescriptions?.map((prescription) => prescription.toJson()).toList(),
      'symptoms': symptoms,
    };
  }

  @override
  String toString() {
    return 'MedicalRecord(id: $id, patientId: $patientId, visitDate: $visitDate, diagnosis: $diagnosis)';
  }
}
