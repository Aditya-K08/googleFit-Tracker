import 'package:flutter/material.dart';
import 'package:health/health.dart';

class FitnessDashboard extends StatefulWidget {
  const FitnessDashboard({super.key});

  @override
  State<FitnessDashboard> createState() => _FitnessDashboardState();
}
enum AppState {
  DATA_NOT_FETCHED,
  FETCHING_DATA,
  DATA_READY,
  NO_DATA,
  AUTHORIZED,
  AUTH_NOT_GRANTED,
  DATA_ADDED,
  DATA_DELETED,
  DATA_NOT_ADDED,
  DATA_NOT_DELETED,
  STEPS_READY,
  HEALTH_CONNECT_STATUS,
  PERMISSIONS_REVOKING,
  PERMISSIONS_REVOKED,
  PERMISSIONS_NOT_REVOKED,
}
class _FitnessDashboardState extends State<FitnessDashboard> {
  Health health = Health();
  bool _isAuthorized = false;
  List<HealthDataPoint> _healthDataList = [];
  AppState _state = AppState.DATA_NOT_FETCHED;
  int steps = 0;
  double calories = 0;

  // keep at class level
  final List<HealthDataType> types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
  ];

  List<RecordingMethod> recordingMethodsToFilter = [];

  @override
  void initState() {
    super.initState();
    requestPermissions2();
    requestPermissions();

  }
  Future<void> requestPermissions2() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
    ];

    final permissions = [
      HealthDataAccess.READ,
      HealthDataAccess.READ,
    ];

    bool granted = await health.requestAuthorization(types, permissions: permissions);

    print("Permissions granted? $granted");
  }

  Future<void> requestPermissions() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.TOTAL_CALORIES_BURNED,
    ];

    final permissions = [
      HealthDataAccess.READ,
      HealthDataAccess.READ,
      HealthDataAccess.READ,
    ];

    print("Requesting authorization for: $types");

    try {
      bool granted = await health.requestAuthorization(types, permissions: permissions);

      print("Permissions granted? $granted");

      setState(() {
        _isAuthorized = granted;
      });

      if (_isAuthorized) {
       // fetchHealthData();
        fetchData();
      }
    } catch (e) {
      print("Error requesting permissions: $e");
    }
  }

  // Future<void> fetchHealthData() async {
  //   final lastHour = DateTime.now().subtract(const Duration(hours: 1));
  //   final now = DateTime.now();
  //
  //   try {
  //     // Fetch steps
  //     List<HealthDataPoint> stepData = await health.getHealthDataFromTypes(
  //       types: [HealthDataType.STEPS],
  //       startTime: lastHour,
  //       endTime: now,
  //     );
  //
  //     // Fetch calories
  //     List<HealthDataPoint> calorieData = await health.getHealthDataFromTypes(
  //       types: [HealthDataType.ACTIVE_ENERGY_BURNED],
  //       startTime: lastHour,
  //       endTime: now,
  //     );
  //
  //     print("Step data points: ${stepData.length}");
  //     print("Calorie data points: ${calorieData.length}");
  //
  //     int totalSteps = 0;
  //     double totalCalories = 0;
  //
  //     for (var data in stepData) {
  //       if (data.value is NumericHealthValue) {
  //         final steps = (data.value as NumericHealthValue).numericValue;
  //         print("Step: $steps at ${data.dateFrom} - ${data.dateTo}");
  //         totalSteps += steps.toInt();
  //       }
  //     }
  //
  //     for (var data in calorieData) {
  //       if (data.value is NumericHealthValue) {
  //         final calories = (data.value as NumericHealthValue).numericValue;
  //         print("Calorie: $calories at ${data.dateFrom} - ${data.dateTo}");
  //         totalCalories += calories.toDouble();
  //       }
  //     }
  //
  //     print("Total steps (last hour): $totalSteps");
  //     print("Total calories (last hour): $totalCalories");
  //
  //     setState(() {
  //       steps = totalSteps;
  //       calories = totalCalories;
  //     });
  //   } catch (e) {
  //     print("Error fetching health data: $e");
  //   }
  // }

  Future<void> fetchData() async {
    setState(() => _state = AppState.FETCHING_DATA);

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(hours: 24));

    _healthDataList.clear();
    List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
      types: [
        HealthDataType.STEPS,
        HealthDataType.ACTIVE_ENERGY_BURNED,
        HealthDataType.TOTAL_CALORIES_BURNED,
      ],
      startTime: yesterday,
      endTime: now,
    );



    for (var d in healthData) {
      debugPrint("${d.type} → ${(d.value as NumericHealthValue).numericValue}");
    }
    try {
      // fetch health data
      List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
        types: [
          HealthDataType.STEPS,
          HealthDataType.ACTIVE_ENERGY_BURNED,
          HealthDataType.TOTAL_CALORIES_BURNED,
        ],
        startTime: yesterday,
        endTime: now,
      );

      debugPrint('Total number of data points: ${healthData.length}. '
          '${healthData.length > 100 ? 'Only showing the first 100.' : ''}');

      // sort by date
      healthData.sort((a, b) => b.dateTo.compareTo(a.dateTo));

      // keep first 100 max
      _healthDataList.addAll(
        (healthData.length < 100) ? healthData : healthData.sublist(0, 100),
      );
    } catch (error) {
      debugPrint("Exception in getHealthDataFromTypes: $error");
    }

    // remove duplicates
    _healthDataList = health.removeDuplicates(_healthDataList);

    int totalSteps = 0;
    double totalCalories = 0.0;

    for (var data in _healthDataList) {
      debugPrint(data.toJson().toString());
      if (data.type == HealthDataType.STEPS) {
        totalSteps += (data.value as NumericHealthValue).numericValue.toInt();
      } else if (data.type == HealthDataType.ACTIVE_ENERGY_BURNED ||
          data.type == HealthDataType.TOTAL_CALORIES_BURNED) {
        totalCalories += (data.value as NumericHealthValue).numericValue.toDouble();
      }
    }

    debugPrint("Total steps (last 24h): $totalSteps");
    debugPrint("Total calories (last 24h): $totalCalories");

    setState(() {
      steps = totalSteps;
      calories = totalCalories/10;
      _state = _healthDataList.isEmpty ? AppState.NO_DATA : AppState.DATA_READY;
    });
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hi!",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Steps Card
              _buildStatCard(
                context: context,
                title: "Steps:",
                value: _isAuthorized ? "$steps" : "—",
                goal: "15000",
                progress: _isAuthorized ? (steps / 15000) : 0,
                icon: Icons.directions_walk,
              ),
              const SizedBox(height: 16),

              // Calories Card
              _buildStatCard(
                context: context,
                title: "Calories Burned:",
                value: _isAuthorized ? calories.toStringAsFixed(0) : "—",
                goal: "1000",
                progress: _isAuthorized ? (calories / 1000) : 0,
                icon: Icons.local_fire_department,
                iconText: "KCAL",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required String goal,
    required double progress,
    required IconData icon,
    String? iconText,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Text + Progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 16),
                    children: [
                      TextSpan(text: "$title "),
                      TextSpan(
                        text: value,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 12,
                    backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? Colors.orange : Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("0"),
                    Text("Goal: $goal"),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Right: Icon
          Column(
            children: [
              Icon(icon, size: 36, color: isDark ? Colors.orange : Colors.black),
              if (iconText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    iconText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
