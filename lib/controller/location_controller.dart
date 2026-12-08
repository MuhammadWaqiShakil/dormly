import 'package:dormly/model/hostel_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class LocationController extends GetxController {
  static LocationController get to => Get.isRegistered<LocationController>()
      ? Get.find<LocationController>()
      : Get.put(LocationController(), permanent: true);

  final position = Rxn<LatLng>();

  @override
  void onInit() {
    super.onInit();
    locate();
  }

  Future<bool> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }
      final p = await Geolocator.getCurrentPosition();
      position.value = LatLng(p.latitude, p.longitude);
      return true;
    } catch (_) {
      return false;
    }
  }

  double? metersTo(HostelModel hostel) {
    final me = position.value;
    if (me == null) return null;
    return Geolocator.distanceBetween(
        me.latitude, me.longitude, hostel.latitude, hostel.longitude);
  }

  /// Falls back to the listing's own text when the device location is unknown.
  String distanceLabel(HostelModel hostel) {
    final m = metersTo(hostel);
    if (m == null) return hostel.distanceText;
    if (m < 1000) return '${m.round()} m away';
    return '${(m / 1000).toStringAsFixed(m < 10000 ? 1 : 0)} km away';
  }

  List<HostelModel> nearestFirst(List<HostelModel> hostels) {
    if (position.value == null) return hostels;
    return [...hostels]..sort((a, b) => metersTo(a)!.compareTo(metersTo(b)!));
  }
}
