// import 'package:flutter/material.dart';
// import 'package:health/health.dart';
//
// class HealthScreen extends StatefulWidget {
//   @override
//   _HealthScreenState createState() => _HealthScreenState();
// }
//
// class _HealthScreenState extends State<HealthScreen> {
//   Health health = Health();
//   bool _isAuthorized = false;
//   DateTime now = DateTime.now();
//   late DateTime startOfYesterday = DateTime(now.year, now.month, now.day - 1); // 12:00 AM yesterday
//   late DateTime endOfYesterday = DateTime(now.year, now.month, now.day);       // 12:00 AM today
//   @override
//   void initState() {
//     super.initState();
//     requestPermissions();
//   }
//
//   Future<void> requestPermissions() async {
//     final types = [
//       HealthDataType.STEPS,
//       HealthDataType.ACTIVE_ENERGY_BURNED, // calories
//     ];
//
//     bool requested = await health.requestAuthorization(types);
//
//     setState(() {
//       _isAuthorized = requested;
//     });
//
//     if (_isAuthorized) {
//       fetchHealthData();
//     }
//   }
//
//   Future<void> fetchHealthData() async {
//     final now = DateTime.now();
//     final yesterday = now.subtract(Duration(days: 1));
//
//     List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
//       types: [HealthDataType.STEPS],
//       startTime: startOfYesterday,
//       endTime: endOfYesterday,
//     );
//
//
//     for (var data in healthData) {
//       print('${data.type}: ${data.value}');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: _isAuthorized
//             ? Text('Health permissions granted')
//             : Text('Requesting health permissions...'),
//       ),
//     );
//   }
// }
