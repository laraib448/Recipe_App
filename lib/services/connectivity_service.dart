import 'package:internet_connection_checker/internet_connection_checker.dart';

class ConnectivityService {
  final InternetConnectionChecker _checker = InternetConnectionChecker();

  Future<bool> get isConnected async {
    return await _checker.hasConnection;
  }

  Stream<bool> get onStatusChange {
    return _checker.onStatusChange.map((status) => status == InternetConnectionStatus.connected);
  }
}