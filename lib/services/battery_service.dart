import 'package:firebase_database/firebase_database.dart';

class BatteryData {
  final double soc; 
  final double soh; 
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

    // 1. Extract the real metrics from your Render backend
    double actualSoc = (predictions['SOC'] as num?)?.toDouble() ?? 0.0;
    double actualSoh = (predictions['SOH'] as num?)?.toDouble() ?? 100.0;

    // 2. Mathematically derive the UI metrics based on the real SOH
    // Capacity Fade is the percentage of health lost
    double calcCapacityFade = 100.0 - actualSoh;
    
    // Estimate: 1% health loss roughly equals 50 charge cycles
    int calcCycleCount = (calcCapacityFade * 50).toInt();
    
    // Estimate: Remaining life based on a 5-year optimal span
    int calcLife = ((actualSoh - 70) / 30 * 5).toInt();
    if (calcLife < 0) calcLife = 0; // Prevent negative years

    return BatteryData(
      soc: actualSoc,
      soh: actualSoh,
      voltage: (rawData['voltage'] as num?)?.toDouble() ?? 0.0,
      current: (rawData['current'] as num?)?.toDouble() ?? 0.0,
      temperature: (rawData['temperature'] as num?)?.toDouble() ?? 35.0,
      cycleCount: calcCycleCount,
      capacityFade: calcCapacityFade,
      estimatedRemainingLife: calcLife,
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
            final rawMap = event.snapshot.value as Map<dynamic, dynamic>;
            // FIX: Extract the actual data payload from inside the Firebase push ID key
            final actualData = rawMap.values.first as Map<dynamic, dynamic>;
            return BatteryData.fromJson(actualData);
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
        final rawMap = snapshot.value as Map<dynamic, dynamic>;
        // FIX: Extract the actual data payload from inside the Firebase push ID key
        final actualData = rawMap.values.first as Map<dynamic, dynamic>;
        return BatteryData.fromJson(actualData);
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
            // value is already the inner object here, so fromJson works perfectly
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