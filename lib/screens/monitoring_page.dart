import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:agriverse/firebase_options.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import 'package:agriverse/routes/app_routes.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/field_service.dart';
import '../theme/theme.dart';
import 'crop_intelligence_page.dart';

class MonitoringPage extends StatefulWidget {
  final String? fieldId;
  
  const MonitoringPage({super.key, this.fieldId});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  // Scroll controller
  final ScrollController _scrollController = ScrollController();

  // Keys for scrolling
  final moistureKey = GlobalKey();
  final temperatureKey = GlobalKey();
  final humidityKey = GlobalKey();
  final npkKey = GlobalKey();

  // Sensor data from Realtime Database
  double _moisture = 0;
  double _temperature = 0;
  double _humidity = 0;
  double _soilTemp = 0;
  Map<String, int> _npk = {'N': 0, 'P': 0, 'K': 0};
  int _par = 0;
  
  // Graph data
  List<double> moistureData = [];
  List<double> temperatureData = [];
  List<double> humidityData = [];
  List<double> soilTempData = [];
  
  StreamSubscription<DatabaseEvent>? _databaseSubscription;
  StreamSubscription<DocumentSnapshot>? _fieldSubscription;
  Timer? _graphUpdateTimer;
  
  String? _fieldName;
  String? _crop;

  @override
  void initState() {
    super.initState();
    
    // Load field data if fieldId is provided
    if (widget.fieldId != null) {
      _loadFieldData();
    }
    
    // Connect to Realtime Database for sensor data
    _connectToRealtimeDatabase();
    
    // Auto mode is always on - no need for toggle
    
    // Graph update timer
    _graphUpdateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) {
        _updateGraphData();
        setState(() {});
      }
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final focus = ModalRoute.of(context)?.settings.arguments as String?;

