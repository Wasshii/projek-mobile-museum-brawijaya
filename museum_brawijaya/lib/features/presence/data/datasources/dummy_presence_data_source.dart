import 'package:museum_brawijaya/features/presence/data/datasources/presence_data_source.dart';

/// Tidak melakukan apa pun (mode dummy tanpa server).
class DummyPresenceDataSource implements PresenceDataSource {
  @override
  Future<void> heartbeat() async {}

  @override
  Future<void> goOffline() async {}
}
