import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationController extends GetxController {
  Rx<Position?> currentPosition = Rx<Position?>(null);
  RxString currentAddress = ''.obs;
  RxBool isLoading = false.obs;
  RxString locationStatus = ''.obs;

  /// Check location permissions and request if necessary
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      locationStatus.value = 'Location services are disabled.';
      return false;
    }

    // Check permission status
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        locationStatus.value = 'Location permissions are denied.';
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      locationStatus.value =
          'Location permissions are permanently denied. Enable them from settings.';
      return false;
    }

    return true;
  }

  /// Fetch and store the user's current location
  Future<void> getCurrentLocation() async {
    isLoading.value = true;

    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) {
      isLoading.value = false;
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      currentPosition.value = position;
      locationStatus.value = 'Location fetched successfully.';

      print('Latitude: ${position.latitude}, Longitude: ${position.longitude}');

      // Convert the coordinates into an address
      await getAddressFromLatLng(position.latitude, position.longitude);
    } catch (e) {
      locationStatus.value = 'Error getting location: $e';
      print('Error fetching location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Convert latitude & longitude into a human-readable address
  Future<void> getAddressFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String formattedAddress =
            "${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
        currentAddress.value = formattedAddress;
        print("Address: $formattedAddress");
      } else {
        currentAddress.value = 'Address not found.';
      }
    } catch (e) {
      currentAddress.value = 'Error fetching address: $e';
      print('Error converting location to address: $e');
    }
  }

  /// Fetch location updates in real-time (optional)
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }
}
