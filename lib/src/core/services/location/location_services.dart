// import 'package:general/src/core/index.dart';
// import 'package:location/location.dart';

// class LocationService {
//   // 🧩 Singleton instance
//   static final LocationService _instance = LocationService._internal();

//   factory LocationService() => _instance;

//   // 🔒 Private constructor
//   LocationService._internal();

//   final Location _location = Location();

//   /// Request permission + service, then return true if granted
//   Future<bool> requestLocationPermission(BuildContext context) async {
//     bool serviceEnabled = await _location.serviceEnabled();
//     if (!serviceEnabled) {
//       serviceEnabled = await _location.requestService();
//       if (!serviceEnabled) {
//         return await _showDialog(
//           context,
//           title: StringManager.enableLocationTitle,
//           message: StringManager.enableLocationDesc,
//         );
//       }
//     }

//     PermissionStatus permissionGranted = await _location.hasPermission();
//     if (permissionGranted == PermissionStatus.denied) {
//       permissionGranted = await _location.requestPermission();
//       if (permissionGranted != PermissionStatus.granted) {
//         // Show dialog if permission is denied
//         return await _showDialog(
//           context,
//           title: StringManager.locationPermissionTitle.tr(),
//           message: StringManager.locationPermissionMessage.tr(),
//         );
//       }
//     }

//     return true; // ✅ permission granted
//   }

//   /// Get current location (lat, long) if permission is granted
//   Future<LocationData?> getCurrentLocation(BuildContext context) async {
//     final granted = await requestLocationPermission(context);
//     if (!granted) return null;

//     try {
//       final locationData = await _location.getLocation();
//       debugPrint(
//           "📍 Latitude: ${locationData.latitude}, Longitude: ${locationData.longitude}");
//       return locationData;
//     } catch (e) {
//       debugPrint("❌ Error fetching location: $e");
//       return null;
//     }
//   }

//   Future<bool> _showDialog(
//     BuildContext context, {
//     required String title,
//     required String message,
//   }) async {
//     final result = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text(title),
//           content: Text(message),
//           actions: [
//             ButtonWidget(
//               title: StringManager.enableLocationAllow,
//               onPressed: () {
//                 Navigator.of(context).pop(true);
//               },
//             ),
//           ],
//         );
//       },
//     );
//     return result ?? false;
//   }
// }