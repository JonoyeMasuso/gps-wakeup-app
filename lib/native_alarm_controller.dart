import 'package:volume_controller/volume_controller.dart';

class NativeAlarmController {
  double? _previousVolume;

  Future<void> enableMaxVolume() async {
    _previousVolume = await VolumeController.instance.getVolume();
    // CORRECCIÓN: Se elimina el parámetro obsoleto showSystemUI.
    VolumeController.instance.setVolume(1.0); 
  }

  Future<void> restorePreviousVolume() async {
    if (_previousVolume != null) {
      // CORRECCIÓN: Se elimina el parámetro obsoleto showSystemUI.
      VolumeController.instance.setVolume(_previousVolume!); 
      _previousVolume = null;
    }
  }
}