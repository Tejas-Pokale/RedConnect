import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:redconnect/controllers/location-controller.dart';
import 'package:redconnect/helper/helper-functions.dart';

Future<void> showSOSBottomSheet(
  BuildContext context, {
  required String userPhone,
  required String userBloodGroup,
}) async {
  final theme = Get.find<ThemeController>();
  final locController = Get.find<LocationController>();

  final primary = theme.getPrimaryColor;
  final text = theme.getTextColor;
  final sub = theme.getSubTextColor;
  final bg = theme.getBackgroundColor;
  final isDark = theme.isDarkMode.value;

  // ensure location fetched
  if (locController.currentPosition.value == null) {
    await locController.getCurrentLocation();
  }

  String donationType = "Blood";
  String emergencyLevel = "Critical";
  String needFor = "Myself";
  String contact = userPhone;
  String blood = userBloodGroup;
  String locationText = locController.currentAddress.value.isNotEmpty
      ? locController.currentAddress.value
      : "Fetching location...";
  double? latitude = locController.currentPosition.value?.latitude;
  double? longitude = locController.currentPosition.value?.longitude;

  final donationTypes = ["Blood", "Plasma", "Platelets", "Organ"];
  final levels = ["Critical", "High", "Moderate", "Normal"];
  final needOptions = ["Myself", "Someone else"];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: (isDark ? Colors.black : Colors.white).withOpacity(0.8),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border.all(color: primary.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.25),
                      blurRadius: 30,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: StatefulBuilder(builder: (context, setState) {
                  return ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                    children: [
                      Center(
                        child: Container(
                          width: 60,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      Center(
                        child: Text("🚨 SOS Request",
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: text)),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          "Your contact and location will be shared with nearby donors who can reach you.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: sub.withOpacity(0.9),
                              fontSize: 13.5,
                              height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          "Please remove this request once the need is fulfilled.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.orangeAccent.withOpacity(0.9),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      _dropdownField(
                          label: "Type of Donation",
                          value: donationType,
                          items: donationTypes,
                          onChanged: (v) => setState(() => donationType = v),
                          bg: bg,
                          primary: primary,
                          isDark: isDark,
                          text: text,
                          sub: sub),
                      const SizedBox(height: 16),

                      _dropdownField(
                          label: "Emergency Level",
                          value: emergencyLevel,
                          items: levels,
                          onChanged: (v) => setState(() => emergencyLevel = v),
                          bg: bg,
                          primary: primary,
                          isDark: isDark,
                          text: text,
                          sub: sub),
                      const SizedBox(height: 16),

                      _dropdownField(
                          label: "Need for",
                          value: needFor,
                          items: needOptions,
                          onChanged: (v) => setState(() => needFor = v),
                          bg: bg,
                          primary: primary,
                          isDark: isDark,
                          text: text,
                          sub: sub),
                      const SizedBox(height: 16),

                      // Editable Contact Field
                      _editableField(
                        "Contact Number",
                        contact,
                        Icons.phone_rounded,
                        bg,
                        primary,
                        text,
                        (val) => contact = val,
                      ),
                      const SizedBox(height: 16),

                      // Editable Blood Group Field
                      _editableField(
                        "Blood Group",
                        blood,
                        Icons.bloodtype_rounded,
                        bg,
                        primary,
                        text,
                        (val) => blood = val,
                      ),
                      const SizedBox(height: 16),

                      // Editable Location Field
                      Text("Location",
                          style: TextStyle(
                              color: sub, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: locationText,
                        maxLines: 2,
                        onChanged: (val) async {
                          locationText = val;
                          try {
                            final places = await locationFromAddress(val);
                            if (places.isNotEmpty) {
                              latitude = places.first.latitude;
                              longitude = places.first.longitude;
                              setState(() {});
                            }
                          } catch (_) {}
                        },
                        decoration: _inputDecoration(bg, primary).copyWith(
                          prefixIcon:
                              const Icon(Icons.location_on_rounded, size: 20),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.my_location_rounded),
                            tooltip: "Use current location",
                            onPressed: () async {
                              await locController.getCurrentLocation();
                              setState(() {
                                locationText =
                                    locController.currentAddress.value;
                                latitude =
                                    locController.currentPosition.value?.latitude;
                                longitude =
                                    locController.currentPosition.value?.longitude;
                              });
                            },
                          ),
                        ),
                        style: TextStyle(color: text),
                      ),
                      if (latitude != null && longitude != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          "📍 Lat: ${latitude!.toStringAsFixed(5)}, Lng: ${longitude!.toStringAsFixed(5)}",
                          style: TextStyle(
                              color: sub.withOpacity(0.8),
                              fontSize: 12,
                              fontStyle: FontStyle.italic),
                        ),
                      ],
                      const SizedBox(height: 24),

                      _warningBox(),
                      const SizedBox(height: 24),

                      ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            blood = HelperFunctions.getSanitisedText(blood);
                            
                            await FirebaseFirestore.instance
                                .collection('sos_requests')
                                .add({
                              'donationType': donationType,
                              'emergencyLevel': emergencyLevel,
                              'needFor': needFor,
                              'contact': contact,
                              'bloodGroup': blood,
                              'location': locationText,
                              'latitude': latitude,
                              'longitude': longitude,
                              'timestamp': FieldValue.serverTimestamp(),
                              'status': 'active',
                            });
                            Navigator.pop(context);
                            Get.snackbar(
                              "SOS Request Sent",
                              "Your request is now visible to donors nearby.",
                              backgroundColor: primary.withOpacity(0.1),
                              colorText: text,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          } catch (e) {
                            Get.snackbar("Error", "Failed to submit request.",
                                backgroundColor: Colors.redAccent.withOpacity(0.1),
                                colorText: Colors.redAccent);
                          }
                        },
                        icon: const Icon(Icons.sos_rounded),
                        label: const Text("Submit SOS Request"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _editableField(String label, String value, IconData icon, Color bg,
    Color primary, Color text, Function(String) onChanged) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label,
          style:
              TextStyle(color: text.withOpacity(0.8), fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      TextFormField(
        initialValue: value,
        onChanged: onChanged,
        decoration: _inputDecoration(bg, primary).copyWith(prefixIcon: Icon(icon)),
        style: TextStyle(color: text),
      ),
    ],
  );
}

Widget _dropdownField({
  required String label,
  required String value,
  required List<String> items,
  required Function(String) onChanged,
  required Color bg,
  required Color primary,
  required bool isDark,
  required Color text,
  required Color sub,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(color: sub, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: value,
        dropdownColor:
            (isDark ? Colors.black : Colors.white).withOpacity(0.9),
        items: items
            .map((e) => DropdownMenuItem(
                value: e, child: Text(e, style: TextStyle(color: text))))
            .toList(),
        onChanged: (val) => onChanged(val!),
        decoration: _inputDecoration(bg, primary),
      ),
    ],
  );
}

Widget _warningBox() {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.redAccent.withOpacity(0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.redAccent.withOpacity(0.25)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded,
            color: Colors.redAccent, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            "Fake or misleading SOS requests may lead to permanent account suspension.",
            style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
                fontSize: 13),
          ),
        ),
      ],
    ),
  );
}

InputDecoration _inputDecoration(Color bg, Color primary) {
  return InputDecoration(
    filled: true,
    fillColor: bg.withOpacity(0.6),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: primary.withOpacity(0.25)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: primary, width: 1.2),
    ),
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  );
}
