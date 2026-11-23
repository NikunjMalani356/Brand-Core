import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Real internet check: a network interface is up AND the internet answers.
class ConnectivityService {
  ConnectivityService._privateConstructor();

  static final ConnectivityService instance = ConnectivityService._privateConstructor();

  StreamSubscription<InternetStatus>? _listen;

  Future<bool> checkConnection() async {
    final connectivityResults = await Connectivity().checkConnectivity();
    for (final result in connectivityResults) {
      if (result != ConnectivityResult.none && await InternetConnection().hasInternetAccess) {
        return true;
      }
    }
    return false;
  }

  /// Calls [onChange] with true/false whenever the internet comes or goes.
  Future<void> connectionStream(void Function(bool connected) onChange) async {
    await _listen?.cancel();
    _listen = InternetConnection().onStatusChange.listen((s) => onChange(s == InternetStatus.connected));
  }
}
