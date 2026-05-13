import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:agriverse/firebase_options.dart';
import 'package:intl/intl.dart';
import 'package:agriverse/routes/app_routes.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../services/field_service.dart';
import '../services/crop_intelligence_service.dart';
import '../services/crop_harvest_service.dart';
import 'monitoring_page.dart';

class CropIntelligencePage extends StatefulWidget {
  final String? fieldId;
  
  const CropIntelligencePage({super.key, this.fieldId});

  @override
  State<CropIntelligencePage> createState() => _CropIntelligencePageState();
}

class _CropIntelligencePageState extends State<CropIntelligencePage> {
  // Current sensor data from Realtime Database
  double _currentMoisture = 0;
  double _currentTemperature = 0;
  double _currentHumidity = 0;
  Map<String, int> _currentNPK = {'N': 0, 'P': 0, 'K': 0};
  bool _pumpRunning = false;
  
  StreamSubscription<DatabaseEvent>? _databaseSubscription;

  @override
  void initState() {
    super.initState();
    _connectToRealtimeDatabase();
  }

  void _connectToRealtimeDatabase() {
    try {
      final databaseUrl = DefaultFirebaseOptions.currentPlatform.databaseURL;
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl ?? 'https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app/',
      );
      
      final sensorRef = database.ref("NodeB/SensorData");
      
      print("CropIntelligence: Setting up sensor listener for NodeB/SensorData");
      _databaseSubscription = sensorRef.onValue.listen(
        (event) {
          print("CropIntelligence: 🔔 Sensor data received!");
          final raw = event.snapshot.value;
          if (raw == null) {
            print("CropIntelligence: ⚠️ No data in snapshot");
            return;
          }
          
          print("CropIntelligence: Raw data type: ${raw.runtimeType}");
          print("CropIntelligence: Raw data: $raw");
          
          try {
            final data = Map<String, dynamic>.from(raw as Map<dynamic, dynamic>);
            print("CropIntelligence: Parsed data keys: ${data.keys.toList()}");
            
            if (mounted) {
              setState(() {
                // Try multiple possible key names for compatibility
                _currentMoisture = (data['Soil'] ?? data['moisture'] ?? _currentMoisture).toDouble();
                _currentTemperature = (data['Temp'] ?? data['temperature'] ?? _currentTemperature).toDouble();
                _currentHumidity = (data['Humidity'] ?? data['humidity'] ?? _currentHumidity).toDouble();
                _currentNPK['N'] = (data['N'] ?? data['nitrogen'] ?? _currentNPK['N']!).toInt();
                _currentNPK['P'] = (data['P'] ?? data['phosphorus'] ?? _currentNPK['P']!).toInt();
                _currentNPK['K'] = (data['K'] ?? data['potassium'] ?? _currentNPK['K']!).toInt();
                
                print("CropIntelligence: ✅ Updated! Moisture: $_currentMoisture, Temp: $_currentTemperature, NPK: N=${_currentNPK['N']} P=${_currentNPK['P']} K=${_currentNPK['K']}");
              });
            }
          } catch (e, stackTrace) {
            print("CropIntelligence: ❌ Error parsing sensor data: $e");
            print("CropIntelligence: Stack trace: $stackTrace");
          }
        },
        onError: (error) {
          print("CropIntelligence: ❌ Realtime Database error: $error");
          if (error.toString().contains('permission-denied')) {
            print("CropIntelligence: ⚠️ PERMISSION DENIED - Check Firebase Realtime Database Rules!");
          }
        },
      );
    } catch (e) {
      print("Error connecting to Realtime Database: $e");
    }
  }

  Future<void> _startPump() async {
    try {
      final databaseUrl = DefaultFirebaseOptions.currentPlatform.databaseURL;
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl ?? 'https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app/',
      );
      
      final pumpRef = database.ref("NodeB/PumpControl");
      await pumpRef.set({
        'status': 'ON',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      
      if (mounted) {
        setState(() {
          _pumpRunning = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pump started')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting pump: $e')),
        );
      }
    }
  }

  Future<void> _stopPump() async {
    try {
      final databaseUrl = DefaultFirebaseOptions.currentPlatform.databaseURL;
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl ?? 'https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app/',
      );
      
      final pumpRef = database.ref("NodeB/PumpControl");
      await pumpRef.set({
        'status': 'OFF',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      
      if (mounted) {
        setState(() {
          _pumpRunning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pump stopped')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping pump: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _databaseSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.cropIntelligence,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), // updated bottom padding
          child: StreamBuilder<DocumentSnapshot>(
            stream: widget.fieldId != null 
                ? FieldService.getFieldById(widget.fieldId!)
                : null,
            builder: (context, snapshot) {
              if (widget.fieldId == null) {
                return Center(
                  child: Text(
                    'Please select a field from dashboard',
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: colorScheme.primary));
              }

              if (!snapshot.hasData || !snapshot.data!.exists) {
                return Center(
                  child: Text(
                    'Field not found',
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                );
              }

              final fieldData = snapshot.data!.data() as Map<String, dynamic>;
              final crop = fieldData['crop'] ?? 'Unknown';
              

                    // Get ideal values
              final idealMoisture = CropIntelligenceService.getIdealMoisture(crop);
              final idealTemperature = CropIntelligenceService.getIdealTemperature(crop);
              final idealNPK = CropIntelligenceService.getIdealNPK(crop);
              final healthStatus = CropIntelligenceService.getHealthStatus(
                currentMoisture: _currentMoisture,
                idealMoisture: idealMoisture,
                currentTemperature: _currentTemperature,
                idealTemperature: idealTemperature,
              );

              return Column(
                children: [
                  _infoCard(
                    context,
                    crop: crop,
                   ),
                  const SizedBox(height: 16),
                  _idealVsCurrentCard(
                    context,
                    crop: crop,
                    idealMoisture: idealMoisture,
                    idealTemperature: idealTemperature,
                    idealNPK: idealNPK,
                  ),
                  const SizedBox(height: 16),
                  _actionButtons(context),
                ],
              );
            },
          ),
        ),
      ),

      // FIXED FOOTER SAFE AREA
      bottomNavigationBar: SafeArea(
        child: _bottomNavBar(context, widget.fieldId),
      ),
    );
  }

  // ---------------------------------------------------------
  // CROP INFO CARD
  // ---------------------------------------------------------
  Widget _infoCard(
    BuildContext context, {
    required String crop,
      }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item(context, l10n.crop, crop),

        ],
      ),
    );
  }

  Widget _item(BuildContext context, String title, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // IDEAL VS CURRENT
  // ---------------------------------------------------------
  Widget _idealVsCurrentCard(
    BuildContext context, {
    required String crop,
    required double idealMoisture,
    required double idealTemperature,
    required Map<String, int> idealNPK,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Determine status
    String moistureStatus = _getMoistureStatus(_currentMoisture, idealMoisture);
    String tempStatus = _getTemperatureStatus(_currentTemperature, idealTemperature);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.idealVsCurrent,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _metric(
            context,
            "Moisture",
            "${idealMoisture.toStringAsFixed(0)}%",
            "${_currentMoisture.toStringAsFixed(0)}% ($moistureStatus)",
          ),
          const SizedBox(height: 12),
          _metric(
            context,
            l10n.temperature,
            "${idealTemperature.toStringAsFixed(0)}°C",
            "${_currentTemperature.toStringAsFixed(0)}°C ($tempStatus)",
          ),
          const SizedBox(height: 12),
          _npkMetric(context, idealNPK),
        ],
      ),
    );
  }

  String _getMoistureStatus(double current, double ideal) {
    final diff = (current - ideal).abs();
    if (diff <= 5) return 'Optimal';
    if (diff <= 10) return 'Good';
    if (diff <= 15) return 'Fair';
    return current < ideal ? 'Low' : 'High';
  }

  String _getTemperatureStatus(double current, double ideal) {
    final diff = (current - ideal).abs();
    if (diff <= 2) return 'Optimal';
    if (diff <= 5) return 'Good';
    if (diff <= 8) return 'Fair';
    return current < ideal ? 'Low' : 'High';
  }

  Widget _npkMetric(BuildContext context, Map<String, int> idealNPK) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "NPK Levels:",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        _npkRow("N", idealNPK['N']!, _currentNPK['N']!),
        const SizedBox(height: 4),
        _npkRow("P", idealNPK['P']!, _currentNPK['P']!),
        const SizedBox(height: 4),
        _npkRow("K", idealNPK['K']!, _currentNPK['K']!),
      ],
    );
  }

  Widget _npkRow(String label, int ideal, int current) {
    final colorScheme = Theme.of(context).colorScheme;
    final status = _getNPKStatus(current, ideal);
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("$label:", style: TextStyle(color: colorScheme.onSurface)),
        Text(
          "Ideal: $ideal | Current: $current ($status)",
          style: TextStyle(color: colorScheme.onSurface),
        ),
      ],
    );
  }

  String _getNPKStatus(int current, int ideal) {
    final diff = (current - ideal).abs();
    if (diff <= 5) return 'Optimal';
    if (diff <= 10) return 'Good';
    return current < ideal ? 'Low' : 'High';
  }

  Widget _metric(BuildContext context, String title, String ideal, String current) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "$title:",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("Ideal: $ideal", style: TextStyle(color: colorScheme.onSurface)),
            Text("Current: $current", style: TextStyle(color: colorScheme.onSurface)),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // ACTION BUTTONS
  // ---------------------------------------------------------
  Widget _actionButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        _bigButton(
          context,
          l10n.bestPractices,
          onPressed: () {
            // Navigate to best practices
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _waterNowButton(context, _pumpRunning),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _bigButton(
                context,
                l10n.fertilizerPlan,
                onPressed: () {
                  // Navigate to fertilizer plan
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _waterNowButton(BuildContext context, bool isRunning) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: isRunning ? _stopPump : _startPump,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isRunning ? Colors.red : colorScheme.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isRunning ? Icons.stop : Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isRunning ? 'Stop Pump' : 'Water Now',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigButton(BuildContext context, String text, {VoidCallback? onPressed}) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // BOTTOM NAV BAR — SAFE NOW
  // ---------------------------------------------------------
  Widget _bottomNavBar(BuildContext context, String? fieldId) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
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
          _navItem(context, Icons.home, l10n.home, AppRoutes.dashboard, false),
          _navItem(context, Icons.show_chart, l10n.monitor, AppRoutes.monitoring, true),
          _navItem(context, Icons.water_drop, l10n.irrigation, AppRoutes.irrigation, false),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, String label, String route, bool isCurrent) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        if (route == AppRoutes.dashboard) {
          // Home -> Dashboard
          Navigator.pushReplacementNamed(context, route);
        } else if (route == AppRoutes.monitoring) {
          // Already on Monitor (Crop Intelligence), do nothing or go to Monitoring page
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  MonitoringPage(fieldId: widget.fieldId),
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
          color: isCurrent ? colorScheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isCurrent ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
              size: isCurrent ? 26 : 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isCurrent ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
                fontSize: 12,
                fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
