import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(EcoChargeApp());
}

class EcoChargeApp extends StatelessWidget {
  const EcoChargeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoCharge Smart Socket',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSetup();
  }

  _checkSetup() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isSetup = prefs.getBool('isSetup') ?? false;

    await Future.delayed(Duration(seconds: 2));

    if (mounted) {
      if (isSetup) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SetupScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.power, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'EcoCharge',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Smart Socket Controller',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SetupScreenState createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _deviceNameController = TextEditingController();
  final _authTokenController = TextEditingController();
  int _selectedSocket = 1;
  double _lowThreshold = 20;
  double _highThreshold = 80;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Setup EcoCharge'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Device Information Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Device Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _deviceNameController,
                        decoration: InputDecoration(
                          labelText: 'Device Name',
                          hintText: 'e.g., John\'s Phone',
                          prefixIcon: Icon(Icons.phone_android),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a device name';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Socket Selection Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Socket Selection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text('Which socket are you connected to?'),
                      SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          children: [1, 2, 3, 4]
                              .map(
                                (socket) => ChoiceChip(
                                  label: Text('Socket $socket'),
                                  selected: _selectedSocket == socket,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _selectedSocket = socket;
                                      });
                                    }
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Charging Preferences Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charging Preferences',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Start charging when battery drops below: ${_lowThreshold.round()}%',
                      ),
                      Slider(
                        value: _lowThreshold,
                        min: 0,
                        max: 60,
                        divisions: 6,
                        label: '${_lowThreshold.round()}%',
                        onChanged: (value) {
                          setState(() {
                            _lowThreshold = value;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Stop charging when battery reaches: ${_highThreshold.round()}%',
                      ),
                      Slider(
                        value: _highThreshold,
                        min: 60,
                        max: 100,
                        divisions: 8,
                        label: '${_highThreshold.round()}%',
                        onChanged: (value) {
                          setState(() {
                            _highThreshold = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Blynk Configuration Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Blynk Configuration',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _authTokenController,
                        decoration: InputDecoration(
                          labelText: 'Blynk Auth Token',
                          hintText: 'Enter your Blynk auth token',
                          prefixIcon: Icon(Icons.vpn_key),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your Blynk auth token';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Get your token from the Blynk console',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSetup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Start Smart Charging',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sends ON (1) command to the selected socket's Status pin.
  /// Status pins are V40-V43 (Socket 1->V40, Socket 2->V41, etc.)
  /// per the confirmed Blynk datastream map — no separate "sync" pin exists.
  _sendSocketOn() async {
    if (_authTokenController.text.isEmpty) return;

    try {
      int statusPin = 39 + _selectedSocket; // Socket 1→V40, Socket 2→V41, etc.

      final url = Uri.parse(
        "https://blynk.cloud/external/api/update?token=${_authTokenController.text}&V$statusPin=1",
      );

      await http.get(url).timeout(Duration(seconds: 10));
    } catch (e) {
      if (kDebugMode) {
        print('Error turning socket on: $e');
      }
    }
  }

  _saveSetup() async {
    if (_formKey.currentState!.validate()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.setString('deviceName', _deviceNameController.text);
      await prefs.setString('authToken', _authTokenController.text);
      await prefs.setInt('selectedSocket', _selectedSocket);
      await prefs.setDouble('lowThreshold', _lowThreshold);
      await prefs.setDouble('highThreshold', _highThreshold);
      await prefs.setBool('isSetup', true);

      await _sendSocketOn();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainScreen()),
        );
      }
    }
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  final Battery _battery = Battery();
  Timer? _timer;

  String _deviceName = '';
  String _authToken = '';
  int _selectedSocket = 1;
  double _lowThreshold = 20;
  double _highThreshold = 80;

  int _currentBattery = 0;
  bool _isCharging = false;
  String _lastSync = 'Never';
  bool _isOnline = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    // Only turn off socket when app is being permanently closed/detached
    // Don't turn off when just minimized (inactive) or paused
    if (state == AppLifecycleState.detached) {
      if (_authToken.isNotEmpty && _selectedSocket > 0) {
        await _sendSocketOff();
      }
    }

    // handle resumed state to sync data
    if (state == AppLifecycleState.resumed) {
      await _updateBatteryLevel();
      await _sendToBlynk();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  _loadSettings() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _deviceName = prefs.getString('deviceName') ?? 'Unknown Device';
        _authToken = prefs.getString('authToken') ?? '';
        _selectedSocket = prefs.getInt('selectedSocket') ?? 1;
        _lowThreshold = prefs.getDouble('lowThreshold') ?? 20;
        _highThreshold = prefs.getDouble('highThreshold') ?? 80;
      });

      // Start battery monitoring after loading settings
      _startBatteryMonitoring();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading settings: $e');
      }
    }
  }

  _startBatteryMonitoring() async {
    try {
      // Get initial battery level
      await _updateBatteryLevel();

      // Send initial data to Blynk
      await _sendToBlynk();

      // Start periodic updates every 5 minutes
      _timer = Timer.periodic(Duration(minutes: 5), (timer) async {
        await _updateBatteryLevel();
        await _sendToBlynk();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error starting battery monitoring: $e');
      }
    }
  }

  _updateBatteryLevel() async {
    try {
      int level = await _battery.batteryLevel;
      BatteryState state = await _battery.batteryState;

      if (mounted) {
        setState(() {
          _currentBattery = level;
          _isCharging = state == BatteryState.charging;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating battery: $e');
      }
      // Set default values if battery reading fails
      if (mounted) {
        setState(() {
          _currentBattery = 50; // Default value for testing
          _isCharging = false;
        });
      }
    }
  }

  /// Sends OFF (0) command to the selected socket's Status pin (V40-V43).
  _sendSocketOff() async {
    if (_authToken.isEmpty) return;

    try {
      int statusPin = 39 + _selectedSocket; // Socket 1→V40, Socket 2→V41, etc.

      final url = Uri.parse(
        "https://blynk.cloud/external/api/update?token=$_authToken&V$statusPin=0",
      );

      await http.get(url).timeout(Duration(seconds: 5));
    } catch (e) {
      if (kDebugMode) {
        print('Error turning socket off: $e');
      }
    }
  }

  _stopCharging() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Stop Smart Charging'),
          content: Text(
            'This will turn off the socket and reset all settings. You\'ll need to set up the device again. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text('Stop & Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      // Send OFF signal to socket
      await _sendSocketOff();

      // Clear all settings
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Navigate back to setup
      Navigator.pushAndRemoveUntil(
        // ignore: use_build_context_synchronously
        context,
        MaterialPageRoute(builder: (context) => SplashScreen()),
        (route) => false,
      );
    }
  }

  /// Sends the phone's battery % to Battery Level (V10-V13) and the
  /// combined "low,high" threshold string to Threshold (V4-V7), per the
  /// confirmed Blynk datastream map.
  Future<void> _sendToBlynk() async {
    if (_authToken.isEmpty) return;

    try {
      int batteryPin = 9 + _selectedSocket; // Socket 1→V10 ... Socket 4→V13
      int thresholdPin = 3 + _selectedSocket; // Socket 1→V4 ... Socket 4→V7

      final batteryUrl = Uri.parse(
        "https://blynk.cloud/external/api/update?token=$_authToken&V$batteryPin=$_currentBattery",
      );

      // Threshold datastream is a single String per socket: "low,high"
      final thresholdValue =
          "${_lowThreshold.round()},${_highThreshold.round()}";
      final thresholdUrl = Uri.parse(
        "https://blynk.cloud/external/api/update?token=$_authToken&V$thresholdPin=${Uri.encodeQueryComponent(thresholdValue)}",
      );

      final batteryResponse = await http
          .get(batteryUrl)
          .timeout(Duration(seconds: 10));
      await http.get(thresholdUrl).timeout(Duration(seconds: 10));

      if (mounted) {
        setState(() {
          _isOnline = batteryResponse.statusCode == 200;
          _lastSync = DateTime.now().toString().substring(11, 19);
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending to Blynk: $e');
      }
      if (mounted) {
        setState(() {
          _isOnline = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('EcoCharge'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () => _showSettings(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _updateBatteryLevel();
          await _sendToBlynk();
        },
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Connection Status Card
              Card(
                elevation: 4,
                color: _isOnline ? Colors.green.shade50 : Colors.red.shade50,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        _isOnline ? Icons.cloud_done : Icons.cloud_off,
                        color: _isOnline ? Colors.green : Colors.red,
                      ),
                      SizedBox(width: 8),
                      Text(
                        _isOnline ? 'Connected' : 'Offline',
                        style: TextStyle(
                          color: _isOnline ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'Last sync: $_lastSync',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Battery Status Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        _deviceName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Connected to Socket $_selectedSocket',
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(height: 24),

                      // Battery Circle
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(
                                value: _currentBattery / 100,
                                strokeWidth: 12,
                                backgroundColor: Colors.grey.shade300,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _currentBattery <= _lowThreshold
                                      ? Colors.red
                                      : _currentBattery >= _highThreshold
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isCharging
                                      ? Icons.battery_charging_full
                                      : Icons.battery_std,
                                  size: 32,
                                  color: _isCharging
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                                Text(
                                  '$_currentBattery%',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // Thresholds
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                'Start Charging',
                                style: TextStyle(fontSize: 12),
                              ),
                              Text(
                                '${_lowThreshold.round()}%',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                'Stop Charging',
                                style: TextStyle(fontSize: 12),
                              ),
                              Text(
                                '${_highThreshold.round()}%',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Charging Status Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charging Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _isCharging ? Icons.power : Icons.power_off,
                            color: _isCharging ? Colors.green : Colors.grey,
                          ),
                          SizedBox(width: 8),
                          Text(
                            _isCharging ? 'Currently Charging' : 'Not Charging',
                            style: TextStyle(
                              color: _isCharging ? Colors.green : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        _getChargingMessage(),
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              //Button Rows
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _updateBatteryLevel();
                        await _sendToBlynk();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text('Sync Now'),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _stopCharging,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text('Stop Charging'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getChargingMessage() {
    if (_currentBattery <= _lowThreshold) {
      return 'Battery is low. Smart socket should start charging.';
    } else if (_currentBattery >= _highThreshold) {
      return 'Battery is full. Smart socket should stop charging.';
    } else {
      return 'Battery level is optimal.';
    }
  }

  _showSettings() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );

    if (result == true) {
      _loadSettings();
    }
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _deviceNameController = TextEditingController();
  final _authTokenController = TextEditingController();
  int _selectedSocket = 1;
  double _lowThreshold = 20;
  double _highThreshold = 80;

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  _loadCurrentSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _deviceNameController.text = prefs.getString('deviceName') ?? '';
      _authTokenController.text = prefs.getString('authToken') ?? '';
      _selectedSocket = prefs.getInt('selectedSocket') ?? 1;
      _lowThreshold = prefs.getDouble('lowThreshold') ?? 20;
      _highThreshold = prefs.getDouble('highThreshold') ?? 80;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _resetApp,
            child: Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Device Information Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Device Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _deviceNameController,
                        decoration: InputDecoration(
                          labelText: 'Device Name',
                          prefixIcon: Icon(Icons.phone_android),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a device name';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Socket Selection Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Socket Selection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          children: [1, 2, 3, 4]
                              .map(
                                (socket) => ChoiceChip(
                                  label: Text('Socket $socket'),
                                  selected: _selectedSocket == socket,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _selectedSocket = socket;
                                      });
                                    }
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Charging Preferences Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charging Preferences',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text('Start charging at: ${_lowThreshold.round()}%'),
                      Slider(
                        value: _lowThreshold,
                        min: 0,
                        max: 60,
                        divisions: 6,
                        label: '${_lowThreshold.round()}%',
                        onChanged: (value) {
                          setState(() {
                            _lowThreshold = value;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      Text('Stop charging at: ${_highThreshold.round()}%'),
                      Slider(
                        value: _highThreshold,
                        min: 60,
                        max: 100,
                        divisions: 8,
                        label: '${_highThreshold.round()}%',
                        onChanged: (value) {
                          setState(() {
                            _highThreshold = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Blynk Configuration Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Blynk Configuration',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _authTokenController,
                        decoration: InputDecoration(
                          labelText: 'Auth Token',
                          prefixIcon: Icon(Icons.vpn_key),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your auth token';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('Save Settings'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.setString('deviceName', _deviceNameController.text);
      await prefs.setString('authToken', _authTokenController.text);
      await prefs.setInt('selectedSocket', _selectedSocket);
      await prefs.setDouble('lowThreshold', _lowThreshold);
      await prefs.setDouble('highThreshold', _highThreshold);

      // ignore: use_build_context_synchronously
      Navigator.pop(context, true);
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text('Settings saved successfully!')));
    }
  }

  _resetApp() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      // ignore: use_build_context_synchronously
      context,
      MaterialPageRoute(builder: (context) => SplashScreen()),
      (route) => false,
    );
  }
}