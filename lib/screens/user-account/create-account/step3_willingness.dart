import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redconnect/controllers/location-controller.dart';
import 'package:redconnect/controllers/theme-controller.dart';

class Step3Willingness extends StatelessWidget {
  final bool isDonor;
  final List<String> donationTypes;
  final double distance;
  final TextEditingController locationCntl;
  final Function(bool) onDonorChanged;
  final Function(List<String>) onTypeChanged;
  final Function(double) onDistanceChanged;

  Step3Willingness({
    super.key,
    required this.isDonor,
    required this.donationTypes,
    required this.distance,
    required this.locationCntl,
    required this.onDonorChanged,
    required this.onTypeChanged,
    required this.onDistanceChanged,
  });

  final ThemeController themeController = Get.find<ThemeController>();
  final LocationController locationController = Get.put(LocationController());

  final List<String> donationOptions = ['Blood', 'Plasma', 'Organs'];

  @override
  Widget build(BuildContext context) {
    final primary = themeController.getPrimaryColor;
    final textColor = themeController.getTextColor;
    final fillColor = themeController.getFillColor;
    final subText = themeController.getSubTextColor;
    final isDark = themeController.isDarkMode.value;
  
    return Obx(() {
      // Sync current address with textfield controller
      if (locationController.currentAddress.isNotEmpty &&
          locationCntl.text != locationController.currentAddress.value) {
        locationCntl.text = locationController.currentAddress.value;
      }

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
                  child: Icon(Icons.favorite_rounded, color: primary, size: 36),
                ),
                const SizedBox(height: 10),
                Text(
                  "Donation Preferences",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Choose how and where you want to make a difference.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: subText, fontSize: 14),
                ),
                const SizedBox(height: 24),
              ],
            ),

            // Frosted form container
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  decoration: BoxDecoration(
                    color:
                        (isDark ? Colors.black : Colors.white).withOpacity(0.55),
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
                      _buildLabel("Are you willing to donate?",
                          Icons.volunteer_activism),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: fillColor.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: primary.withOpacity(0.2)),
                        ),
                        child: SwitchListTile(
                          value: isDonor,
                          onChanged: onDonorChanged,
                          activeColor: primary,
                          inactiveThumbColor: subText,
                          title: Text(
                            isDonor
                                ? "Yes, I’m ready to help"
                                : "No, not right now",
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (isDonor) ...[
                        _buildLabel("What would you like to donate?",
                            Icons.bloodtype_rounded),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: donationOptions.map((d) {
                            final selected = donationTypes.contains(d);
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
                                color: selected
                                    ? primary
                                    : primary.withOpacity(0.2),
                                width: 1,
                              ),
                              onSelected: (v) {
                                final list =
                                    List<String>.from(donationTypes);
                                v ? list.add(d) : list.remove(d);
                                onTypeChanged(list);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 26),

                        _buildLabel("Preferred Donation Distance (km)",
                            Icons.location_on_rounded),
                        const SizedBox(height: 10),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 8),
                            overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 18),
                            valueIndicatorColor: primary,
                          ),
                          child: Slider(
                            value: distance,
                            onChanged: onDistanceChanged,
                            min: 5,
                            max: 100,
                            divisions: 19,
                            activeColor: primary,
                            inactiveColor: primary.withOpacity(0.2),
                            label: "${distance.toInt()} km",
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildLabel("Your Location*", Icons.gps_fixed_rounded),
                        const SizedBox(height: 10),
                        TextField(
                          controller: locationCntl,
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            hintText: "Tap below to get or edit your address",
                            hintStyle: TextStyle(color: subText),
                            filled: true,
                            fillColor: fillColor.withOpacity(0.9),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                  color: primary.withOpacity(0.2)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: primary),
                            ),
                          ),
                          onChanged: (value) =>
                              locationController.currentAddress.value = value,
                        ),
                        const SizedBox(height: 12),

                        // Get current location button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: locationController.isLoading.value
                                ? null
                                : locationController.getCurrentLocation,
                            icon: locationController.isLoading.value
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.my_location_rounded, size: 20),
                            label: Text(
                              locationController.isLoading.value
                                  ? "Fetching location..."
                                  : "Get Current Location",
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),

                        // Status message
                        if (locationController.locationStatus.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              locationController.locationStatus.value,
                              style: TextStyle(
                                color: subText,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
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
