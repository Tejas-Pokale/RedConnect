import 'package:cloud_firestore/cloud_firestore.dart';

class UserDonation {
  final String id;                     // Document ID
  final String donationType;           // e.g. "Blood Donation", "Plasma Donation"
  final String location;               // e.g. "City Hospital, Nagpur"
  final DateTime donationDate;         // donation date
  final int peopleHelped;              // e.g. 3
  final String status;                 // e.g. "Verified", "Pending Verification"
  final String? certificateUrl;        // optional PDF URL if available
  final int? volume;                   // optional (ml donated)
  final bool isVerified;               // status flag

  UserDonation({
    required this.id,
    required this.donationType,
    required this.location,
    required this.donationDate,
    required this.peopleHelped,
    required this.status,
    this.certificateUrl,
    this.volume,
    required this.isVerified,
  });

  /// Factory to create model from Firestore document
  factory UserDonation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserDonation(
      id: doc.id,
      donationType: data['donationType'] ?? 'Unknown',
      location: data['location'] ?? 'Unknown Location',
      donationDate: _convertToDate(data['donationDate']),
      peopleHelped: data['peopleHelped'] ?? 0,
      status: data['status'] ?? 'Pending Verification',
      certificateUrl: data['certificateUrl'],
      volume: data['volume'],
      isVerified: data['isVerified'] ?? false,
    );
  }

  /// Convert model to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'donationType': donationType,
      'location': location,
      'donationDate': Timestamp.fromDate(donationDate),
      'peopleHelped': peopleHelped,
      'status': status,
      'certificateUrl': certificateUrl,
      'volume': volume,
      'isVerified': isVerified,
    };
  }

  /// Safe conversion for timestamps or strings
  static DateTime _convertToDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