      if (focus == "moisture") _scrollTo(moistureKey);
      if (focus == "temperature") _scrollTo(temperatureKey);
      if (focus == "humidity") _scrollTo(humidityKey);
      if (focus == "npk") _scrollTo(npkKey);
    });
  }
  
  void _updateGraphData() {
    moistureData.add(_moisture);
    temperatureData.add(_temperature);
    humidityData.add(_humidity);
    soilTempData.add(_soilTemp);
    
    // Keep only last 20 data points
    if (moistureData.length > 20) moistureData.removeAt(0);
    if (temperatureData.length > 20) temperatureData.removeAt(0);
    if (humidityData.length > 20) humidityData.removeAt(0);
    if (soilTempData.length > 20) soilTempData.removeAt(0);
  }

  void _loadFieldData() {
    if (widget.fieldId == null) return;
    
    _fieldSubscription = FieldService.getFieldById(widget.fieldId!).listen(
      (snapshot) {
        if (snapshot.exists && mounted) {
          final data = snapshot.data() as Map<String, dynamic>;
          setState(() {
            _fieldName = data['fieldName'] ?? 'Unknown Field';
            _crop = data['crop'] ?? 'Unknown';
          });
        }
      },
    );
  }

  void _connectToRealtimeDatabase() {
    try {
      final databaseUrl = DefaultFirebaseOptions.currentPlatform.databaseURL;
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl ?? 'https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app',
      );
      
      final sensorRef = database.ref("NodeB/SensorData");
      
      print("Monitoring: Setting up sensor listener for NodeB/SensorData");
      _databaseSubscription = sensorRef.onValue.listen(
        (event) {
          print("Monitoring: 🔔 Sensor data received!");
          final raw = event.snapshot.value;
          if (raw == null) {
            print("Monitoring: ⚠️ No data in snapshot at NodeB/SensorData");
            print("Monitoring: ⚠️ Check if data exists at: https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app/NodeB/SensorData.json");
            return;
          }
          
          print("Monitoring: ✅ Data received! Type: ${raw.runtimeType}");
          print("Monitoring: Raw data: $raw");
          
          try {
            if (raw is! Map) {
              print("Monitoring: ⚠️ Data is not a Map, type: ${raw.runtimeType}");
              return;
            }
            
            final data = Map<String, dynamic>.from(raw as Map<dynamic, dynamic>);
            print("Monitoring: Parsed data keys: ${data.keys.toList()}");
            
            if (mounted) {
              setState(() {
                // Try multiple possible key names for compatibility
                _moisture = (data['Soil'] ?? data['moisture'] ?? _moisture).toDouble();
                _temperature = (data['Temp'] ?? data['temperature'] ?? _temperature).toDouble();
                _humidity = (data['Humidity'] ?? data['humidity'] ?? _humidity).toDouble();
                _soilTemp = (data['SoilTemp'] ?? data['ds18b20'] ?? _soilTemp).toDouble();
                _npk['N'] = (data['N'] ?? data['nitrogen'] ?? _npk['N']!).toInt();
                _npk['P'] = (data['P'] ?? data['phosphorus'] ?? _npk['P']!).toInt();
                _npk['K'] = (data['K'] ?? data['potassium'] ?? _npk['K']!).toInt();
                _par = (data['PAR'] ?? data['parLight'] ?? _par).toInt();
                
                print("Monitoring: ✅ Updated! Moisture: $_moisture, Temp: $_temperature, Humidity: $_humidity, NPK: N=${_npk['N']} P=${_npk['P']} K=${_npk['K']}");
              });
            }
          } catch (e, stackTrace) {
            print("Monitoring: ❌ Error parsing sensor data: $e");
            print("Monitoring: Stack trace: $stackTrace");
          }
        },
        onError: (error) {
          print("Monitoring: ❌ Realtime Database error: $error");
          if (error.toString().contains('permission-denied')) {
            print("Monitoring: ⚠️ PERMISSION DENIED - Check Firebase Realtime Database Rules!");
            print("Monitoring: Rules should be: { \"rules\": { \".read\": true, \".write\": true } }");
          }
        },
      );
    } catch (e) {
      print("Error connecting to Realtime Database: $e");
    }
  }

  @override
  void dispose() {
    _databaseSubscription?.cancel();
    _fieldSubscription?.cancel();
    _graphUpdateTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  // GRAPH CARD
  Widget _graphCard({
    required BuildContext context,
    required String title,
    required String value,
    required String status,
    required IconData icon,
    required Key key,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colorScheme.primary, size: 26),
              const SizedBox(width: 10),
              Text(
                "$title ($value)",
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: _buildGraph(_getGraphDataForTitle(title)),
          ),

          const SizedBox(height: 10),

          Text(
            "${l10n.status} $status",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  List<double> _getGraphDataForTitle(String title) {
    if (title.contains('Moisture') || title.contains('moisture')) {
      return moistureData;
    } else if (title.contains('Temperature') || title.contains('temperature')) {
      return temperatureData;
    } else if (title.contains('Humidity') || title.contains('humidity')) {
      return humidityData;
    } else if (title.contains('Soil') || title.contains('soil')) {
      return soilTempData;
    }
    return [];
  }
  
  Widget _buildGraph(List<double> dataPoints) {
    // Ensure we have at least 2 points for the graph
    if (dataPoints.isEmpty) {
      dataPoints = [0.0, 0.0];
    } else if (dataPoints.length < 2) {
      dataPoints = [dataPoints.first, dataPoints.first];
    }
    
    final maxY = dataPoints.isEmpty ? 100.0 : (dataPoints.reduce((a, b) => a > b ? a : b) * 1.2).clamp(10.0, 200.0);
    
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (dataPoints.length - 1).clamp(1, 20).toDouble(),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            curveSmoothness: 0.45,
            color: Colors.blue,
            barWidth: 3,
            dotData: FlDotData(show: false),
            spots: List.generate(
              dataPoints.length,
              (i) => FlSpot(i.toDouble(), dataPoints[i].clamp(0.0, maxY)),
            ),
          ),
        ],
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(show: false),
      ),
    );
  }

  Widget _npkBar(BuildContext context, String label, double ratio, String status, Color barColor) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        SizedBox(
          width: 40,
          child: Text(label,
              style: TextStyle(
                  color: colorScheme.onSurface, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(20),
            ),
            child: FractionallySizedBox(
              widthFactor: ratio,
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 80,
          child: Text(
            status,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.realTimeMonitoring,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_fieldName != null)
              Text(
                _fieldName!,
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'AUTO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.settings, color: colorScheme.primary),
            onPressed: () => Navigator.pushNamed(context, "/settings"),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: ListView(
            controller: _scrollController,
            children: [
              if (widget.fieldId == null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'Please select a field from dashboard',
                      style: TextStyle(color: colorScheme.onSurface),
                    ),
                  ),
                )
              else ...[
                Text(
                  l10n.liveSensorValues,
                  style: TextStyle(color: colorScheme.primary, fontSize: 13),
                ),

                const SizedBox(height: 16),

                // SENSOR CARDS
                _graphCard(
                  context: context,
                  key: moistureKey,
                  title: "Moisture",
                  value: "${_moisture.toStringAsFixed(1)}%",
                  status: _moisture < 40
                      ? l10n.low
                      : _moisture > 70
                          ? l10n.high
                          : l10n.good,
                  icon: Icons.water_drop,
                ),

                _graphCard(
                  context: context,
                  key: temperatureKey,
                  title: l10n.temperature,
                  value: "${_temperature.toStringAsFixed(1)}°C",
                  status: _temperature > 35
                      ? l10n.hot
                      : _temperature < 18
                          ? l10n.cold
                          : l10n.normal,
                  icon: Icons.thermostat,
                ),

                _graphCard(
                  context: context,
                  key: humidityKey,
                  title: "Humidity",
                  value: "${_humidity.toStringAsFixed(1)}%",
                  status: _humidity > 80
                      ? l10n.high
                      : _humidity < 40
                          ? l10n.low
                          : l10n.normal,
                  icon: Icons.wind_power,
                ),

                _graphCard(
                  context: context,
                  key: GlobalKey(),
                  title: "Soil Temperature",
                  value: "${_soilTemp.toStringAsFixed(1)}°C",
                  status: _soilTemp > 30
                      ? l10n.hot
                      : _soilTemp < 15
                          ? l10n.cold
                          : l10n.normal,
                  icon: Icons.science,
                ),

                const SizedBox(height: 10),

                // NPK CARD
                Builder(
                  builder: (context) {
                    // NPK STATUS - Fixed logic: HIGH when above threshold, GOOD when in range, LOW when below
                    String nStatus = _npk['N']! > 40
                        ? l10n.high.toUpperCase()
                        : _npk['N']! < 20
                            ? l10n.low.toUpperCase()
                            : l10n.good.toUpperCase();

                    String pStatus = _npk['P']! > 40
                        ? l10n.high.toUpperCase()
                        : _npk['P']! < 15
                            ? l10n.low.toUpperCase()
                            : l10n.good.toUpperCase();

                    String kStatus = _npk['K']! > 50
                        ? l10n.high.toUpperCase()
                        : _npk['K']! < 20
                            ? l10n.low.toUpperCase()
                            : l10n.good.toUpperCase();

                    return Container(
                      key: npkKey,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.npkLevelStatus,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),

                          Text("N: ${_npk['N']} → $nStatus",
                              style: TextStyle(color: colorScheme.primary)),
                          const SizedBox(height: 4),
                          Text("P: ${_npk['P']} → $pStatus",
                              style: TextStyle(color: colorScheme.primary)),
                          const SizedBox(height: 4),
                          Text("K: ${_npk['K']} → $kStatus",
                              style: TextStyle(color: colorScheme.primary)),
                          const SizedBox(height: 18),

                          _npkBar(context, "N", _npk['N']! / 60, nStatus,
                              nStatus == l10n.good.toUpperCase() ? Colors.green : Colors.red),
                          const SizedBox(height: 6),
                          _npkBar(context, "P", _npk['P']! / 60, pStatus,
                              pStatus == l10n.good.toUpperCase() ? Colors.green : Colors.red),
                          const SizedBox(height: 6),
                          _npkBar(context, "K", _npk['K']! / 60, kStatus,
                              kStatus == l10n.good.toUpperCase() ? Colors.green : Colors.orange),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // GO TO CROP INTELLIGENCE
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: widget.fieldId != null
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CropIntelligencePage(
                                  fieldId: widget.fieldId,
                                ),
                              ),
                            );
                          }
                        : null,
                    child: Text(
                      l10n.openCropIntelligence,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ],
          ),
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
                  CropIntelligencePage(fieldId: widget.fieldId),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          );
        } else if (route == AppRoutes.irrigation) {
          // Irrigation -> Navigate to irrigation page
          Navigator.pushNamed(context, AppRoutes.irrigation);
        } else {
          Navigator.pushReplacementNamed(context, route);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isCurrentRoute ? colorScheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isCurrentRoute ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
              size: isCurrentRoute ? 26 : 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isCurrentRoute ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
                fontSize: 12,
                fontWeight: isCurrentRoute ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
