import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String? email;
  final String? fcmToken;
  final DonationInfo donation;
  final MedicalInfo medical;
  final ProfileInfo profile;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  UserModel({
    required this.uid,
    this.email,
    this.fcmToken,
    required this.donation,
    required this.medical,
    required this.profile,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory: Safe parsing from Firestore snapshot
  factory UserModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromMap(data, id: doc.id);
  }

  /// Factory: Parse from map (e.g. Firestore, local cache, or API)
  factory UserModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return UserModel(
      uid: map['uid'] ?? id ?? '',
      email: map['email'] ?? '',
      fcmToken: map['fcmToken'] ?? '',
      donation: DonationInfo.fromMap(map['donation'] ?? {}, map['types']),
      medical: MedicalInfo.fromMap(map['medical'] ?? {}),
      profile: ProfileInfo.fromMap(map['profile'] ?? {}),
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }

  /// Convert model to Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email ?? '',
      'fcmToken': fcmToken ?? '',
      'donation': donation.toMap(),
      'medical': medical.toMap(),
      'profile': profile.toMap(),
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// CopyWith: Create modified copy without mutation
  UserModel copyWith({
    String? uid,
    String? email,
    String? fcmToken,
    String? state,
    DonationInfo? donation,
    MedicalInfo? medical,
    ProfileInfo? profile,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fcmToken: fcmToken ?? this.fcmToken,
      donation: donation ?? this.donation,
      medical: medical ?? this.medical,
      profile: profile ?? this.profile,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DonationInfo {
  final double? distancePreference;
  final bool? isDonor;
  final String? location;
  final int? peopleHelped;
  final int? totalDonations;
  final List<String> types;

  DonationInfo({
    this.distancePreference,
    this.isDonor,
    this.location,
    this.peopleHelped,
    this.totalDonations,
    required this.types,
  });

  factory DonationInfo.fromMap(Map<String, dynamic> map, dynamic typesField) {
    return DonationInfo(
      distancePreference: map['distancePreference'] is int
          ? map['distancePreference']
          : (map['distancePreference'] ?? 50),
      isDonor: map['isDonor'] ?? false,
      location: map['location'],
      peopleHelped: map['peopleHelped'] ?? 0,
      totalDonations: map['totalDonations'] ?? 0,
      types: (typesField is List)
          ? List<String>.from(typesField)
          : (map['types'] != null
              ? List<String>.from(map['types'])
              : ['Blood']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'distancePreference': distancePreference ?? 50,
      'isDonor': isDonor ?? false,
      'location': location,
      'peopleHelped': peopleHelped ?? 0,
      'totalDonations': totalDonations ?? 0,
      'types': types,
    };
  }

  DonationInfo copyWith({
    double? distancePreference,
    bool? isDonor,
    String? location,
    int? peopleHelped,
    int? totalDonations,
    List<String>? types,
  }) {
    return DonationInfo(
      distancePreference: distancePreference ?? this.distancePreference,
      isDonor: isDonor ?? this.isDonor,
      location: location ?? this.location,
      peopleHelped: peopleHelped ?? this.peopleHelped,
      totalDonations: totalDonations ?? this.totalDonations,
      types: types ?? this.types,
    );
  }
}

class MedicalInfo {
  final bool? eligible;
  final String? lastDonationDate;
  final List<String>? chronicDiseases;

  MedicalInfo({
    this.eligible,
    this.lastDonationDate,
    this.chronicDiseases,
  });

  factory MedicalInfo.fromMap(Map<String, dynamic> map) {
    return MedicalInfo(
      eligible: map['eligible'] ?? false,
      lastDonationDate: map['lastDonationDate']?.toString(),
      chronicDiseases: (map['chronicDiseases'] is List)
          ? List<String>.from(map['chronicDiseases'])
          : ['None'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eligible': eligible ?? false,
      'lastDonationDate': lastDonationDate,
      'chronicDiseases': chronicDiseases ?? ['None'],
    };
  }

  MedicalInfo copyWith({
    bool? eligible,
    String? lastDonationDate,
    List<String>? chronicDiseases,
  }) {
    return MedicalInfo(
      eligible: eligible ?? this.eligible,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
    );
  }
}

class ProfileInfo {
  final String? name;
  final String? gender;
  final String? dob;
  final String? bloodGroup;
  final String? city;
  final String? state;
  final String? phone;
  final String? profileImageUrl; // Added for future-proofing
  final double? latitude; // Optional for location-based features
  final double? longitude;

  ProfileInfo({
    this.name,
    this.gender,
    this.dob,
    this.bloodGroup,
    this.city,
    this.state,
    this.phone,
    this.profileImageUrl,
    this.latitude,
    this.longitude,
  });

  factory ProfileInfo.fromMap(Map<String, dynamic> map) {
    return ProfileInfo(
      name: map['name'] ?? '',
      gender: map['gender'] ?? '',
      dob: map['dob']?.toString(),
      bloodGroup: map['bloodGroup'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      phone: map['phone'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      latitude: (map['latitude'] is num) ? map['latitude'].toDouble() : null,
      longitude: (map['longitude'] is num) ? map['longitude'].toDouble() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name ?? '',
      'gender': gender ?? '',
      'dob': dob ?? '',
      'bloodGroup': bloodGroup ?? '',
      'city': city ?? '',
      'state': state ?? '',
      'phone': phone ?? '',
      'profileImageUrl': profileImageUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  ProfileInfo copyWith({
    String? name,
    String? gender,
    String? dob,
    String? bloodGroup,
    String? city,
    String? state,
    String? phone,
    String? profileImageUrl,
    double? latitude,
    double? longitude,
  }) {
    return ProfileInfo(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      city: city ?? this.city,
      state: state ?? this.state,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
