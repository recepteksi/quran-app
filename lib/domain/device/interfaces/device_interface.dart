/// The device the app runs on. [isOnline]: whether the voice files can be
/// reached now (no internet: the text moves on without sound, and the page
/// says to connect or download).
abstract interface class DeviceInterface {
  Future<bool> isOnline();
}
