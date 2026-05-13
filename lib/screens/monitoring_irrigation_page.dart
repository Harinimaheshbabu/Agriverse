// lib/screens/monitoring_irrigation_page.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:agriverse/firebase_options.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import 'package:agriverse/routes/app_routes.dart';
import '../services/field_service.dart';
import '../theme/theme.dart';
import 'crop_intelligence_page.dart';
import 'monitoring_page.dart';

class MonitoringIrrigationScreen extends StatefulWidget {
  final String? scrollTo;

  const MonitoringIrrigationScreen({super.key, this.scrollTo});

  @override
  State<MonitoringIrrigationScreen> createState() =>
      _MonitoringIrrigationScreenState();
}

class _MonitoringIrrigationScreenState
    extends State<MonitoringIrrigationScreen> {
  // --------------------------
  // LIVE UPDATE TIMER
  // --------------------------
  Timer? uiTimer;

  // --------------------------
  // SELECTED FIELD
  // --------------------------
  String? selectedFieldId;
  String selectedFieldName = "";
  List<Map<String, dynamic>> fields = [];
  StreamSubscription<QuerySnapshot>? _fieldsSubscription;

  // --------------------------
  // Firebase Live Values
  // --------------------------
  double liveMoisture = 0;
  double liveTemp = 0;
  double liveHumidity = 0;
  double liveN = 0, liveP = 0, liveK = 0;

  bool pumpOn = false;
  bool autoMode = false;

  // --------------------------
  // Firebase References
  // --------------------------
  late DatabaseReference sensorRef;
  late DatabaseReference pumpRef;
  late DatabaseReference autoModeRef;
  
  StreamSubscription<DatabaseEvent>? _sensorSubscription;
  StreamSubscription<DatabaseEvent>? _pumpSubscription;
  StreamSubscription<DatabaseEvent>? _autoModeSubscription;

  // --------------------------
  // Graph Data Arrays
  // --------------------------
  List<double> moistureData = [45];
  List<double> temperatureData = [25];
  List<double> humidityData = [60];
  List<double> npkData = [30];

  final ScrollController scrollController = ScrollController();

  final GlobalKey moistureKey = GlobalKey();
  final GlobalKey temperatureKey = GlobalKey();
  final GlobalKey humidityKey = GlobalKey();
  final GlobalKey npkKey = GlobalKey();
  final GlobalKey pumpKey = GlobalKey();
  final GlobalKey topKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    _initializeFirebase();
    _loadFieldsFromFirestore();
    _listenToFirebaseSensors();
    _listenToFirebasePump();
    _listenToAutoMode();

    // UI refresh timer - update graphs every 2 seconds
    uiTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {}); // Refresh graphs
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.scrollTo != null) _scrollTo(widget.scrollTo!);
    });
  }

  void _loadFieldsFromFirestore() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    _fieldsSubscription = FieldService.getUserFields().listen(
      (snapshot) {
        if (mounted) {
          final fieldsList = snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'name': data['fieldName'] ?? 'Unnamed Field',
            };
          }).toList();

          setState(() {
            fields = fieldsList;
            if (fields.isNotEmpty && selectedFieldId == null) {
              selectedFieldId = fields.first['id'] as String;
              selectedFieldName = fields.first['name'] as String;
            } else if (selectedFieldId != null) {
              // Update name if field still exists
              final field = fields.firstWhere(
                (f) => f['id'] == selectedFieldId,
                orElse: () => fields.isNotEmpty ? fields.first : {},
              );
              if (field.isNotEmpty) {
                selectedFieldName = field['name'] as String;
              }
            }
          });
        }
      },
      onError: (error) {
        print("Error loading fields: $error");
      },
    );
  }

  void _initializeFirebase() {
    try {
      final databaseUrl = DefaultFirebaseOptions.currentPlatform.databaseURL;
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl ?? 'https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app',
      );
      
      sensorRef = database.ref("NodeB/SensorData");
      pumpRef = database.ref("NodeB/Irrigation/PumpOn");
      autoModeRef = database.ref("NodeB/Irrigation/AutoMode");
      
      print("Irrigation: Firebase initialized with NodeB paths");
    } catch (e) {
      print("Irrigation: Error initializing Firebase: $e");
      // Fallback to default instance
      sensorRef = FirebaseDatabase.instance.ref("NodeB/SensorData");
      pumpRef = FirebaseDatabase.instance.ref("NodeB/Irrigation/PumpOn");
      autoModeRef = FirebaseDatabase.instance.ref("NodeB/Irrigation/AutoMode");
    }
  }


  // --------------------------
  // Firebase Listeners
  // --------------------------

  void _listenToFirebaseSensors() {
    print("Irrigation: Setting up sensor listener for NodeB/SensorData");
    _sensorSubscription = sensorRef.onValue.listen(
      (event) {
        print("Irrigation: 🔔 Sensor data received!");
        final raw = event.snapshot.value;
        if (raw == null) {
          print("Irrigation: ⚠️ No data in snapshot");
          return;
        }

        print("Irrigation: Raw data type: ${raw.runtimeType}");
        print("Irrigation: Raw data: $raw");

        try {
          if (raw is! Map) {
            print("Irrigation: ⚠️ Data is not a Map, type: ${raw.runtimeType}");
            return;
          }

          final data = Map<String, dynamic>.from(raw as Map<dynamic, dynamic>);
          print("Irrigation: Parsed data keys: ${data.keys.toList()}");

          if (mounted) {
            setState(() {
              // Try multiple possible key names for compatibility
              liveMoisture = (data["Soil"] ?? data["moisture"] ?? liveMoisture).toDouble();
              liveTemp = (data["Temp"] ?? data["temperature"] ?? liveTemp).toDouble();
              liveHumidity = (data["Humidity"] ?? data["humidity"] ?? liveHumidity).toDouble();
              liveN = (data["N"] ?? data["nitrogen"] ?? liveN).toDouble();
              liveP = (data["P"] ?? data["phosphorus"] ?? liveP).toDouble();
              liveK = (data["K"] ?? data["potassium"] ?? liveK).toDouble();

              print("Irrigation: ✅ Updated! Moisture: $liveMoisture, Temp: $liveTemp, Humidity: $liveHumidity, NPK: N=$liveN P=$liveP K=$liveK");
              _pushGraphData();
            });
          }
        } catch (e, stackTrace) {
          print("Irrigation: ❌ Error parsing sensor data: $e");
          print("Irrigation: Stack trace: $stackTrace");
        }
      },
      onError: (error) {
        print("Irrigation: ❌ Sensor listener error: $error");
        if (error.toString().contains('permission-denied')) {
          print("Irrigation: ⚠️ PERMISSION DENIED - Check Firebase Realtime Database Rules!");
        }
      },
    );
  }

  void _listenToFirebasePump() {
    print("Irrigation: Setting up pump listener");
    _pumpSubscription = pumpRef.onValue.listen(
      (event) {
        final value = event.snapshot.value;
        print("Irrigation: Pump value received: $value (type: ${value.runtimeType})");
        if (mounted) {
          if (value is bool) {
            setState(() => pumpOn = value);
          } else if (value == true || value == 1 || value == "true" || value == "ON") {
            setState(() => pumpOn = true);
          } else {
            setState(() => pumpOn = false);
          }
        }
      },
      onError: (error) {
        print("Irrigation: ❌ Pump listener error: $error");
      },
    );
  }

  void _listenToAutoMode() {
    print("Irrigation: Setting up auto mode listener");
    // Auto mode is always ON, but listen for changes
    _autoModeSubscription = autoModeRef.onValue.listen(
      (event) {
        final value = event.snapshot.value;
        print("Irrigation: AutoMode value received: $value (type: ${value.runtimeType})");
        if (mounted) {
          if (value is bool) {
            setState(() => autoMode = value);
          } else {
            // Always set to true (auto mode always on)
            setState(() => autoMode = true);
          }
        }
      },
      onError: (error) {
        print("Irrigation: ❌ AutoMode listener error: $error");
        // Default to auto mode ON
        if (mounted) {
          setState(() => autoMode = true);
        }
      },
    );
    
    // Set auto mode to true initially
    if (mounted) {
      setState(() => autoMode = true);
    }
  }

  // --------------------------
  // Graph Data Handler
  // --------------------------
  void _pushGraphData() {
    if (!mounted) return;
    
    // Add new data points
    moistureData.add(liveMoisture);
    temperatureData.add(liveTemp);
    humidityData.add(liveHumidity);
    npkData.add(((liveN + liveP + liveK) / 3));

    // Keep only last 20 data points for smooth graph
    if (moistureData.length > 20) moistureData.removeAt(0);
    if (temperatureData.length > 20) temperatureData.removeAt(0);
    if (humidityData.length > 20) humidityData.removeAt(0);
    if (npkData.length > 20) npkData.removeAt(0);
    
    // Trigger UI update
    if (mounted) {
      setState(() {});
    }
  }

  // --------------------------
  // SCROLL TO SECTION
  // --------------------------
  void _scrollTo(String section) {
    final map = {
      "moisture": moistureKey,
      "temperature": temperatureKey,
      "humidity": humidityKey,
      "npk": npkKey,
      "pump": pumpKey,
      "top": topKey
    };

    final target = map[section];
    if (target?.currentContext != null) {
      Scrollable.ensureVisible(
        target!.currentContext!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    uiTimer?.cancel();
    _sensorSubscription?.cancel();
    _pumpSubscription?.cancel();
    _autoModeSubscription?.cancel();
    _fieldsSubscription?.cancel();
    scrollController.dispose();
    super.dispose();
  }

  // --------------------------
  // UI BUILD
  // --------------------------
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        title: Text(l10n.realTimeMonitoring, style: const TextStyle(color: Colors.white)),
      ),

      body: SingleChildScrollView(
        controller: scrollController,
        key: topKey,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (fields.isNotEmpty) ...[
              _fieldDropdown(),
              const SizedBox(height: 16),
            ],

            _graphTile(l10n.soilMoisture, moistureData, moistureKey),
            _graphTile(l10n.temperatureCelsius, temperatureData, temperatureKey),
            _graphTile(l10n.humidityPercent, humidityData, humidityKey),
            _graphTile(l10n.npkLevels, npkData, npkKey),

            const SizedBox(height: 20),

            Text(l10n.irrigationControls,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),

            const SizedBox(height: 12),

            _toggleTile(
              key: pumpKey,
              title: l10n.pumpStatus,
              value: pumpOn,
              onChanged: (val) {
                setState(() => pumpOn = val);
                pumpRef.set(val);
              },
            ),

            _toggleTile(
              title: l10n.autoMode,
              value: true, // Always ON - disabled
              onChanged: null, // Disabled - auto mode always on
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Auto Mode is always ON',
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _footerItem(context, Icons.home, l10n.home, AppRoutes.dashboard),
            _footerItem(context, Icons.show_chart, l10n.monitor, AppRoutes.monitoring),
            _footerItem(context, Icons.water_drop, l10n.irrigation, AppRoutes.irrigation),
          ],
        ),
      ),
    );
  }

  Widget _footerItem(BuildContext context, IconData icon, String label, String route) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final isCurrentRoute = ModalRoute.of(context)?.settings.name == route;

    return GestureDetector(
      onTap: () {
        if (route == AppRoutes.dashboard) {
          // Home -> Dashboard
          Navigator.pushReplacementNamed(context, route);
        } else if (route == AppRoutes.monitoring) {
          // Monitor -> Crop Intelligence
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  CropIntelligencePage(fieldId: selectedFieldId),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          );
        } else if (route == AppRoutes.irrigation) {
          // If already on irrigation page, do nothing
          if (isCurrentRoute) {
            return;
          }
          // Navigate to irrigation page
          Navigator.pushReplacementNamed(context, AppRoutes.irrigation);
        } else {
          Navigator.pushReplacementNamed(context, route);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isCurrentRoute ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isCurrentRoute ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------
  // FIELD DROPDOWN
  // --------------------------
  Widget _fieldDropdown() {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    if (fields.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'No fields available',
          style: TextStyle(color: colorScheme.onSurface),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedFieldId,
          hint: Text(
            'Select Field',
            style: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
          ),
          items: fields.map((field) {
            return DropdownMenuItem<String>(
              value: field['id'] as String,
              child: Text(field['name'] as String),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              final field = fields.firstWhere((f) => f['id'] == val);
              setState(() {
                selectedFieldId = val;
                selectedFieldName = field['name'] as String;
              });
            }
          },
          icon: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
        ),
      ),
    );
  }

  // --------------------------
  // GRAPH UI TILE
  // --------------------------
  Widget _graphTile(String title, List<double> data, Key key) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 14),
      child: _buildGraph(title, data),
    );
  }

  Widget _buildGraph(String title, List<double> dataPoints) {
    final color = Colors.blue;
    final colorScheme = Theme.of(context).colorScheme;
    
    // Ensure we have at least 2 points for the graph
    if (dataPoints.isEmpty) {
      dataPoints = [0.0, 0.0];
    } else if (dataPoints.length < 2) {
      // Add current value twice to show a line
      dataPoints = [dataPoints.first, dataPoints.first];
    }

    // Calculate max Y value dynamically
    final maxValue = dataPoints.isEmpty ? 100.0 : (dataPoints.reduce((a, b) => a > b ? a : b) * 1.2).clamp(10.0, 200.0);
    final minValue = 0.0;

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8ED),
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
          const SizedBox(height: 10),

          Expanded(
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (dataPoints.length - 1).clamp(1, 20).toDouble(),
                minY: minValue,
                maxY: maxValue,
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    curveSmoothness: 0.45,
                    color: color,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    spots: List.generate(
                      dataPoints.length,
                      (i) => FlSpot(i.toDouble(), dataPoints[i].clamp(minValue, maxValue)),
                    ),
                  ),
                ],
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxValue / 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1),
                    left: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1),
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: (dataPoints.length - 1).clamp(1, 20) > 10 ? 2.0 : 1.0,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: maxValue / 5,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------
  // TOGGLE TILE
  // --------------------------
  Widget _toggleTile({
    required String title,
    required bool value,
    Function(bool)? onChanged,
    Key? key,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: AppTheme.cardShadow),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 16)),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

// #region agent log
void _agentLog({
  required String hypothesisId,
  required String location,
  required String message,
  required Map<String, dynamic> data,
}) {
  final payload = {
    'sessionId': 'debug-session',
    'runId': 'initial',
    'hypothesisId': hypothesisId,
    'location': location,
    'message': message,
    'data': data,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  };

  try {
    final file = File(r'e:\agriverse_new\.cursor\debug.log');
    file.writeAsStringSync('${jsonEncode(payload)}\n',
        mode: FileMode.append, flush: true);
  } catch (_) {
    // ignore logging errors
  }
}
// #endregion
