import 'dart:async';
import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  bool _isTracking = false;
  double _currentSpeed = 0;
  double _latitude = 0;
  double _longitude = 0;
  String _statusMessage = 'Tap Start Trip to begin tracking';
  String _driverName = '';
  int _busID = 0;
  String _busNumber = '';
  String _routeInfo = '';
  Timer? _locationTimer;
  final double _speedLimit = 60.0;

  @override
  void initState() {
    super.initState();
    _loadDriverInfo();
  }

  // Gets driver info and their assigned bus
  Future<void> _loadDriverInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _driverName = prefs.getString('name') ?? 'Driver');

    // Get driver's assigned bus
    final driverID = prefs.getInt('userID') ?? 0;
    final result = await ApiService.getDriverBus(driverID);
    if (result['success']) {
      setState(() {
        _busID = result['bus']['busID'];
        _busNumber = result['bus']['busNumber'];
        _routeInfo =
            '${result['bus']['startLocation']} → ${result['bus']['endLocation']}';
      });
    }
  }

  Future<bool> _requestPermission() async {
    Location location = Location();
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return false;
    }
    PermissionStatus permission = await location.hasPermission();
    if (permission == PermissionStatus.denied) {
      permission = await location.requestPermission();
      if (permission != PermissionStatus.granted) return false;
    }
    return true;
  }

  Future<void> _startTracking() async {
    if (_busID == 0) {
      setState(() => _statusMessage = 'No bus assigned to you!');
      return;
    }

    final hasPermission = await _requestPermission();
    if (!hasPermission) {
      setState(() => _statusMessage = 'GPS permission denied');
      return;
    }

    // Set bus as active in database
    await ApiService.toggleTrip(_busID, 1);

    setState(() {
      _isTracking = true;
      _statusMessage = 'Tracking active — sending location every 5 seconds';
    });

    _locationTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        Location location = Location();
        LocationData position = await location.getLocation();

        setState(() {
          _currentSpeed = ((position.speed ?? 0) * 3.6);
          _latitude = position.latitude ?? 0;
          _longitude = position.longitude ?? 0;
        });

        final result = await ApiService.updateLocation(
          _busID,
          position.latitude ?? 0,
          position.longitude ?? 0,
          _currentSpeed,
        );

        if (result['violation'] == true) {
          setState(() => _statusMessage = '⚠️ Speed violation recorded!');
        } else {
          setState(() => _statusMessage = 'Location updated successfully');
        }
      } catch (e) {
        setState(() => _statusMessage = 'Error getting location: $e');
      }
    });
  }

  void _stopTracking() async {
    _locationTimer?.cancel();
    // Set bus as inactive in database
    await ApiService.toggleTrip(_busID, 0);
    setState(() {
      _isTracking = false;
      _currentSpeed = 0;
      _statusMessage = 'Trip ended';
    });
  }

  Future<void> _logout() async {
    // Don't stop the trip when logging out
    // Trip only ends when driver taps Stop Trip
    _locationTimer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSpeeding = _currentSpeed > _speedLimit;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a3a5c),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Driver Panel',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            Text(_driverName,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Bus info card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D9E75).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.directions_bus,
                          color: Color(0xFF1D9E75)),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _busNumber.isEmpty ? 'No bus assigned' : _busNumber,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(_routeInfo,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Speed display card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('Current Speed',
                        style: TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text(
                      _currentSpeed.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: isSpeeding
                            ? Colors.red
                            : const Color(0xFF1D9E75),
                      ),
                    ),
                    const Text('km/h',
                        style: TextStyle(fontSize: 18, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('Speed limit: ${_speedLimit.toInt()} km/h',
                        style: const TextStyle(color: Colors.grey)),
                    if (isSpeeding)
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.warning, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Speed limit exceeded!',
                                style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // GPS location card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('GPS Location',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Color(0xFF1D9E75)),
                        const SizedBox(width: 8),
                        Text(
                          _isTracking
                              ? 'Lat: ${_latitude.toStringAsFixed(6)}\nLng: ${_longitude.toStringAsFixed(6)}'
                              : 'Not tracking',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_statusMessage,
                          style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Start/Stop trip button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _isTracking ? _stopTracking : _startTracking,
                icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                label: Text(
                  _isTracking ? 'Stop Trip' : 'Start Trip',
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isTracking ? Colors.red : const Color(0xFF1D9E75),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}