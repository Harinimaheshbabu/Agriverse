// lib/screens/dashboard_page.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:agriverse/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:agriverse/screens/crop_intelligence_page.dart';
import 'package:agriverse/screens/fields_list_page.dart';
import 'package:agriverse/screens/pest_info_page.dart';
import 'package:agriverse/screens/add_edit_field_page.dart';
import 'package:agriverse/screens/monitoring_page.dart';
import 'package:flutter/material.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import 'package:agriverse/routes/app_routes.dart';
import 'package:agriverse/theme/theme.dart';
import 'package:agriverse/services/language_service.dart';
import 'package:agriverse/services/field_service.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class DashboardPage extends StatefulWidget {
  final List<Map<String, dynamic>>? fieldsData;

  const DashboardPage({super.key, this.fieldsData});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  int _selectedBottomIndex = 0;

  // Fields from Firestore
  List<Map<String, dynamic>> _fields = [];
  String? _selectedFieldId;
  String _selectedFieldLabel = "Select Field";

  double soilTemp = 0;
  int par = 0;
  double _temperature = 0;
  double _humidity = 0;
  String _condition = "";
  String _iconUrl = "";

  double _moisture = 45.0;
  Map<String, int> _npk = {'N': 20, 'P': 10, 'K': 30};

  Timer? _sensorTimer;
  Timer? _weatherRefreshTimer;
  StreamSubscription<DatabaseEvent>? _databaseSubscription;
  StreamSubscription<QuerySnapshot>? _fieldsSubscription;
  bool _isRefreshingWeather = false;

  @override
  void initState() {
    super.initState();

    // Load fields from Firestore only if user is authenticated
    if (FirebaseAuth.instance.currentUser != null) {
      _loadFieldsFromFirestore();
    }

    // Connect to Firebase Realtime Database
    _connectToDatabase();

    // Fetch weather initially
    fetchWeather();
    
    // Set up auto-refresh timer for weather (every 5 seconds)
    _startWeatherAutoRefresh();
  }
  
  void _startWeatherAutoRefresh() {
    _weatherRefreshTimer?.cancel();
    _weatherRefreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && !_isRefreshingWeather) {
        fetchWeather();
      }
    });
  }

  void _loadFieldsFromFirestore() {
    // Check authentication before loading fields
    if (FirebaseAuth.instance.currentUser == null) {
      return;
    }
    
    _fieldsSubscription = FieldService.getUserFields().listen(
      (snapshot) {
        if (mounted) {
          final fieldsList = snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'name': data['fieldName'] ?? 'Unnamed Field',
              'crop': data['crop'] ?? '',
              'acres': data['acres'] ?? 0.0,
              'district': data['district'] ?? '',
            };
          }).toList();

          // Sort by createdAt descending (newest first)
          fieldsList.sort((a, b) {
            // We'll sort by document ID or keep order as is
            return 0;
          });

          setState(() {
            _fields = fieldsList;
            if (_fields.isNotEmpty && _selectedFieldId == null) {
              _selectedFieldId = _fields.first['id'] as String;
              _selectedFieldLabel = _fields.first['name'] as String;
            } else if (_selectedFieldId != null) {
              // Update label if field still exists
              final field = _fields.firstWhere(
                (f) => f['id'] == _selectedFieldId,
                orElse: () => _fields.isNotEmpty ? _fields.first : {},
              );
              if (field.isNotEmpty) {
                _selectedFieldLabel = field['name'] as String;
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

  void _connectToDatabase() {
    try {
      // Get FirebaseDatabase instance - explicitly use the database URL from firebase_options
      final databaseUrl = DefaultFirebaseOptions.currentPlatform.databaseURL;
      print("Database: Using database URL: $databaseUrl");
      
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl ?? 'https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app',
      );
      print("Database: FirebaseDatabase instance created");
      print("Database: Database URL: ${database.databaseURL}");
      
      final sensorRef = database.ref("NodeB/SensorData");
      print("Database: Reference created for path: NodeB/SensorData");
      
      // One-time probe to confirm connectivity and data shape
      sensorRef.get().then((snap) {
        if (snap.value == null) {
          print("Database: ⚠️ Probe found NO data at NodeB/SensorData");
        } else {
          print("Database: ✅ Probe snapshot -> ${snap.value}");
          print("Database: Data type: ${snap.value.runtimeType}");
          if (snap.value is Map) {
            print("Database: ✅ Data is a Map, ready for real-time updates");
          } else {
            print("Database: ⚠️ Data is not a Map, type: ${snap.value.runtimeType}");
          }
        }
      }).catchError((error) {
        print("Database: ❌ Probe error - $error");
        if (error.toString().contains('permission-denied')) {
          print("Database: ⚠️ PERMISSION DENIED - Update Firebase Realtime Database Rules!");
          print("Database: Go to Firebase Console → Realtime Database → Rules");
          print("Database: Set rules to allow read/write (for testing):");
          print("Database: { \"rules\": { \".read\": true, \".write\": true } }");
        }
      });
      
      // Set up real-time listener
      print("Database: Setting up real-time listener for NodeB/SensorData...");
      _databaseSubscription = sensorRef.onValue.listen(
        (event) {
          print("Database: 🔔 Listener triggered! Event received");
          final raw = event.snapshot.value;
          
          if (raw == null) {
            print("Database: ⚠️ No data in snapshot at NodeB/SensorData");
            print("Database: ⚠️ Check if data exists at: https://agriverse-ce114-default-rtdb.asia-southeast1.firebasedatabase.app/NodeB/SensorData.json");
            return;
          }
          
          print("Database: ✅ Data received! Type: ${raw.runtimeType}");
          print("Database: Raw data: $raw");
          
          try {
            // Handle different data types
            Map<String, dynamic> data;
            if (raw is Map) {
              data = Map<String, dynamic>.from(raw as Map<dynamic, dynamic>);
            } else {
              print("Database: ⚠️ Data is not a Map, type: ${raw.runtimeType}");
              return;
            }
            
            print("Database: Parsed data keys: ${data.keys.toList()}");
            
            if (mounted) {
              final oldMoisture = _moisture;
              final oldSoilTemp = soilTemp;
              
              setState(() {
                // Try multiple possible key names for compatibility
                if (data.containsKey('Soil')) {
                  _moisture = (data['Soil'] ?? _moisture).toDouble();
                } else if (data.containsKey('moisture')) {
                  _moisture = (data['moisture'] ?? _moisture).toDouble();
                }
                
                if (data.containsKey('SoilTemp')) {
                  soilTemp = (data['SoilTemp'] ?? soilTemp).toDouble();
                } else if (data.containsKey('ds18b20')) {
                  soilTemp = (data['ds18b20'] ?? soilTemp).toDouble();
                } else if (data.containsKey('temperature')) {
                  soilTemp = (data['temperature'] ?? soilTemp).toDouble();
                }
                
                if (data.containsKey('Humidity')) {
                  _humidity = (data['Humidity'] ?? _humidity).toDouble();
                } else if (data.containsKey('humidity')) {
                  _humidity = (data['humidity'] ?? _humidity).toDouble();
                }
                
                if (data.containsKey('PAR')) {
                  par = (data['PAR'] ?? par).toInt();
                } else if (data.containsKey('parLight')) {
                  par = (data['parLight'] ?? par).toInt();
                }
                
                if (data.containsKey('N')) {
                  _npk['N'] = (data['N'] ?? _npk['N']!).toInt();
                } else if (data.containsKey('nitrogen')) {
                  _npk['N'] = (data['nitrogen'] ?? _npk['N']!).toInt();
                }
                
                if (data.containsKey('P')) {
                  _npk['P'] = (data['P'] ?? _npk['P']!).toInt();
                } else if (data.containsKey('phosphorus')) {
                  _npk['P'] = (data['phosphorus'] ?? _npk['P']!).toInt();
                }
                
                if (data.containsKey('K')) {
                  _npk['K'] = (data['K'] ?? _npk['K']!).toInt();
                } else if (data.containsKey('potassium')) {
                  _npk['K'] = (data['potassium'] ?? _npk['K']!).toInt();
                }
              });
              
              print("Database: ✅ Sensor data from Realtime DB updated! Moisture: $oldMoisture -> $_moisture, SoilTemp: $oldSoilTemp -> $soilTemp, NPK: N=${_npk['N']} P=${_npk['P']} K=${_npk['K']}");
            } else {
              print("Database: ⚠️ Widget not mounted, skipping setState");
            }
          } catch (e, stackTrace) {
            print("Database: ❌ Error parsing data - $e");
            print("Database: Stack trace: $stackTrace");
          }
        },
        onError: (error) {
          print("Database: ❌ Connection error - $error");
          if (error.toString().contains('permission-denied')) {
            print("Database: ⚠️ PERMISSION DENIED - Update Firebase Realtime Database Rules!");
            print("Database: Go to Firebase Console → Realtime Database → Rules");
            print("Database: Set rules to allow read/write (for testing):");
            print("Database: { \"rules\": { \".read\": true, \".write\": true } }");
          }
        },
        cancelOnError: false, // Keep listening even if there's an error
      );
      
      print("Database: ✅ Connected to Firebase Realtime Database");
      print("Database: ✅ Listening to path: NodeB/SensorData");
      print("Database: Subscription active: ${_databaseSubscription != null}");
    } catch (e, stackTrace) {
      print("Database: ❌ Failed to connect - $e");
      print("Database: Stack trace: $stackTrace");
    }
  }

  @override
  void dispose() {
    _sensorTimer?.cancel();
    _weatherRefreshTimer?.cancel();
    _databaseSubscription?.cancel();
    _fieldsSubscription?.cancel();
    super.dispose();
  }
  Future<void> fetchWeather() async {
    if (_isRefreshingWeather) return; // Prevent concurrent requests
    
    setState(() {
      _isRefreshingWeather = true;
    });

    const apiKey = "abcc73156d4f5f6cbcb401bb1d05e5fe"; // Your API Key
    const city = "Gangtok"; // Sikkim Weather

    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric");

    try {
      final resp = await http.get(url);

      print("STATUS: ${resp.statusCode}");
      print("RESPONSE: ${resp.body}");

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);

        if (mounted) {
          setState(() {
            _temperature = (data['main']['temp'] ?? 0).toDouble();
            _humidity = (data['main']['humidity'] ?? 0).toDouble();
            _condition = data['weather'][0]['description'] ?? "";
            _iconUrl =
                "https://openweathermap.org/img/wn/${data['weather'][0]['icon']}@2x.png";
            _isRefreshingWeather = false;
          });
        }
      } else {
        print("Weather API Error -> ${resp.statusCode}");
        if (mounted) {
          setState(() {
            _isRefreshingWeather = false;
          });
        }
      }
    } catch (e) {
      print("Weather Fetch Error: $e");
      if (mounted) {
        setState(() {
          _isRefreshingWeather = false;
        });
      }
    }
  }
  
  Future<void> _refreshWeather() async {
    // Reset timer when manually refreshed
    _startWeatherAutoRefresh();
    await fetchWeather();
  }


  DateTime? _lastIrrigationTap;
  
  void _onBottomTap(int i) {
    setState(() => _selectedBottomIndex = i);

    if (i == 1) {
      // Monitor -> Crop Intelligence
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              CropIntelligencePage(fieldId: _selectedFieldId),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    }
    if (i == 2) {
      // Irrigation -> Navigate to irrigation page
      Navigator.pushNamed(context, AppRoutes.irrigation);
    }
  }

  // Feature tile UI
  Widget _featureTile({
    required BuildContext context,
    required String imagePath,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
                child: Center(child: Image.asset(imagePath, fit: BoxFit.contain))
            ),
            const SizedBox(height: 8),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }

  // Today Card UI
  Widget _todayCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: (_iconUrl.isNotEmpty)
                      ? Image.network(_iconUrl, width: 32, height: 32)
                      : Icon(Icons.wb_sunny, color: colorScheme.primary, size: 28),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Weather Today",
                      style: TextStyle(
                          fontSize: 17,
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w800)),
                  if (_condition.isNotEmpty)
                    Text(_condition,
                        style:
                            TextStyle(fontSize: 13, color: colorScheme.primary)),
                ])
              ]),
              Row(
                children: [
                  Text("${_temperature.toStringAsFixed(1)}°C",
                      style: TextStyle(
                          fontSize: 20,
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: _isRefreshingWeather
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colorScheme.primary,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.refresh,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                    onPressed: _isRefreshingWeather ? null : _refreshWeather,
                    tooltip: 'Refresh Weather',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(l10n.moisture(_moisture.toStringAsFixed(0)),
                style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600)),
            Text(l10n.humidity(_humidity.toStringAsFixed(0)),
                style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600)),
          ]),

          const SizedBox(height: 10),

          Text("N: ${_npk['N']}  P: ${_npk['P']}  K: ${_npk['K']}",
              style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("PAR Light: $par",
                style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600)),
            Text("Soil Temp: ${soilTemp.toStringAsFixed(1)}°C",
                style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600)),
          ]),
        ],
      ),
    );
  }

  // BUILD UI
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;


    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: Text(l10n.hiFarmer),
        leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colorScheme.primary),
            onPressed: () => Navigator.pop(context)),
        actions: [
          _buildLanguageSelector(context, colorScheme),
          IconButton(
              icon: Icon(Icons.notifications_active, color: colorScheme.primary),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.alerts)),
          IconButton(
              icon: Icon(Icons.settings, color: colorScheme.primary),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.settings)),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(children: [
            const SizedBox(height: 10),

            Row(children: [
              Text(l10n.currentField,
                  style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 15)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(14)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                        value: _selectedFieldId,
                        isExpanded: true,
                        hint: Text(
                          _fields.isEmpty ? "No fields available" : "Select Field",
                          style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.6), fontSize: 15)),
                        selectedItemBuilder: (BuildContext context) {
                          return _fields.map((field) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                field['name'] as String,
                                style: TextStyle(
                                    color: colorScheme.onSurface,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList();
                        },
                        items: _fields.isEmpty
                            ? null
                            : _fields
                                .map((field) => DropdownMenuItem(
                                    value: field['id'] as String,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Row(
                                        children: [
                                          Icon(Icons.agriculture, size: 18, color: colorScheme.primary),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  field['name'] as String,
                                                  style: TextStyle(
                                                      color: colorScheme.onSurface,
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w500),
                                                  overflow: TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                                if (field['crop'] != null && (field['crop'] as String).isNotEmpty)
                                                  Padding(
                                                    padding: const EdgeInsets.only(top: 2),
                                                    child: Text(
                                                      'Crop: ${field['crop']}',
                                                      style: TextStyle(
                                                          color: colorScheme.onSurface.withOpacity(0.6),
                                                          fontSize: 11),
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    )))
                                .toList(),
                        onChanged: (fieldId) {
                          if (fieldId != null) {
                            final field = _fields.firstWhere((f) => f['id'] == fieldId);
                            setState(() {
                              _selectedFieldId = fieldId;
                              _selectedFieldLabel = field['name'] as String;
                            });
                          }
                        },
                        icon: Icon(Icons.arrow_drop_down,
                            color: colorScheme.primary)),
                  ),
                ),
              ),
            ]),

            const SizedBox(height: 18),

            _todayCard(context),
            const SizedBox(height: 16),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.05,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                children: [
                  _featureTile(
                      context: context,
                      imagePath: 'assets/images/my_fields.png',
                      title: l10n.myFields,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const FieldsListPage()))),
                  _featureTile(
                      context: context,
                      imagePath: 'assets/images/pest_scan.png',
                      title: l10n.pestScan,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.pest)),
                  _featureTile(
                      context: context,
                      imagePath: 'assets/images/crop_guide.png',
                      title: l10n.cropGuide,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => CropIntelligencePage(
                                    fieldId: _selectedFieldId,
                                  )))),
                  _featureTile(
                      context: context,
                      imagePath: 'assets/images/pest_disease.png',
                      title: l10n.pestDisease,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PestDiseasePage()))),
                ],
              ),
            ),
          ]),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -3))
              ]),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _bottomNavItem(context, Icons.home, l10n.home, 0),
                _bottomNavItem(context, Icons.show_chart, l10n.monitor, 1),
                _bottomNavItem(context, Icons.water_drop, l10n.irrigation, 2),
              ]),
        ),
      ),
    );
  }

  Widget _bottomNavItem(BuildContext context, IconData icon, String label, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    bool selected = _selectedBottomIndex == index;
    return GestureDetector(
        onTap: () => _onBottomTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colorScheme.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon,
                color: selected ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
                size: selected ? 26 : 24),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: selected ? colorScheme.primary : colorScheme.primary.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal))
          ]),
        ));
  }

  // Language Selector Widget
  Widget _buildLanguageSelector(BuildContext context, ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context)!;
    final languageService = Provider.of<LanguageService>(context);

    return PopupMenuButton<String>(
      icon: Icon(Icons.language, color: colorScheme.primary, size: 24),
      tooltip: l10n.selectLanguage,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (String languageCode) {
        final locale = Locale(languageCode);
        Provider.of<LanguageService>(context, listen: false).setLanguage(locale);
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'en',
          child: Row(
            children: [
              Icon(
                Icons.check,
                size: 18,
                color: languageService.locale.languageCode == 'en'
                    ? colorScheme.primary
                    : Colors.transparent,
              ),
              const SizedBox(width: 12),
              Text(l10n.english),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'hi',
          child: Row(
            children: [
              Icon(
                Icons.check,
                size: 18,
                color: languageService.locale.languageCode == 'hi'
                    ? colorScheme.primary
                    : Colors.transparent,
              ),
              const SizedBox(width: 12),
              Text(l10n.hindi),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'ne',
          child: Row(
            children: [
              Icon(
                Icons.check,
                size: 18,
                color: languageService.locale.languageCode == 'ne'
                    ? colorScheme.primary
                    : Colors.transparent,
              ),
              const SizedBox(width: 12),
              Text(l10n.nepali),
            ],
          ),
        ),
      ],
    );
  }
}
