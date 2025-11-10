import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:redconnect/controllers/theme-controller.dart';
import 'package:get/get.dart';

class Step1PersonalDetails extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController stateCtrl;
  final TextEditingController phoneCtrl;
  final String? countryCode;
  final String? gender;
  final String? bloodGroup;
  final DateTime? dob;
  final Function(String) onGenderChanged;
  final Function(DateTime) onDobChanged;
  final Function(String) onBloodChanged;
  final Function(String) onCountryChanged;

  Step1PersonalDetails({
    super.key,
    required this.nameCtrl,
    required this.cityCtrl,
    required this.stateCtrl,
    required this.phoneCtrl,
    required this.countryCode,
    required this.gender,
    required this.bloodGroup,
    required this.dob,
    required this.onGenderChanged,
    required this.onDobChanged,
    required this.onBloodChanged,
    required this.onCountryChanged,
  });

  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    final primary = themeController.getPrimaryColor;
    final textColor = themeController.getTextColor;
    final fillColor = themeController.getFillColor;
    final subText = themeController.getSubTextColor;
    final isDark = themeController.isDarkMode.value;

    final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
    final List<String> _genders = ['Male', 'Female', 'Other'];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Column(
        children: [
          // Header with logo-like touch
          Column(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: primary.withOpacity(0.3)),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.bloodtype, color: primary, size: 34),
              ),
              const SizedBox(height: 10),
              Text(
                "Let's get to know you",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "We’ll use this info to find suitable matches and donors.",
                textAlign: TextAlign.center,
                style: TextStyle(color: subText, fontSize: 14),
              ),
              const SizedBox(height: 22),
            ],
          ),

          // Frosted glass-style form container
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: BoxDecoration(
                  color: (isDark ? Colors.black : Colors.white).withOpacity(0.55),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: primary.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.1),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _inputField(
                      icon: Icons.person_outline,
                      label: "Full Name*",
                      child: TextField(
                        controller: nameCtrl,
                        style: TextStyle(color: textColor),
                        decoration: _decor("Enter your full name", fillColor, primary),
                      ),
                    ),
                    _inputField(
                      icon: Icons.wc,
                      label: "Gender*",
                      child: DropdownButtonFormField<String>(
                        value: gender,
                        dropdownColor: fillColor,
                        decoration: _decor("Select gender", fillColor, primary),
                        style: TextStyle(color: textColor),
                        items: _genders
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) => onGenderChanged(v!),
                      ),
                    ),
                    _inputField(
                      icon: Icons.calendar_month_outlined,
                      label: "Date of Birth*",
                      child: InkWell(
                        onTap: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime(2000),
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now(),
                            builder: (context, child) => Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(primary: primary),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null) onDobChanged(picked);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                          decoration: BoxDecoration(
                            color: fillColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: primary.withOpacity(0.2)),
                          ),
                          child: Text(
                            dob != null
                                ? "${dob!.day}/${dob!.month}/${dob!.year}"
                                : "Select your birth date",
                            style: TextStyle(color: dob != null ? textColor : subText),
                          ),
                        ),
                      ),
                    ),
                    _inputField(
                      icon: Icons.bloodtype_outlined,
                      label: "Blood Group*",
                      child: DropdownButtonFormField<String>(
                        value: bloodGroup,
                        dropdownColor: fillColor,
                        decoration: _decor("Select blood group", fillColor, primary),
                        style: TextStyle(color: textColor),
                        items: _bloodGroups
                            .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                            .toList(),
                        onChanged: (v) => onBloodChanged(v!),
                      ),
                    ),
                    _inputField(
                      icon: Icons.phone_outlined,
                      label: "Phone Number*",
                      child: IntlPhoneField(
                        controller: phoneCtrl,
                        showCountryFlag: true,
                        initialCountryCode: countryCode,
                        dropdownIcon: const Icon(Icons.arrow_drop_down),
                        style: TextStyle(color: textColor),
                        decoration: _decor("Enter 10-digit number", fillColor, primary),
                        onChanged: (phone) {
                          if (phone.number.length <= 11) phoneCtrl.text = phone.number;
                          onCountryChanged(phone.countryCode);
                        },
                      ),
                    ),
                    _inputField(
                      icon: Icons.location_city_outlined,
                      label: "City*",
                      child: TextField(
                        controller: cityCtrl,
                        style: TextStyle(color: textColor),
                        decoration: _decor("Enter your city", fillColor, primary),
                      ),
                    ),
                    _inputField(
                      icon: Icons.map_outlined,
                      label: "State*",
                      child: TextField(
                        controller: stateCtrl,
                        style: TextStyle(color: textColor),
                        decoration: _decor("Enter your state", fillColor, primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({required IconData icon, required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: themeController.getPrimaryColor),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: themeController.getTextColor,
                    fontSize: 15)),
          ]),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  InputDecoration _decor(String hint, Color fillColor, Color primary) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: themeController.getSubTextColor),
      filled: true,
      fillColor: fillColor.withOpacity(0.85),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary.withOpacity(0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary),
      ),
    );
  }
}
