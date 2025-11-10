import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class Step2MedicalDetails extends StatelessWidget {
  final DateTime? lastDonation;
  final List<String> diseases;
  final bool eligible;
  final Function(DateTime) onDateChanged;
  final Function(List<String>) onDiseaseChanged;
  final Function(bool) onEligibleChanged;

  Step2MedicalDetails({
    super.key,
    required this.lastDonation,
    required this.diseases,
    required this.eligible,
    required this.onDateChanged,
    required this.onDiseaseChanged,
    required this.onEligibleChanged,
  });

  final ThemeController themeController = Get.find<ThemeController>();
  final List<String> diseaseOptions = [
    'None',
    'Diabetes',
    'Hepatitis',
    'Anemia',
    'Hypertension',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final primary = themeController.getPrimaryColor;
    final textColor = themeController.getTextColor;
    final fillColor = themeController.getFillColor;
    final subText = themeController.getSubTextColor;
    final isDark = themeController.isDarkMode.value;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Column(
        children: [
          // Header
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
                child: Icon(Icons.local_hospital, color: primary, size: 36),
              ),
              const SizedBox(height: 10),
              Text(
                "Medical & Eligibility Info",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Help us ensure your safety and readiness for donation.",
                textAlign: TextAlign.center,
                style: TextStyle(color: subText, fontSize: 14),
              ),
              const SizedBox(height: 24),
            ],
          ),

          // Frosted glass-style container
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
                    _buildLabel("Last Donation Date*", Icons.calendar_month_outlined),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          builder: (context, child) => Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(primary: primary),
                            ),
                            child: child!,
                          ),
                        );
                        if (picked != null) onDateChanged(picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              lastDonation != null
                                  ? "${lastDonation!.day}/${lastDonation!.month}/${lastDonation!.year}"
                                  : "Select your last donation date",
                              style: TextStyle(
                                color: lastDonation != null ? textColor : subText,
                              ),
                            ),
                            Icon(Icons.date_range, color: primary, size: 20),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    _buildLabel("Chronic Diseases", Icons.medical_information_outlined),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: diseaseOptions.map((d) {
                        final selected = diseases.contains(d);
                        return ChoiceChip(
                          label: Text(d),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : textColor,
                            fontWeight: FontWeight.w500,
                          ),
                          selected: selected,
                          selectedColor: primary,
                          backgroundColor: fillColor.withOpacity(0.9),
                          side: BorderSide(
                            color: selected ? primary : primary.withOpacity(0.2),
                            width: 1,
                          ),
                          onSelected: (v) {
                            final newList = List<String>.from(diseases);
                            if (v) {
                              if (d == 'None') newList.clear();
                              newList.add(d);
                            } else {
                              newList.remove(d);
                            }

                            // Auto mark as ineligible if any disease except 'None' is selected
                            bool autoEligible =
                                !(newList.isNotEmpty && !newList.contains('None'));
                            onEligibleChanged(autoEligible);
                            onDiseaseChanged(newList);
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 30),

                    _buildLabel("Currently Eligible to Donate", Icons.verified_rounded),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: fillColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: primary.withOpacity(0.2)),
                      ),
                      child: SwitchListTile(
                        value: eligible,
                        onChanged: (v) => onEligibleChanged(v),
                        activeColor: primary,
                        inactiveThumbColor: subText,
                        title: Text(
                          eligible ? "Yes, I’m eligible" : "Not eligible currently",
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
                        ),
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

  Widget _buildLabel(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 19, color: themeController.getPrimaryColor),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: themeController.getTextColor,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
