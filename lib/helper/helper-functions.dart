import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:redconnect/controllers/user-controller.dart';
import 'package:redconnect/models/user-donation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HelperFunctions {
  static Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  static String getSanitisedText(String bloodGroup) {
    return bloodGroup
        .replaceAll(' ', '')
        .replaceAll("+", "plus")
        .replaceAll("-", "minus");
  }

  static String checkBloodDonationEligibility(DateTime lastDonationDate) {
    // Typical minimum gap between blood donations: 90 days
    const int minGapDays = 90;

    // Calculate next eligible date
    final nextEligibleDate = lastDonationDate.add(
      const Duration(days: minGapDays),
    );
    final today = DateTime.now();

    // Remove time part (compare only by date)
    final currentDate = DateTime(today.year, today.month, today.day);
    final eligibleDate = DateTime(
      nextEligibleDate.year,
      nextEligibleDate.month,
      nextEligibleDate.day,
    );

    if (currentDate.isAfter(eligibleDate) ||
        currentDate.isAtSameMomentAs(eligibleDate)) {
      return "Eligible";
    } else {
      final remainingDays = eligibleDate.difference(currentDate).inDays;
      return "$remainingDays days";
    }
  }

  static String getCountryCodeISO(String raw) {
    try {
      // final parsed = PhoneNumber.parse(raw);

      // // New API: get country by country code (int)
      // final country = Country.fromCountryCode(parsed.countryCode);

      // return country.isoCode; // returns 'IN', 'US', etc.
      return 'IN';
    } catch (e) {
      print('Error determining ISO: $e');
      return 'IN'; // fallback
    }
  }

  static String getNationalNumber(String raw) {
    try {
      final phone = PhoneNumber.parse(raw);
      return phone.nsn;
    } catch (_) {
      // fallback: remove India prefix manually if needed
      return raw.replaceFirst(RegExp(r'^\+?91'), '');
    }
  }

  static void signOutDialog(
    BuildContext context,
    UserController userController,
  ) {
    showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in anytime.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context, true);
              await userController.signOut();
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
