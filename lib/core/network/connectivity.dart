import 'package:connectivity_plus/connectivity_plus.dart' as plus;

abstract interface class ConnectivityMonitor {
  Future<bool> isOnline();

  Stream<bool> watch();
}

/// Indica interface de rede ativa; não garante acesso à internet.
class DeviceConnectivity implements ConnectivityMonitor {
  DeviceConnectivity([plus.Connectivity? connectivity])
    : _connectivity = connectivity ?? plus.Connectivity();

  final plus.Connectivity _connectivity;

  static bool _online(List<plus.ConnectivityResult> results) =>
      results.any((result) => result != plus.ConnectivityResult.none);

  @override
  Future<bool> isOnline() async {
    try {
      return _online(await _connectivity.checkConnectivity());
    } on Exception {
      // Sem informação, deixa a própria requisição decidir.
      return true;
    }
  }

  @override
  Stream<bool> watch() =>
      _connectivity.onConnectivityChanged.map(_online).distinct();
}
