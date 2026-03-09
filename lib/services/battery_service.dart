import 'package:firebase_database/firebase_database.dart';

class BatteryData {
  final double soc; // State of Charge
  final double soh; // State of Health
  final double voltage;
  final double current;
  final double temperature;
  final int cycleCount;
  final double capacityFade;
  final int estimatedRemainingLife;
  final DateTime timestamp;

  BatteryData({
    required this.soc,
    required this.soh,
    required this.voltage,
    required this.current,
    required this.temperature,
    required this.cycleCount,
    required this.capacityFade,
    required this.estimatedRemainingLife,
    required this.timestamp,
  });

  factory BatteryData.fromJson(Map<dynamic, dynamic> json) {
    final predictions = json['predictions'] as Map<dynamic, dynamic>? ?? {};
    final rawData = json['raw_data'] as Map<dynamic, dynamic>? ?? {};
    final metadata = json['metadata'] as Map<dynamic, dynamic>? ?? {};

    return BatteryData(
      soc: (predictions['SOC'] as num?)?.toDouble() ?? 0.0,
      soh: (predictions['SOH'] as num?)?.toDouble() ?? 100.0,
      voltage: (rawData['voltage'] as num?)?.toDouble() ?? 0.0,
      current: (rawData['current'] as num?)?.toDouble() ?? 0.0,
      temperature: (rawData['temperature'] as num?)?.toDouble() ?? 0.0,
      cycleCount: (predictions['cycle_count'] as num?)?.toInt() ?? 0,
      capacityFade: (predictions['capacity_fade'] as num?)?.toDouble() ?? 0.0,
      estimatedRemainingLife: (predictions['estimated_remaining_life'] as num?)?.toInt() ?? 0,
      timestamp: DateTime.now(),
    );
  }
}

class BatteryService {
  static final BatteryService _instance = BatteryService._internal();

  factory BatteryService() {
    return _instance;
  }

  BatteryService._internal();

  final DatabaseReference _batteryRef = 
    FirebaseDatabase.instance.ref("live_battery_data");

  /// Listen to live battery data updates
  Stream<BatteryData> getBatteryDataStream() {
    return _batteryRef
        .limitToLast(1)
        .onValue
        .map((event) {
          if (event.snapshot.value != null) {
            final data = event.snapshot.value as Map<dynamic, dynamic>;
            return BatteryData.fromJson(data);
          }
          throw Exception('No battery data available');
        });
  }

  /// Get the latest battery data (single read)
  Future<BatteryData> getLatestBatteryData() async {
    try {
      final snapshot = await _batteryRef
          .limitToLast(1)
          .get();
      
      if (snapshot.exists && snapshot.value != null) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return BatteryData.fromJson(data);
      }
      throw Exception('No battery data available');
    } catch (e) {
      print('Error fetching battery data: $e');
      rethrow;
    }
  }

  /// Get historical data for graphs
  Future<List<BatteryData>> getHistoricalData({int limit = 100}) async {
    try {
      final snapshot = await _batteryRef
          .limitToLast(limit)
          .get();
      
      if (snapshot.exists && snapshot.value != null) {
        final dataMap = snapshot.value as Map<dynamic, dynamic>;
        final dataList = <BatteryData>[];
        
        dataMap.forEach((key, value) {
          if (value is Map<dynamic, dynamic>) {
            dataList.add(BatteryData.fromJson(value));
          }
        });
        
        return dataList.reversed.toList();
      }
      return [];
    } catch (e) {
      print('Error fetching historical data: $e');
      return [];
    }
  }
}
